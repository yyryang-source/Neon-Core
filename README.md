# Neon Core — Tactical Survival V9.0

An offline, browser-based tactical combat prototype for ECS 179. Survive three, five, seven or endless enemy waves by managing hull, energy and focus. Each enemy announces its next move; select an action, inspect its forecast, and choose a persistent upgrade after each victory. No external assets or runtime dependencies.

## V9 — Flight Deck release candidate

[Open Arena](arena.html) or download the standalone [arena-play.html](arena-play.html). The original tactical modes remain available from [index.html](index.html).

- Three weapons (Rail cannon, Repeater, Siege cannon), three hull types (Standard, Recon, Aegis), and weapon/armor rarity upgrades through Epic. Gear changes projectile behavior, movement or damage mitigation. The training mission always uses standard gear.
- **Continue checkpoint** restores the most recently checkpointed wave start: seed, position, hull, equipment, enemies, counters and RNG. A checkpoint is written when launching and after each upgrade. **Save & return** leaves that checkpoint intact; abandoning or reaching a terminal result clears it. It does not save mid-wave progress. Browser storage must be available.
- Coarse-pointer devices expose dual touch pads and dash/EMP buttons. Standard gamepad mapping: sticks move/aim, RT/X fire, A/LB dash, B/RB EMP, Start pause. D-pad up/down and A navigate/activate menu buttons; settings selectors still use native browser controls.
- Original synthesized ambient soundtrack (opt-in), improved procedural arena and ship rendering, and local victory/kill records. No external asset or audio dependencies.
- [Release evaluation](docs/v9-release-evaluation.md), [unit log](docs/v9-test-results.txt), [browser log](docs/v9-browser-results.txt), [release tests](tests/release.test.js), [browser checks](tests/release_browser_check.py).

Run `node --test tests/*.test.js`, `python scripts/build-standalone.py --check`, and the browser checks in `tests/*browser_check.py`. Regenerate the standalone file with `python scripts/build-standalone.py` after changing its sources.

## Flight Deck (V8)

The real-time Arena now opens on a frozen launch menu with a campaign, four wave drills (waves 2–5), tutorial, controls and settings. Each drill starts with fresh hull and continues through the final boss. Escape pauses, or returns from a submenu; exiting a live mission requires confirmation. Settings (camera, audio, camera shake) use validated local storage when available and respect reduced-motion preferences. Victory and defeat panels report waves cleared, eliminations, time, accuracy, hull and seed. Restart uses the selected mission and seed. At the V8 release these were not yet implemented; V9 adds them.

Evidence: [menu state and preference model](src/arena-menu.js), [Arena interface](src/arena-ui.js), [menu tests](tests/menu.test.js), [browser checks](tests/menu_browser_check.py), [evaluation](docs/v8-menu-evaluation.md), [unit results](docs/v8-test-results.txt), [browser results](docs/v8-browser-results.txt).

## Flight Training (V7)

Choose **Start tutorial** on the Arena launch screen, or **Tutorial** in the header at any time. Seven guided exercises teach movement to a visible beacon, projectile hits, dash displacement, EMP, changing camera mode, fighting a moving scout, and choosing an upgrade. Progress advances only after the simulated objective succeeds. Retry step resets the current exercise; Skip tutorial or Start mission creates a fresh mission using the selected seed. Training progress and upgrades never carry into the campaign. V9 also adds touch and standard-gamepad gameplay input.

Evidence: [tutorial controller](src/arena-tutorial.js), [tutorial unit tests](tests/tutorial.test.js), [browser walkthrough](tests/tutorial_browser_check.py), [evaluation](docs/v7-tutorial-evaluation.md), [unit results](docs/v7-test-results.txt), [browser results](docs/v7-browser-results.txt).

## Real-time Arena Ops (V6)

[Open Arena](arena.html) or download [arena-play.html](arena-play.html) for a self-contained desktop browser game. This is a separate real-time mode; the seven tactical modes remain unchanged.

