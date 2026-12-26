# Logitech M170 Control Center (macOS 11+, Intel)

## Build with GitHub Actions
1. Create a GitHub repository and upload the contents of this folder.
2. Push to the `main` branch, or open Actions → Build macOS DMG → Run workflow.
3. Open the completed workflow run → Artifacts → `M170ControlCenter-macOS-Intel`.
4. Download and unzip the artifact to get `M170ControlCenter-macOS-Intel.dmg`.

## Local build
Requires Xcode Command Line Tools and Swift 5.5+:
```bash
swift build -c release
```

## Current scope
The app changes macOS global mouse tracking and scroll preference values and stores named profiles.
The HID indicator currently detects a generic mouse device, not a verified Logitech VID/PID match.
macOS may apply preference changes only after reconnecting the mouse or logging out/in.
The app does not change the M170's hardware DPI, firmware, battery telemetry, or button firmware.
Login-at-start is displayed as a future extension and is not enabled in this starter build.
The DMG is ad-hoc signed, not Developer ID notarized; Gatekeeper may require right-click → Open.
