#!/usr/bin/env bash
set -euo pipefail

APP_NAME="TermHere"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
ZIP_PATH="$DIST_DIR/$APP_NAME.zip"

if [[ -z "${SIGNING_IDENTITY:-}" ]]; then
    SIGNING_IDENTITY="$(security find-identity -p codesigning -v \
        | awk -F'"' '/Developer ID Application:/ { print $2; exit }')"
fi

if [[ -z "$SIGNING_IDENTITY" ]]; then
    echo "A Developer ID Application identity is required for a release build." >&2
    exit 1
fi

SIGNING_IDENTITY="$SIGNING_IDENTITY" \
BUILD_CONFIGURATION=release \
UNIVERSAL_BINARY=1 \
"$ROOT_DIR/script/build_and_run.sh" --package

rm -f "$ZIP_PATH"
/usr/bin/ditto -c -k --keepParent "$APP_BUNDLE" "$ZIP_PATH"

if [[ -n "${NOTARY_PROFILE:-}" ]]; then
    xcrun notarytool submit "$ZIP_PATH" \
        --keychain-profile "$NOTARY_PROFILE" \
        --wait
    xcrun stapler staple "$APP_BUNDLE"
    xcrun stapler validate "$APP_BUNDLE"

    rm -f "$ZIP_PATH"
    /usr/bin/ditto -c -k --keepParent "$APP_BUNDLE" "$ZIP_PATH"
fi

codesign --verify --deep --strict --verbose=2 "$APP_BUNDLE"

if [[ -n "${NOTARY_PROFILE:-}" ]]; then
    spctl -a -t exec -vv "$APP_BUNDLE"
else
    echo "Notarization skipped; Gatekeeper acceptance requires NOTARY_PROFILE."
fi

printf 'Release artifact: %s\n' "$ZIP_PATH"
