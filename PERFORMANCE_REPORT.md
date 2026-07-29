# Performance report

Measurements are added only after the relevant build runs.

| Measurement | Result | Status |
|---|---:|---|
| Headless 1,000-seed deterministic test | 244–754 ms across repeated runs | Measured on development Mac |
| Raw exported Web/PWA files | 40.22 MB | Measured |
| Gzip-compressed Web/PWA archive | 11.60 MB | Measured |
| WebAssembly payload | 37.70 MB raw / 9.44 MB gzip | Measured |
| Game data package | 2.15 MB raw / 2.10 MB gzip | Measured |
| Desktop cold start | Pending | Not measured |
| Desktop cached start | Pending | Not measured |
| Recent iPhone frame rate/memory | — | Device unavailable |
| Recent Android frame rate/memory | — | Device unavailable |

Targets are 60 FPS on suitable modern phones and a stable playable 30 FPS on the minimum tested device. These are targets, not current claims.

The in-app Chromium browser rendered the exported first-tap screen successfully. Canvas interaction timing, frame rate, memory, cached service-worker launch, and physical-phone behavior have not been measured.
