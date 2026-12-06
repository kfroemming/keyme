# KeyMe

A minimal, translucent floating key-press & keybind overlay for macOS. Designed for demonstrating keyboard shortcuts, gaming binds, and combos to an observer in real time.

## Features
- **Minimal Translucent Overlay**: Floats above all windows and full-screen apps with configurable opacity (`30%`, `42%`, `60%`, `80%`).
- **Custom Bind Labels**: Map keys or chords (e.g. `⌘+K`, `⌘+⇧+P`, `W`) to readable labels so observers see *what* each press does.
- **Click-Through Mode**: Let mouse clicks pass right through the overlay.
- **Privacy Controls**: One-click Pause/Resume and `All Keys` vs `Shortcuts Only` filter from the menu bar.
- **Global & In-App Capture**: Uses `CGEventTap` for global capture across all apps (with `NSEvent` fallback).

## Build & Package Locally

```bash
# Run unit tests
swift test

# Build KeyMe.app and package KeyMe-1.0.0.dmg
./scripts/package-dmg.sh
```

### Signed & Notarized Direct Distribution

```bash
# 1. Store notarization credentials once (requires Apple Developer account)
xcrun notarytool store-credentials "keyme-notary" \
  --apple-id "you@example.com" \
  --team-id "YOUR_TEAM_ID" \
  --password "app-specific-password"

# 2. Build, sign with Developer ID Application, notarize, and staple the DMG
SIGN_IDENTITY="Developer ID Application: Your Name (YOUR_TEAM_ID)" \
NOTARY_PROFILE="keyme-notary" \
./scripts/package-dmg.sh
```

## GitHub Pages & Automated Releases
- **Site**: `docs/` contains the landing page with a live interactive overlay demo. Pushing to `main` triggers `.github/workflows/pages.yml` to deploy to GitHub Pages.
- **Releases**: Pushing a tag like `v1.0.0` triggers `.github/workflows/release.yml` to test, build, sign/notarize (when repo secrets are configured), and attach the `.dmg` to the GitHub Release.
