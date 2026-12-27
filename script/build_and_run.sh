#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-run}"
APP_NAME="TermHere"
BUNDLE_ID="com.jakerains.TermHere"
BUILD_CONFIGURATION="${BUILD_CONFIGURATION:-debug}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
APP_CONTENTS="$APP_BUNDLE/Contents"
APP_MACOS="$APP_CONTENTS/MacOS"
APP_RESOURCES="$APP_CONTENTS/Resources"
APP_BINARY="$APP_MACOS/$APP_NAME"
BUILD_DIR="$ROOT_DIR/build"
ICONSET_DIR="$BUILD_DIR/$APP_NAME.iconset"
ENTITLEMENTS="$ROOT_DIR/Resources/$APP_NAME.entitlements"

pkill -x "$APP_NAME" >/dev/null 2>&1 || true

SWIFT_BUILD_ARGS=(-c "$BUILD_CONFIGURATION")
if [[ "${UNIVERSAL_BINARY:-0}" == "1" ]]; then
    SWIFT_BUILD_ARGS+=(--arch arm64 --arch x86_64)
fi

swift build "${SWIFT_BUILD_ARGS[@]}"
BUILD_BINARY="$(swift build "${SWIFT_BUILD_ARGS[@]}" --show-bin-path)/$APP_NAME"

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_MACOS" "$APP_RESOURCES" "$BUILD_DIR"
cp "$BUILD_BINARY" "$APP_BINARY"
cp "$ROOT_DIR/Resources/Info.plist" "$APP_CONTENTS/Info.plist"
chmod +x "$APP_BINARY"

swift "$ROOT_DIR/script/generate_icon.swift" "$ICONSET_DIR"
iconutil -c icns "$ICONSET_DIR" -o "$APP_RESOURCES/$APP_NAME.icns"

if [[ -n "${SIGNING_IDENTITY:-}" ]]; then
    SELECTED_IDENTITY="$SIGNING_IDENTITY"
else
    SELECTED_IDENTITY="$(security find-identity -p codesigning -v \
        | awk -F'"' '/Apple Development:/ { print $2; exit }')"
    SELECTED_IDENTITY="${SELECTED_IDENTITY:--}"
fi

swift "$ROOT_DIR/script/generate_icon.swift" "$BUILD_DIR/TermHereGlass.iconset" --alias
iconutil -c icns "$BUILD_DIR/TermHereGlass.iconset" -o "$APP_RESOURCES/TermHereGlass.icns"

if [[ "$SELECTED_IDENTITY" == "-" ]]; then
    codesign \
        --force \
        --sign - \
        --entitlements "$ENTITLEMENTS" \
        "$APP_BUNDLE"
else
    codesign \
        --force \
        --options runtime \
        --sign "$SELECTED_IDENTITY" \
        --entitlements "$ENTITLEMENTS" \
        "$APP_BUNDLE"
fi

codesign --verify --deep --strict --verbose=2 "$APP_BUNDLE"

open_app() {
    /usr/bin/open -n "$APP_BUNDLE"
}

case "$MODE" in
    run)
        open_app
        ;;
    --package|package)
        printf '%s\n' "$APP_BUNDLE"
        ;;
    --debug|debug)
        lldb -- "$APP_BINARY"
        ;;
    --logs|logs)
        open_app
        /usr/bin/log stream --info --style compact --predicate "process == \"$APP_NAME\""
        ;;
    --telemetry|telemetry)
        open_app
        /usr/bin/log stream --info --style compact --predicate "subsystem == \"$BUNDLE_ID\""
        ;;
    --verify|verify)
        open_app
        sleep 1
        pgrep -x "$APP_NAME" >/dev/null
        ;;
    *)
        echo "usage: $0 [run|--package|--debug|--logs|--telemetry|--verify]" >&2
        exit 2
        ;;
esac
