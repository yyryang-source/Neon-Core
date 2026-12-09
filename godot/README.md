# Neon Core — native Godot migration

This is a work-in-progress Godot 4.4.1 / GDScript port of the validated browser RC2, not an embedded browser. The original `main` branch is retained until migration acceptance. Open `project.godot` in Godot and press F6 for the selected scene or F5 for the project. The entry scene is `scenes/main.tscn`.

## Implemented in this migration candidate (runtime verification pending)

- Native `CharacterBody2D` actors, `CollisionShape2D`, `StaticBody2D` obstacles, `Camera2D`, `AStarGrid2D`, `CanvasLayer`, `Control` menus and signals; 120 physics ticks per second.
- Arena: five waves, four enemy types, movement, aiming, dash, EMP, ranged combat, four camera options, three weapons and three hulls, gear upgrades and seeded obstacles.
- Seven practical training exercises, retry, skip, launch, wave selection, pause, reward and results UI, checkpoint storage in `user://`.
- Tactical: all seven modes, pure action resolver, enemy intent, resource effects, adaptive reactions, modules, seeded encounters, equipment, talents, events, Endless and JSON replay.
- Native keyboard/mouse and basic controller input, initial on-screen touch buttons; not yet equivalent to the original dual-joystick touch implementation.

## Acceptance and remaining parity work

This candidate was authored without a locally installed Godot executable. Static source packaging and baseline fixture generation are not Godot runtime tests. GitHub Actions installs Godot, imports the project, starts the scene and runs the headless smoke test. It must pass before this port is treated as runnable. The fixtures compare eleven actual legacy routes across all seven tactical modes, including each accepted action/reward and projected state. The smoke script also checks native actor/camera types, basic checkpoint restoration, tutorial mechanics and training isolation.

Remaining: confirm native compilation and run tests, then repair actual differences; match Arena RNG/spawn distribution, exact physics behavior, wave-boundary transient state, navigation, graphics and minimap, full dual touch sticks, controller menu navigation, music/effects, animation and particles, achievement/record persistence, original tactical keyboard bindings and seed/replay UI, rigorous malformed checkpoint atomicity, native exported builds and human/physical-device validation. These are parity gaps, not new game features. No feature parity or formal course competency is yet claimed.

## Run acceptance

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --quit-after 120
godot --headless --path . --script res://tests/smoke.gd
```

The Godot implementation was generated with ChatGPT assistance at the user's request to migrate the existing game. Personal modifications, verified learning and course approval must be established separately. Existing HTML5 competency documentation is historical evidence only and must not be represented as native Godot evidence. Do not submit this candidate as final until its relevant acceptance gates pass.
