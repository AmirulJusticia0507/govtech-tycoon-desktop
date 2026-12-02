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

## Task completion workflow

- After completing each requested task, review the changed files and commit the finished work with a concise, relevant commit message.
- Push that commit to the current task branch, then continue to the next clearly defined task in the active request without waiting for confirmation.
- Do not commit unrelated user changes. If the worktree contains pre-existing changes, keep them out of the commit unless they are part of the task.
- Do not force-push, rewrite published history, or push to a protected/default branch when repository policy forbids it. If the required push is unavailable or unsafe, report the specific blocker and leave the commit ready for review.
- Follow higher-priority safety, permission, and repository policies. This workflow does not authorize destructive actions or bypass required approval for restricted operations.

## UI direction

The proposed visual direction is a dark command-center interface. Use clear status colors and ensure HUD overlays do not block map interactions except where controls are active.
