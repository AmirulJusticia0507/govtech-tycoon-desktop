# Roadmap

Legend: `[x]` source/configuration is present; `[ ]` remains unfinished or has not been validated with its required toolchain.

## 1. Project foundation

- [x] Scaffold Tauri 2, Vue 3, TypeScript, Tailwind CSS, and Pinia.
- [x] Add a reproducible frontend build (`npm ci` then `npm run build`).
- [x] Add the C++20 simulation project and Emscripten build target.
- [x] Add the initial Godot map project; document web export steps.
- [x] Add worker/UI commands and a postMessage bridge for UI ↔ C++/Wasm ↔ Godot.
- [ ] Validate the complete event round-trip in a packaged desktop webview.

## 2. Simulation

- [x] Define game, agency, citizen-ticket, and incident data structures in C++.
- [x] Implement tick-based demand, capacity, integration, budget, satisfaction, quarterly funding, and player commands.
- [x] Add seedable random incident generation.
- [ ] Build and exercise the engine with Emscripten; Emscripten is not installed in the current environment.
- [ ] Add gameplay balance and edge-case checks.

## 3. Gameplay and interface

- [x] Build the command-center HUD and interactive agency map prototype.
- [x] Add agency selection, integration purchases, server purchases, and ticket/incident actions.
- [x] Show budget, IKM, service load, tickets, incidents, and infrastructure status.
- [x] Add browser local save/load and Tauri app-data save/load commands.
- [x] Add the Godot export preset and conditional map embedding.
- [x] Add technician hiring and a cloud autoscaling research upgrade.
- [ ] Add graphics and performance settings.

## 4. Desktop release

- [x] Add native save-file commands in the thin Tauri shell; simulation rules remain in C++.
- [ ] Install Rust/Tauri and Emscripten toolchains, then validate desktop save/load and packaging.
- [x] Add keyboard shortcuts for pause and simulation speed.
- [ ] Add desktop graphics settings.
- [ ] Produce and inspect a packaged desktop build.
- [ ] Playtest a full campaign and tune the economy.
