# Contributor guidance

This repository currently contains project documentation only. Do not assume that the planned application, toolchain, scripts, or runtime integrations exist until they are added and verified.

## Planned layer boundaries

- `core-engine/`: portable simulation rules and state; no UI or operating-system dependencies.
- `godot-map/`: city rendering, camera controls, and map input; no budget or satisfaction calculations.
- `src/`: HUD, application state, and worker/bridge coordination.
- `src-tauri/`: desktop window and native file operations.

Keep this architecture aligned with [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Treat it as a proposal until implementation decisions are recorded in code and configuration.

## Planned communication

- Simulation worker publishes snapshots for the frontend store.
- A frontend bridge module sends map state to Godot and receives selected agency IDs.
- Tauri handles local save/load and desktop-specific behavior.

Validate actual interfaces against the implementation before documenting them as established contracts.

## UI direction

The proposed visual direction is a dark command-center interface. Use clear status colors and ensure HUD overlays do not block map interactions except where controls are active.
