# shabi cars — 3D Android driving game

A starter 3D driving simulator made with **Godot 4.3**. It builds a simple world that transitions from a modern city into a Kerala-style village, with a red sports car, chase camera, keyboard controls and on-screen touch controls.

## Included
- Procedurally built 3D city and village environment
- Player sports car with basic arcade driving
- Follow camera and speed display
- Touch buttons for steering, accelerator and brake
- Keyboard controls for desktop testing

## Run on a computer
1. Install Godot **4.3 or newer** from https://godotengine.org/download
2. Extract this ZIP.
3. In Godot, choose **Import** and select `project.godot`.
4. Press **F6** or **F5** to run.

Controls:
- W / Up: accelerate
- S / Down: brake / reverse
- A / Left: steer left
- D / Right: steer right

On Android, use the on-screen buttons.

## Build an Android APK
You need a computer (Windows, macOS or Linux) for the standard Godot Android export workflow.

1. Install Godot 4.3+.
2. Install **OpenJDK 17**.
3. Install the Android SDK using Android Studio (SDK Platform, Platform-Tools, Build-Tools and Command-line Tools).
4. In Godot, open **Editor → Editor Settings → Export → Android** and set the Java SDK Path and Android SDK Path.
5. Install the Godot **Export Templates** matching your Godot version from **Editor → Manage Export Templates**.
6. Open **Project → Export**. Add an **Android** preset.
7. Set a unique package name such as `com.shabicars.game`. For a test build, enable **Runnable** if shown.
8. Choose **Export Project**, select an output such as `shabi-cars.apk`, and export.
9. Copy the APK to your Android phone and install it. If Android blocks installation, allow installation from that file manager/source in Android settings.

For a Play Store release, create and safely store a signing keystore, configure release signing in the Android export preset, and export an **AAB** if required by the current Play Console rules. Never share your keystore or passwords.

Official docs:
- Godot Android export: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
- Godot download: https://godotengine.org/download
- Android Studio: https://developer.android.com/studio

## Important
This is a playable starter prototype, not a finished commercial game. The cars and scenery are simple shapes generated in code; there are no licensed car models, detailed traffic AI, missions, save system or sound effects yet. The APK must be exported with Godot and the Android toolchain on a computer.


## Optional: build APK on GitHub Actions from a phone

This project includes `.github/workflows/android-apk.yml` and `export_presets.cfg`.
After uploading the **contents** of this folder to a GitHub repository on the `main` branch:
1. Open the repository on GitHub.
2. Tap **Actions** and select **Build SHABI CARS Android APK**.
3. Tap **Run workflow** if it has not started automatically.
4. When the run finishes, open it and download the `shabi-cars-apk` artifact.

The workflow uses a community Godot CI container. If the Android export fails because the container image lacks a matching export template or SDK setup, use the build log to identify the missing dependency and update the workflow/container version. GitHub Actions availability and usage limits depend on the account.
