# Godot map export

The current frontend map is a working UI prototype. `godot-map/` is a separate Godot 4 project and is not yet loaded by the frontend.

1. Install the matching Godot 4 export templates.
2. Open `godot-map/project.godot` in Godot and create a Web export preset targeting `public/godot/index.html`.
3. Keep WebAssembly threads disabled for the first desktop integration. If threads are enabled later, configure and verify the required COOP/COEP headers in the Tauri development server and packaged webview.
4. Export the project and load its HTML entry point inside the HUD viewport.
5. Wire frontend snapshots to the Godot `update_city_state` method and route map selection events back through `godotBridge.ts`.

The Godot project contains source scenes and camera pan/zoom controls, but its export, embedding, and bridge have not yet been verified.
