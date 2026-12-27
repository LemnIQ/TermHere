#!/usr/bin/env bash
# Build a Finder installer from the exact signed ZIP intended for release.
# Usage: NOTARY_PROFILE=... ./script/package_dmg.sh dist/TermHere-0.1.10.zip
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
zip="${1:-$root/dist/TermHere.zip}"
stage="$(mktemp -d)"
mount="$stage/mounted"
cleanup() {
    if [[ -d "$mount/TermHere.app" ]]; then
        diskutil eject "$mount" || return 1
    fi
    rm -rf "$stage"
}
trap cleanup EXIT
ditto -x -k "$zip" "$stage"
app="$stage/TermHere.app"
codesign --verify --deep --strict "$app"
xcrun stapler validate "$app"
version="$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
output="$root/dist/TermHere-$version.dmg"
mkdir -p "$root/dist"
if [[ -e "$output" ]]; then
    echo "Move the existing $output before rebuilding." >&2
    exit 1
fi

swift "$root/script/dmg/background.swift" "$stage"
# Pin the Finder metadata writer. It builds without automating Finder.
uvx --from 'dmgbuild==2.0.0' dmgbuild -s "$root/script/dmg/layout.py" \
    -D stage="$stage" TermHere "$stage/TermHere.dmg"
image="$stage/TermHere.dmg"
# Confirm that a copy from the disk still passes strict signing checks.
# In particular, hiding the .app extension can add disallowed FinderInfo.
mkdir "$mount"
hdiutil attach -readonly -nobrowse -mountpoint "$mount" "$image"
[[ "$(readlink "$mount/Applications")" == /Applications ]]
ditto "$mount/TermHere.app" "$stage/check/TermHere.app"
diff -rq "$app" "$stage/check/TermHere.app"
codesign --verify --deep --strict "$stage/check/TermHere.app"
diskutil eject "$mount"
identity="${SIGNING_IDENTITY:-$(security find-identity -p codesigning -v | awk -F'"' '/Developer ID Application:/ {print $2; exit}')}"
[[ -n "$identity" ]] || { echo "Missing Developer ID Application identity" >&2; exit 1; }
codesign --sign "$identity" --timestamp "$image"
if [[ -n "${NOTARY_PROFILE:-}" ]]; then
    xcrun notarytool submit "$image" --keychain-profile "$NOTARY_PROFILE" \
        --wait --output-format json > "$stage/response.json"
    cat "$stage/response.json"
    [[ "$(plutil -extract status raw "$stage/response.json")" == Accepted ]]
    xcrun stapler staple "$image"
    xcrun stapler validate "$image"
    spctl --assess --type open --context context:primary-signature --verbose=2 "$image"
else
    echo "DMG notarization skipped. Set NOTARY_PROFILE for distribution." >&2
fi
codesign --verify --strict "$image"
mv "$image" "$output"
shasum -a 256 "$output"
