# Test plan

Automated Godot tests verify:

- the first guided order and round timer;
- tomato/lettuce pickup, chopping, plating and salad completion;
- correct delivery, scoring and dirty-dish return;
- washing a dirty plate;
- cooking and burning fish;
- gameplay view initialization at the target viewport.

The web build verifies the rendered launcher, game entrypoint, exact WASM reconstruction and streamed WASM content type.

Manual release checks cover landscape phone layout, touch joystick/action holds, add-to-home-screen launch, offline reload after first load, and readable station/order icons at small screen sizes.
