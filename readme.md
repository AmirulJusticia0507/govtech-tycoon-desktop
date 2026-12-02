# GovTech Tycoon — Desktop

GovTech Tycoon is a planned management simulation about modernizing a city's digital public services. The intended desktop build combines a Vue interface, a C++ simulation compiled to WebAssembly, a Godot city map, and a Tauri shell.

> **Project status:** documentation and concept only. This repository does not yet contain application source code, dependency manifests, build scripts, or runnable game features.

## Planned technology

- **Desktop shell:** Tauri 2 (Rust)
- **Interface:** Vue 3, TypeScript, Tailwind CSS, and Pinia
- **Simulation:** C++20 compiled with Emscripten to WebAssembly
- **City map:** Godot 4 web export

These are proposed choices, not implemented or verified dependencies. In particular, the frontend plan is Vue; Next.js is not part of the current architecture.

## Intended gameplay

Players improve public services by connecting government agencies, expanding server and network capacity, managing budgets and staff, and responding to incidents such as outages, traffic surges, and cyberattacks. Public satisfaction (IKM), unresolved citizen tickets, infrastructure health, and the city budget shape progress.

## Repository today

```text
README.md                 Project overview and status
AGENTS.md                 Guidance for future code contributions
TODO.md                   Proposed implementation roadmap
docs/ARCHITECTURE.md      Planned system boundaries and data flow
docs/DESIGN.md            Gameplay and interface concept
```

## Development

There is no runnable development or build command yet. The commands below become applicable after the corresponding app, package manifest, and Tauri configuration have been added:

```sh
npm install
npm run build:wasm
npm run tauri dev
npm run tauri build
```

The first implementation milestone is to scaffold the Tauri/Vue app and decide how the Godot web export and Wasm artifacts will be built and served.
