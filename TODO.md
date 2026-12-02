# Roadmap

Legend: `[x]` source/configuration is present; `[ ]` remains unfinished or has not been validated with its required toolchain.

## 1. Project foundation

- [X] Scaffold Tauri 2, Vue 3, TypeScript, Tailwind CSS, and Pinia.
- [X] Add a reproducible frontend build (`npm ci` then `npm run build`).
- [X] Add the C++20 simulation project and Emscripten build target.
- [X] Add the initial Godot map project; document web export steps.
- [X] Add worker/UI commands and a postMessage bridge for UI ↔ C++/Wasm ↔ Godot.
- [X] Add Godot web export preset and postMessage bridge source.
- [X] Build Godot web export successfully with the installed Godot version.
- [ ] Validate C++/Wasm ↔ HUD ↔ Godot round-trip inside a packaged Tauri webview; same-origin CSP was fixed and the package rebuilt, but the updated runtime still needs inspection.

## 2. Simulation

- [X] Define game, agency, citizen-ticket, and incident data structures in C++.
- [X] Implement tick-based demand, capacity, integration, budget, satisfaction, quarterly funding, and player commands.
- [X] Add seedable random incident generation.
- [x] Add and run C++ edge-case and deterministic-seed self-tests through Emscripten/Node (`npm run test:engine`).
- [x] Build the C++ simulation as a worker-ready Wasm module (`npm run build:wasm`).
- [x] Run a seeded 360-day economy playtest and tune quarterly funding (`core-engine/tests/campaign_playtest.cpp`).
- [ ] Run a full interactive campaign after the desktop build is available.

## 3. Gameplay and interface

- [X] Build the command-center HUD and interactive agency map prototype.
- [X] Add agency selection, integration purchases, server purchases, and ticket/incident actions.
- [X] Show budget, IKM, service load, tickets, incidents, and infrastructure status.
- [X] Add browser local save/load and Tauri app-data save/load commands.
- [X] Add the Godot export preset and conditional map embedding.
- [X] Add technician hiring and a cloud autoscaling research upgrade.
- [X] Add a persisted reduced-effects graphics/performance setting.

## 4. Desktop release

- [X] Add native save-file commands in the thin Tauri shell; simulation rules remain in C++.
- [x] Install Rust/Cargo and Emscripten toolchains.
- [x] Install MSVC C++ Build Tools and Windows SDK; native desktop executable compiles.
- [X] Add keyboard shortcuts for pause and simulation speed.
- [X] Add a local desktop graphics/performance preference.
- [x] Produce and inspect Windows MSI and NSIS desktop packages (x64).
- [ ] Playtest a full interactive campaign and verify the economy in the packaged build.
