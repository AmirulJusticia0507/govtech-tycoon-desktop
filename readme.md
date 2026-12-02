# GovTech Tycoon — Desktop

An early desktop management simulation about modernizing a city's digital public services.

## Current status

The repository now contains a Vue command-center prototype, a C++20 simulation source with an Emscripten target, a Tauri 2 desktop shell, and a separate Godot map project. The frontend, Godot web export, Emscripten build, and deterministic C++ campaign checks have passed. The Godot map loads when its export marker is present. The desktop build still needs Visual Studio C++ Build Tools and the Windows SDK; the packaged round-trip has not been verified.

Game rules and simulation state belong to the C++ engine. The Web Worker loads its Wasm build and sends commands/snapshots. Tauri's small Rust shell only provides desktop file access and window packaging.

## Stack

- Tauri 2 for the native desktop shell
- Vue 3, TypeScript, Tailwind CSS 4, and Pinia for the HUD
- C++20 compiled with Emscripten for game simulation
- Godot 4 web export for the planned city-map viewport

## Requirements

- Node.js and npm for the frontend
- Emscripten SDK activated in the current terminal for `npm run build:wasm` and `npm run test:engine`
- CMake for the optional CMake-native targets under `core-engine/`
- Rust plus Visual Studio C++ Build Tools and Windows SDK for Tauri development and packaging
- Godot 4 with matching export templates for the map export

## Run

```sh
npm ci
npm run build:wasm
npm run export:godot
npm run dev
```

The Godot export is optional for the frontend fallback map; the C++/Wasm build is required for live simulation.

For desktop development and packaging, after installing Rust/Cargo, CMake, and Emscripten:

```sh
npm run tauri dev
npm run tauri build
```

Run deterministic C++ edge-case checks and the seeded one-year economy scenario through Emscripten and Node:

```sh
npm run test:engine
```

Tauri builds the C++/Wasm engine and Godot web map before starting the frontend or packaging. Browser-only frontend assets can be compiled with `npm run build`.

During play, `Space` pauses or resumes the simulation, while `1`, `2`, and `3` select 1×, 2×, and 4× speed.

## Project layout

```text
core-engine/       C++ simulation and Emscripten target
docs/              Architecture, design, and Godot export notes
godot-map/         Godot city-map source project
src/               Vue HUD, Pinia store, and Wasm worker
src-tauri/         Thin Tauri shell and native save-file commands
```

See [TODO.md](TODO.md) for completed foundation work and remaining tasks. Economy test results are in [docs/PLAYTEST.md](docs/PLAYTEST.md), and Godot export instructions are in [docs/GODOT_EXPORT.md](docs/GODOT_EXPORT.md).
