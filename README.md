# Project Horizon: Beyond the Unknown

A **Cinematic 2.5D Action-Adventure** built with **Godot 4.3** (`Mobile` renderer), inspired by classic Java-era side-scrolling action-adventure games and modernized with 3D environments, dynamic lighting, multi-vehicle gameplay, bosses, puzzles, and responsive Android phone & tablet controls.

## Story & Chapters (16 Stages Across 4 Chapters)

1. **Chapter 1 — The Lost Island** (*Land Adventure*)
   - `1-1 Emerald Canopy`: Jungle exploration, ancient ruins, drones & temple guards.
   - `1-2 Sunken Courtyard`: Temple traps, laser grids, switch gates & submerged basins.
   - `1-3 Canyon Run`: High-speed **Horizon Trailbike** escape across collapsing bridges.
   - `1-4 Temple of the Sun Guardian`: Sanctum gauntlet & **Boss: Stone Colossus**.

2. **Chapter 2 — Beneath the Waves** (*Underwater Adventure*)
   - `2-1 Coral Trench`: Deep-sea diving, **oxygen management**, electric reefs & predators.
   - `2-2 Bioluminescent Caves`: Dark caverns illuminated by your diving headlamp & pressure gates.
   - `2-3 Deep Sea Patrol`: Pilot the **Nautilus-IV Submarine** with torpedoes & sonar pulses.
   - `2-4 Abyssal Citadel`: Sunken fortress & **Boss: Leviathan Kraken**.

3. **Chapter 3 — Into the Sky** (*Flying Adventure*)
   - `3-1 Cloudbreak Ascent`: Pilot the **Horizon Striker** aircraft through aerial interceptors.
   - `3-2 Tempest Ridge`: Navigate a treacherous mountain passage with storm hazards.
   - `3-3 Floating Bastion`: Board an airborne dreadnought deck on foot to disable shield reactors.
   - `3-4 Eye of the Storm`: Aerial showdown & **Boss: Sky Dreadnought**.

4. **Chapter 4 — The Final Secret** (*Final Chapter*)
   - `4-1 Obsidian Gate`: Underground civilization, multi-tier conduit locks & sentinel mechs.
   - `4-2 Clockwork Core`: Energy-conduit puzzles & **Hover-Bike** reactor escape.
   - `4-3 Hall of Echoes`: Submerged prime conduit transitioning into a vertical vault ascent.
   - `4-4 Heart of the Horizon`: **Boss: Archon Warden & The Horizon Core** + final revelation.

## Lost Crown–Inspired Combat & Metroidvania Systems

- **Fluid 2.5D Combat**: 3-hit directional melee combo, Up+Attack Rising Launcher, Air Combo, Down+Attack Plunge Strike, 3D slash crescent arcs, and hitstop feedback.
- **Parry & Reckoning Counter**: Enemies & Bosses telegraph strikes with **Golden Glints** (parryable for instant time-freeze Reckoning Counter + reflected projectiles + Athra Surge gain) or **Crimson Glints** (unblockable — Dodge through with i-frames).
- **Chakram, Shadow Anchor & Athra Surge**: Throw 8-way spinning Chakrams to damage enemies or trigger distant puzzle switches, set a **Shadow Anchor** to warp back across timed/vertical chambers, heal with **Elixir Charges** refilled at Shrines, and unleash **Horizon Tempest** when Surge hits 100%.
- **Horizon Amulets & Live Minimap**: Equip Amulets (`Viper's Edge`, `Chrono Mirror`, `Core Magnet`, `Surge Dynamo`, `Skyward Wing`, `Tide Walker`, `Phoenix Ember`, `Blast Amplifier`) and track Shrines, Relics, Gates, and Bosses on the live corner minimap.

## Android & Multi-Platform Features

- **Ergonomic Touch Arc Controls**: Floating analog stick + *Lost Crown*-style right-side thumb arc (`BLADE`, `JUMP`, `PARRY`, `DODGE`, `CHAKRAM`, `SHADOW`, `ELIXIR`, `SURGE!`), scalable for both **Android phones** and **tablets**.
- **Gamepad & Keyboard Support**: Full controller & keyboard bindings (`WASD`/Arrows, `Space`/`Z` Jump, `J`/`X` Blade, `Q`/`U` Parry, `Shift`/`L` Dodge, `K`/`C` Chakram, `H`/`R` Elixir, `V`/`I` Surge, `T`/`O` Shadow Anchor, `Esc`/`P` Pause).
- **Scalable Graphics**: Adjustable 3D resolution scale, shadows, bloom/glow, screen shake, and 30/60 FPS cap.
- **Persistent Progression**: Automatic checkpoint beacons, 48 hidden Relic Shards, Energy Core upgrades workshop, and JSON save/settings persistence.

## Automated Android APK Builds

Every push to `main` (and every `v*` tag) triggers `.github/workflows/build-android-apk.yml`, which validates the project, imports resources in Godot 4.3 headless, exports `build/project-horizon.apk` (arm64-v8a + armeabi-v7a), and publishes it to **GitHub Releases** and Workflow Artifacts.
