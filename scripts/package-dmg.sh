#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"
APP_DIR="$BUILD_DIR/KeyMe.app"
STAGING_DIR="$BUILD_DIR/dmg-staging"
VERSION="${VERSION:-1.0.0}"
DMG_PATH="$BUILD_DIR/KeyMe-${VERSION}.dmg"
ENTITLEMENTS="$ROOT_DIR/KeyMe.entitlements"

# Use explicit SIGN_IDENTITY, or auto-detect Developer ID Application, or fall back to ad-hoc ("-").
if [[ -z "${SIGN_IDENTITY:-}" ]]; then
    DETECTED_ID="$(security find-identity -v -p codesigning 2>/dev/null | grep "Developer ID Application" | head -n 1 | sed -E 's/.*"([^"]+)".*/\1/' || true)"
    SIGN_IDENTITY="${DETECTED_ID:--}"
fi

"$ROOT_DIR/scripts/build-app.sh"

echo "Signing KeyMe.app with identity: $SIGN_IDENTITY"
if [[ "$SIGN_IDENTITY" == "-" ]]; then
    codesign --force --deep --sign - --entitlements "$ENTITLEMENTS" "$APP_DIR"
else
    codesign --force --deep --sign "$SIGN_IDENTITY" \
        --options runtime \
        --timestamp \
        --entitlements "$ENTITLEMENTS" \
        "$APP_DIR"
fi

echo "Verifying app signature..."
codesign --verify --deep --strict --verbose=2 "$APP_DIR"

echo "Staging DMG contents..."
rm -rf "$STAGING_DIR" "$DMG_PATH"
mkdir -p "$STAGING_DIR"
cp -R "$APP_DIR" "$STAGING_DIR/KeyMe.app"
ln -s /Applications "$STAGING_DIR/Applications"

echo "Creating DMG..."
hdiutil create -volname "KeyMe" -srcfolder "$STAGING_DIR" -ov -format UDZO "$DMG_PATH"
rm -rf "$STAGING_DIR"

if [[ "$SIGN_IDENTITY" != "-" ]]; then
    echo "Signing DMG..."
    codesign --force --sign "$SIGN_IDENTITY" --timestamp "$DMG_PATH"

    if [[ -n "${NOTARY_PROFILE:-}" ]]; then
        echo "Submitting DMG for Apple notarization (profile: $NOTARY_PROFILE)..."
        xcrun notarytool submit "$DMG_PATH" --keychain-profile "$NOTARY_PROFILE" --wait
        echo "Stapling notarization ticket..."
        xcrun stapler staple "$DMG_PATH"
        spctl --assess --type open --context context:primary-signature -v "$DMG_PATH"
    else
        echo "Note: Set NOTARY_PROFILE=<keychain-profile> to automatically notarize and staple."
    fi
else
    echo "Note: Packaged with ad-hoc signature. Set SIGN_IDENTITY=\"Developer ID Application: ...\" for distribution."
fi

echo "Packaged installer at: $DMG_PATH"
