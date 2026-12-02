# Roadmap

All items below are planned; none are implemented in the current repository.

## 1. Project foundation

- [ ] Scaffold Tauri 2 with Vue 3, TypeScript, Tailwind CSS, and Pinia.
- [ ] Add a reproducible frontend development and production build.
- [ ] Create the C++ simulation project and an Emscripten build target.
- [ ] Create a minimal Godot map project and document its web export requirements.
- [ ] Prove a basic message round-trip between UI, simulation worker, and map.

## 2. Simulation

- [ ] Define game state, agency, server, and incident data structures.
- [ ] Implement tick-based demand, capacity, integration, budget, and satisfaction calculations.
- [ ] Add incidents with deterministic tests or seedable randomness.

## 3. Gameplay and interface

- [ ] Build the map view and command-center HUD.
- [ ] Add agency details, infrastructure purchases, staffing, and data-hub integration.
- [ ] Show service tickets, incidents, infrastructure health, and budget changes.
- [ ] Add save/load and a quarterly evaluation loop.

## 4. Desktop release

- [ ] Implement and validate native save-file handling.
- [ ] Add desktop controls and performance settings.
- [ ] Document packaging prerequisites and produce a test build.
- [ ] Playtest a complete campaign and adjust balance.