- WASD / arrow keys move; mouse aims; left mouse / F fires; Shift dashes; Space EMP; Esc pauses. Launch from the initial overlay. Choose one persistent upgrade between waves.
- 120 Hz fixed-step simulation, acceleration/deceleration, diagonal normalization, collision sliding, dash immunity, projectile pool and line of sight.
- Four cameras: aim lead, smooth follow, dead zone, overview; dynamic dash zoom, defeat zoom, boundary clamping and optional shake. A minimap shows hostiles and obstacles.
- Seeded layouts and five waves: scouts, hunters, ranged gunners and a two-phase boss with a telegraphed radial attack. Shared obstacle-aware BFS navigation, retreat/strafe, patrol/chase and separation behavior.
- Three upgrade choices, hit particles, damage numbers, optional synthesized audio, pause/resume, restart, and reduced-motion handling. V6 initially supported desktop keyboard and mouse only; see V9 for additional input modes.

Evidence: [engine](src/arena-engine.js), [camera and UI](src/arena-ui.js), [arena unit tests](tests/arena.test.js), [solver](tests/arena_solver.js), [browser checks](tests/arena_browser_check.py), [evaluation](docs/v6-arena-evaluation.md), [test results](docs/v6-test-results.txt), [browser results](docs/v6-browser-results.txt).

## Play (tactical modes)

Open `index.html` in a modern browser, or download the self-contained [play.html](play.html). Keys 1–7 perform actions; 1–3 select upgrades; R restarts. Changing difficulty restarts the mission. In Rogue/Endless, enter a seed or choose New sector for a fresh run. Hover or keyboard-focus an enabled action to see the full forecast; each enabled action also shows its projected hull and energy, including on touch devices. Training, Standard and Expert retain the V2 rules. Adaptive adds an opponent that reacts to repeated actions. The four original modes are deterministic. Strikes and successful blocks build focus; Overdrive consumes three focus for 14 damage. The final boss changes its attack pattern at half health, starting on the following turn.

## What's new in V5 — Rogue Sector

- Seven-wave seeded Rogue Sector and Endless survival, with a boss every seventh wave.
- Two equipment slots (Common, Rare, Epic), three talent tracks with two ranks, and service-station recovery.
- Two seeded inter-sector story events, each with three choices and meaningful consequences.
- Hit particles, floating damage/healing numbers, optional synthesized audio, reduced-motion support.
- Eight local achievements and per-mode records; seed-aware replay format V5, preserving V3/V4 compatibility.
- [V5 evaluation](docs/v5-evaluation.md), [63 unit tests](docs/v5-test-results.txt), [four browser checks](docs/v5-browser-results.txt), [verified routes](docs/v5-routes.jsonl).

## What's new in V4 — Expedition

- Five encounters: Scout Drone, Aegis Warden, Sentinel, Void Reaver, Core Titan. The Warden gains persistent armor and the Reaver jams energy regeneration.
- Choose an Assault, Engineer, or Bulwark module after the first wave. Each unlocks a different active skill (key 7) with a two-action cooldown; later waves offer the original persistent upgrades.
- The original four modes retain their rules and version-3 replay format; Expedition uses version-4 replays.
- [V4 gameplay evaluation](docs/v4-evaluation.md), [46 unit tests](docs/v4-test-results.txt), [browser acceptance](docs/v4-browser-results.txt), and [winning routes](tests/v4.test.js).

## What's new in V3

- Adaptive difficulty: two consecutive identical actions can trigger announced counterfire, resource drain, or repair; the reaction is based only on committed history and resets between waves.
- Versioned JSON replay export/import reconstructs the mission from accepted commands. Invalid or out-of-order commands are rejected without changing the current game.
- Forecast toggle enables a repeatable comparison of information-rich versus intent-only play. Existing forecasts remain enabled by default.
- [V3 technical evaluation](docs/v3-evaluation.md), [33 unit tests](docs/v3-test-results.txt), and [browser acceptance](docs/v3-browser-results.txt).

