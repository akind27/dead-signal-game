# Technical plan

- Engine: Godot 4.6.3, GDScript, GL Compatibility renderer.
- Runtime: one 640×360 responsive canvas with keyboard, pointer and multitouch input.
- State: deterministic station/ingredient state machines; JSON best-score save in `user://`.
- Art: original generated raster background, chef and icon; code-drawn stations, food, HUD and effects.
- Delivery: Godot Web export with progressive web app support, offline page and home-screen icons.
- Hosting: anonymous static GitHub Pages build plus the existing Sites deployment.
