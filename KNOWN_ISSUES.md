# Known issues

- Real iPhone and Android tests require physical devices and are not yet verified.
- Browser storage may be evicted by the operating system. The backup protects malformed writes, not OS eviction.
- Godot’s single-threaded Web export trades maximum performance for broader hosting and iOS compatibility.
- Generated key art is placeholder concept art; modular gameplay art remains intentionally replaceable.
- The weekly Black Frequency case is represented by three fragments and a teaser, not a full weekly mission.
- Notifications, accounts, signed server seeds, leaderboards, monetization, and synchronous multiplayer are intentionally absent.
- Automated DOM tools cannot drive Godot's canvas controls reliably in the current in-app browser, so the full exported case flow still needs a human browser pass even though project-level view smoke tests pass.