## What's new in V2

- Focus/Overdrive resource loop, distinct enemy attack, repair and drain intents, and a two-phase final boss.
- Three difficulty settings and run telemetry (waves cleared, damage received, blocked damage and Overdrive usage).
- Shared pure transaction resolver for accurate forecasts and committed turns, preserving announced enemy intent even when the boss crosses its phase threshold mid-turn.
- Keyboard controls, visible focus indicators, touch-visible forecasts, responsive layout and reduced-motion support.

## Evidence map

| Candidate competency | Inspect | Evaluation |
| --- | --- | --- |
| Game Systems | [actions.js](src/actions.js), [game.js](src/game.js) | Focus cap, energy costs, enemy repair/drain, boss phase, difficulty and upgrades. |
| System Interrelations | [game.js](src/game.js), [tests](tests/game.test.js) | Transaction ordering, lethal-hit priority, persistent focus/upgrades, preview/commit consistency, terminal states. |
| Design Patterns | [actions.js](src/actions.js), [game.js](src/game.js), [ui.js](src/ui.js) | Command-like action objects, Strategy policies, Observer notifications and a shared pure resolver. |
| Interaction Loops | [ui.js](src/ui.js), [index.html](index.html), [browser checks](tests/browser_check.py) | Intent → forecast → action → feedback → upgrade → next wave. |

See [technical evaluation](docs/evaluation.md), [claim worksheet](docs/claim-worksheet.md), [unit test results](docs/test-results.txt), [browser results](docs/browser-results.txt), and [winning routes](docs/solver-results.jsonl). V1 test evidence is archived in `docs/baseline/`.

## Verification

- Node.js 18+: `node --test tests/game.test.js tests/v3.test.js tests/v4.test.js tests/v5.test.js`
- Optional route search: `node tests/solver.js` (memory-intensive breadth-first search for the original three modes; Adaptive has two verified routes in `tests/v3.test.js`).
- Optional browser acceptance: `python -m pip install playwright`, `python -m playwright install chromium`, then `python tests/browser_check.py` and `python tests/v3_browser_check.py` and `python tests/v4_browser_check.py` and `python tests/v5_browser_check.py`. Set `CHROMIUM_PATH` to use a system Chromium.

## Authorship

The V1–V5 prototype, documentation and automated tests were developed with ChatGPT assistance. The reported tests were actually executed in the generation environment; they are not evidence of independent student authorship or human playtesting. Review course AI rules, make and evaluate your own changes, and disclose assistance accurately before making any individual claim. No competency grade is guaranteed.

For V6 Arena run `node --test tests/arena.test.js`, `node tests/arena_solver.js`, and `python tests/arena_browser_check.py` with Playwright and Chromium installed. V6 is AI-assisted development, like the previous prototypes; automated results do not establish independent student authorship.

V7 adds guided training with the same AI-assisted development provenance. Verify with `node --test tests/*.test.js` and `python tests/tutorial_browser_check.py`.

V8 continues the AI-assisted prototype; verify with `node --test tests/*.test.js` and `python tests/menu_browser_check.py`. Settings persistence was tested through a controlled storage adapter; real deployed-origin persistence and human usability remain unverified.

V9 continues the AI-assisted prototype. Human usability, physical-controller compatibility, deployed-origin storage and external CI results must be evaluated separately.

## Final acceptance (V9 RC2)

The release is feature-frozen. RC2 fixes narrow-screen overflow reported by GitHub Actions and verifies both standalone builds. See [release gate](docs/final-acceptance.md) for the exact local results, remaining hardware/public-host gates and reproducible manual checks. CI now includes 42 tactical mode/viewport combinations and a real HTTP-origin reload test; the latter must run on CI, not a simulated storage adapter.
