# Project Horizon

Project Horizon is a Godot 4 mobile-first 2.5D action adventure prototype built with procedural primitive art. It turns the shared game brief into a playable four-chapter campaign slice with keyboard and touch controls.

## Play

Open this folder in Godot 4.3 or later and press **F6** or **F5**. No imported assets are required.

- **WASD / arrow keys:** move through the adventure lane
- **Space:** jump
- **J:** use the Sunblade
- **E:** interact with the beacon / begin the campaign
- On-screen buttons: move, jump, strike and use on phones and tablets

The four chapters introduce frontier exploration and combat, a fast salt-flat skiff run, three-dimensional underwater salvage, and an aircraft ring flight. Collect Echo shards and clear enemies before activating each chapter's beacon. The campaign is an early playable prototype, not yet a three-hour finished game.

## Android APK

The `Android` export preset targets arm64 and armv7 debug builds. Install Godot's matching Android export templates and Android SDK/JDK in the editor before exporting locally. In Godot, use **Project → Export → Android → Export Project**. Pushing a version tag such as `v0.1.0` builds the APK with GitHub Actions, saves it as a workflow artifact, and publishes it as a prerelease download on the repository's GitHub Releases page. This is a debug signed APK for testing, not a Play Store release build.

## Scope

This first build uses generated geometry and simple combat so the game can run without third-party art or audio. The chapter progression, controls, touch HUD, and build workflow are in place; narrative missions, save data, finished animation, authored levels, audio, and store-ready signing remain future production work.
