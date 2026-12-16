# Trigger VR

Godot 4.3 OpenXR starter project targeting Meta Quest 3S and Quest 3.

## Build
The GitHub Actions workflow **Build Trigger VR Quest APK** exports an Android ARM64 APK. Pushes to `trigger-vr-build` and manual workflow runs trigger the build.

When the workflow succeeds, download the `TriggerVR-Quest-APK` artifact from its run page.

## Current prototype
- Procedurally generated indoor target sandbox.
- Controller-following hand proxy meshes.
- Fictional energy blaster with arcade target scoring.
- OpenXR scene setup and Android export preset.

## Important
This is an early prototype, not a finished or headset-validated game. The APK must be tested on Quest 3S/Quest 3. Controller bindings, Android OpenXR startup, and visual behavior may need fixes after the first headset test. The hand meshes are simple proxies, not realistic hand tracking. No real-world firearm simulation is included.
