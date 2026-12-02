# Godot map export

The current frontend map is a working UI prototype. `godot-map/` is a separate Godot 4 project and is not yet loaded by the frontend.

1. Install the matching Godot 4 export templates.
2. Run `npm run export:godot`; the checked-in Web preset exports to `public/godot/` and writes a `ready.txt` marker after a successful export.
3. Keep WebAssembly threads disabled for the first desktop integration. If threads are enabled later, configure and verify the required COOP/COEP headers in the Tauri development server and packaged webview.
4. The HUD detects the export marker, loads the Godot page in its viewport, and sends agency snapshots through `postMessage`. Godot posts selected agency IDs back to the parent window.

The Godot project contains source scenes and camera pan/zoom controls. The export, embedding, and bridge source are present but still need validation with the matching Godot export templates and a packaged desktop run.
