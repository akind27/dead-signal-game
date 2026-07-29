# Midnight Diner Rush

An original single-player kitchen arcade game built with Godot 4.6 for mobile browsers and desktop web.

Play: <https://akind27.github.io/dead-signal-game/>

## Game loop

Move with the on-screen joystick or WASD/arrows. Use the large action button or Space/E to pick up ingredients, chop, cook, plate, serve, and wash. Dash with the small button or Shift/Q.

- Salad: chopped tomato + chopped lettuce
- Fish plate: cooked fish + chopped tomato
- Food burns when left in the pan.
- Every served order returns a dirty plate that must be washed.
- The first order uses an animated arrow and one short instruction at a time.

Progress saves locally on the device. The game does not request an account, OpenAI credentials, or any API key.

## Run and verify

```sh
/opt/homebrew/bin/godot --path game
/opt/homebrew/bin/godot --headless --path game --script res://tests/test_runner.gd
/opt/homebrew/bin/godot --headless --path game --scene res://tests/view_smoke.tscn
/opt/homebrew/bin/godot --headless --path game --export-release Web ../public/game/index.html
npm test
npm run lint
```

The exported game is a landscape PWA. On iOS use Safari → Share → Add to Home Screen; on Android use the browser’s Install app action.
