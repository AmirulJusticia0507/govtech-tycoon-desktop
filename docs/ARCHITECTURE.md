# Proposed architecture

The repository now contains an initial implementation of this design. The frontend HUD and C++ engine source are present, but the Godot web export is not yet embedded and the C++/desktop toolchains still need to be validated.

## Components

| Component | Planned responsibility |
| --- | --- |
| Vue + TypeScript UI | HUD, player controls, and presentation of game state |
| Pinia store | Current frontend snapshot and UI state |
| Web Worker + C++/Wasm | Simulation ticks and game-rule calculations off the UI thread |
| Godot web export | City map rendering, camera movement, and map selection |
| Tauri + Rust | Thin desktop shell, window, and local save-file I/O |

## Data flow

```text
Player controls → Vue UI / Pinia → simulation worker → C++/Wasm
                                      ↓ snapshot
                                  Vue UI / Pinia → Godot map bridge
Godot selection → map bridge → Vue UI / Pinia
Save/load request → Tauri file command → local save file; restored simulation state returns to C++
```

Keep simulation rules independent of rendering and operating-system APIs. The map should render supplied state rather than compute game economy or satisfaction. The UI should communicate with the map through one bridge module rather than calling browser globals from individual components.

## Tick and snapshot proposal

The worker advances the simulation at a selected speed, asks the engine for a state snapshot, then publishes that snapshot to the UI. The UI updates visible metrics and forwards relevant map state. Tick duration, snapshot format, and whether state is transferred as JSON or a binary structure remain implementation decisions.

## Build sequence

1. Scaffold the Tauri and Vue application.
2. Build the simulation as a Wasm module and load it from a worker.
3. Export the Godot map for web and verify it within the desktop webview.
4. Connect state and events through documented bridge interfaces.
5. Package the frontend and native shell together.

Godot web threading and cross-origin isolation requirements must be checked against the chosen export settings before packaging.
