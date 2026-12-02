# Roadmap

Legend: `[x]` source/configuration is present; `[ ]` remains unfinished or has not been validated with its required toolchain.

## 1. Project foundation

- [x] Scaffold Tauri 2, Vue 3, TypeScript, Tailwind CSS, and Pinia.
- [x] Add a reproducible frontend build (`npm ci` then `npm run build`).
- [x] Add the C++20 simulation project and Emscripten build target.
- [x] Add the initial Godot map project; document web export steps.
- [x] Add worker/UI commands and a postMessage bridge for UI ↔ C++/Wasm ↔ Godot.
- [x] Add Godot web export preset and postMessage bridge source.
- [x] Build Godot web export successfully with the installed Godot version.
- [ ] Validate C++/Wasm ↔ HUD ↔ Godot round-trip inside Tauri after installing the toolchains.

## 2. Simulation

- [x] Define game, agency, citizen-ticket, and incident data structures in C++.
- [x] Implement tick-based demand, capacity, integration, budget, satisfaction, quarterly funding, and player commands.
- [x] Add seedable random incident generation.
- [x] Add native C++ edge-case and deterministic-seed self-tests (`npm run test:engine`).
- [ ] Run C++ self-tests and Emscripten build; CMake, a C++ compiler, and Emscripten are unavailable in this environment.
- [ ] Balance the economy through a full playtest after the desktop build runs.

## 3. Gameplay and interface

- [x] Build the command-center HUD and interactive agency map prototype.
- [x] Add agency selection, integration purchases, server purchases, and ticket/incident actions.
- [x] Show budget, IKM, service load, tickets, incidents, and infrastructure status.
- [x] Add browser local save/load and Tauri app-data save/load commands.
- [x] Add the Godot export preset and conditional map embedding.
- [x] Add technician hiring and a cloud autoscaling research upgrade.
- [x] Add a persisted reduced-effects graphics/performance setting.

## 4. Desktop release

- [x] Add native save-file commands in the thin Tauri shell; simulation rules remain in C++.
- [ ] Install Rust/Tauri and Emscripten toolchains, then validate desktop save/load and packaging.
- [x] Add keyboard shortcuts for pause and simulation speed.
- [x] Add a local desktop graphics/performance preference.
- [ ] Produce and inspect a packaged desktop build; Rust/Cargo is unavailable in this environment.
- [ ] Playtest a full campaign and tune the economy in the packaged build.
