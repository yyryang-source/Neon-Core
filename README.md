# Neon Core — Godot 4.4.1

Native GDScript space combat and tactical survival game, migrated from the HTML5 RC2 prototype. No browser or JavaScript is required to play this Godot project.

## Play

Open `godot/project.godot` in Godot 4.4.1 (or a compatible Godot 4 version), then press F5. The entry scene is `godot/scenes/main.tscn`. In the repository this project is under `godot/`. The standalone source archive opens directly in Godot after extraction.

- **Flight Training**: seven practical lessons covering movement, projectile hits, dash, EMP, camera selection, live combat and upgrades. Retry or skip; training does not carry into campaign progress.
- **Arena**: five combat waves, four enemy types, four camera modes, three weapons and three hulls, upgrade choices, seeded maps, mission drills and wave checkpoints. WASD/arrows move; mouse aims; click or F fires; Shift dashes; Space activates EMP; Escape pauses. Settings include effects, music and shake. Touch and standard controller controls are also implemented, pending physical-device evaluation.
- **Tactical Survival**: seven modes (Training, Standard, Expert, Adaptive, Expedition, Rogue and Endless). Read the enemy intent, inspect the forecast, select actions and upgrade between waves. Click actions or use number keys. R restarts. Seed selection and replay files are available. Local achievements and records track progress.

## Architecture and evidence

| Area | Native implementation |
| --- | --- |
| Simulation and state | `scripts/arena.gd`, `scripts/tactical.gd` |
| Native player and collision | `scripts/ship.gd` (`CharacterBody2D`, `CollisionShape2D`) |
| Camera and navigation | `scripts/arena.gd` (`Camera2D`, `AStarGrid2D`) |
| UI, input, audio and checkpoints | `scripts/main.gd`, `scripts/touch_pad.gd`, `scripts/minimap.gd` |
| Records and achievements | `scripts/profile.gd` |
| Regression tests | `tests/smoke.gd`, `tests/legacy_routes.json`, `tests/arena_legacy.json` |

## Verification

```sh
godot --headless --path godot --editor --import --quit
godot --headless --path godot --quit-after 120
godot --headless --path godot --script res://tests/smoke.gd
```

The prior Godot migration revision `49d7c176` passed 900 checks with zero failures ([CI](https://github.com/yyryang-source/Neon-Core/actions/runs/48256931354)). The current submission candidate expands the checks to compare original map and enemy spawn fixtures, restore cooldown and velocity state, reject invalid checkpoint positions without mutation, and verify profile updates. See the latest [Godot workflow](https://github.com/yyryang-source/Neon-Core/actions/workflows/godot-migration.yml) for actual results on this candidate. Native physics and procedural presentation are not identical pixel-for-pixel to the browser game. Human playtesting, exported binary and physical-device evaluation remain separate from headless validation.

## Competency Claims

### Yourui Yang (yyryang-source)

This is a self-directed project, separate from Recall or Fall. Under the [ECS 179 competency-claim policy](https://github.com/dr-jam/GameplayProgramming#competency-claims), it provides three proposed Developed claims, subject to instructional-team scope approval and personal evidence. The project was migrated with ChatGPT assistance. The code and automated tests are technical evidence, not proof of independent student mastery. I requested the standalone game, identified missing movement and camera controls, required beginner training, and directed the migration to native Godot without further feature expansion. I have not documented independent code modifications or personal test results; those must be supplied truthfully before submission.

### Game Systems — Developed (proposed)

**Problem and approach.** The original turn-based game did not offer spatial movement. The native Arena combines player movement, collision, aiming, attacks, enemy navigation, cooldowns, health, equipment and progression. CharacterBody2D actors and static collision shapes handle movement and obstacles; a fixed physics tick controls combat. Gear profiles and rewards change subsequent gameplay. The tactical resolver retains the seven original modes rather than replacing them.

**Evidence.** [Arena simulation](godot/scripts/arena.gd), [native actor](godot/scripts/ship.gd), [tactical rules](godot/scripts/tactical.gd), [native tests](godot/tests/smoke.gd), [legacy routes](godot/tests/legacy_routes.json), [spawn fixtures](godot/tests/arena_legacy.json). The previous 900-check run verified original tactical route state and the native tutorial. The candidate adds seeded layout and spawn checks.

**Contribution and assistance.** I requested movement/camera systems and native Godot migration while retaining the existing game. ChatGPT wrote the GDScript and tests and ran CI. To substantiate the level, I still need to personally adapt or explain a specific existing mechanic, test it and document the actual outcome.

### System Interrelations — Developed (proposed)

**Problem and approach.** Combat, progression, equipment and save state are interdependent. A checkpoint records the beginning of a wave, including the map seed, loadout, hull, enemy positions, counters, RNG and transient movement/cooldown state. Validation occurs before changing the running game; the next wave can continue without restoring in-flight projectiles. Tutorial state remains separate from the mission. This is a deliberate wave-boundary design, not arbitrary-frame saving.

**Evidence.** [Arena checkpoint and reward logic](godot/scripts/arena.gd), [mission and FileAccess integration](godot/scripts/main.gd), [checkpoint regressions](godot/tests/smoke.gd). The tests exercise restoration, rejection of malformed state and isolation of training. The expanded candidate additionally checks invalid enemy positions and velocity/cooldown restoration.

**Contribution and assistance.** I requested complete supporting systems and feature freeze. ChatGPT selected and implemented the persistence mechanism and validation tests. I have not yet personally reproduced a restore or changed the implementation; the individual adaptation and resulting evidence are still required.

### Interaction Loops — Developed (proposed)

**Problem and approach.** A player must understand the controls before facing full combat. The tutorial links instruction, attempted action, simulated outcome and progression. Movement must reach the beacon, projectiles must hit, and a dash must actually move the player. Retry recreates the exercise; skip and completion launch a fresh mission. This instructional loop leads to the campaign's repeated movement, attack, feedback, upgrade and next-wave cycle.

**Evidence.** [Tutorial and progression logic](godot/scripts/arena.gd), [native UI and input flow](godot/scripts/main.gd), [tutorial runtime checks](godot/tests/smoke.gd). The prior Godot CI executed the seven lessons through the actual simulation, including live combat and an upgrade, and verified training isolation. Human comprehension and usability have not been measured.

**Contribution and assistance.** I explicitly requested practical beginner instruction, preservation of existing features and refinement rather than expansion. ChatGPT implemented the native tutorial and automated verification. I still need to personally play the tutorial, identify a concrete issue or adaptation, and document what I changed and verified.

**Submission:** [New Competency Claim form](https://forms.gle/kNXhtijZwd2YC8CT9). No form has been submitted. These are proposed claims rather than verified grades; the instructor must approve the self-directed scope and assess the student's actual evidence.
