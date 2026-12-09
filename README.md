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

## Additional technical documentation (not formal claims)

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

The release is feature-frozen. RC2 fixes narrow-screen overflow reported by GitHub Actions and verifies both standalone builds. See [release gate](docs/final-acceptance.md) for the exact local results, remaining hardware/public-host gates and reproducible manual checks. The [RC2 GitHub Actions run](https://github.com/yyryang-source/Neon-Core/actions/runs/48252626810) completed successfully: 115 unit tests, 10 browser suites, 42 responsive combinations, both standalone builds, and the actual HTTP-origin reload test passed. Public deployment and human/hardware acceptance remain separate.

## Competency Claims

### Yourui Yang (yyryang-source)

**Project:** Neon Core — self-directed gameplay programming project.

**Submission type:** [New Competency Claim](https://forms.gle/kNXhtijZwd2YC8CT9).

This portfolio contains three proposed claims, within the 1–3 claim limit for self-directed work in the [ECS 179 syllabus](https://github.com/dr-jam/GameplayProgramming#competency-claims). Instructional-team approval of project scope has not been documented. The proposed levels below are Developed, subject to my personal demonstration of the cited work and instructor assessment; they are not awarded levels or a representation that the software tests alone establish individual competency. The evidence is pinned to the verified RC2 revision.

---

#### Game Systems — Developed (proposed)

**Where can we examine your work?**

- [Arena movement, obstacle collision and navigation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L6-L14)
- [Real-time combat, equipment and wave progression](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L18-L41)
- [Movement, physics and complete campaign tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/arena.test.js#L4-L23)
- [Weapon and armor behavior tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/release.test.js#L6-L9)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

I identified that the initial turn-based game lacked direct player movement and camera control, and requested an independent real-time Arena while preserving the tactical modes. This presents a distinct gameplay programming problem: movement, positioning, collision, aiming, enemy behavior, combat and progression must operate continuously instead of resolving discrete turns.

The Arena implementation normalizes directional input, uses acceleration and deceleration, and updates gameplay at a fixed 120 Hz simulation step. Collision movement is subdivided and resolved by axis to allow sliding along obstacles without crossing walls during a dash. Shooting, dash immunity, EMP and enemy navigation use the same simulation state. Weapon profiles change actual projectile behavior and firing cadence, while armor changes hull, mobility and damage mitigation. Upgrade choices persist across waves.

The fixed-step approach makes movement more reproducible across rendering rates than a direct variable-frame-time implementation. The obstacle-aware navigation field allows enemies to approach the player around walls rather than relying exclusively on straight-line pursuit.

**How was the work evaluated?**

The automated tests compare movement at 30, 60 and 120 FPS, check diagonal normalization, wall collision, dash cooldown and immunity, projectile impacts, enemy navigation and weapon/armor behavior. Automated play completed the five-wave campaign at seeds 179, 42 and 123, with 23 enemies eliminated in each run. The evidence verifies the adapted gameplay system, but does not establish that every equipment combination is equally balanced.

**What was your individual contribution?**

I specified the change from a purely tactical prototype to a game with direct movement and camera control, required existing gameplay to remain available, and later directed the project to stop expanding features and concentrate on refinement.

**What assistance did you receive, and what did you personally verify or change?**

ChatGPT designed and implemented the simulation, mechanics and tests and executed the automated checks. My recorded contribution is the gameplay direction and scope decisions above. A separate personally executed test, code modification and technical explanation have not yet been documented. Before submitting this proposed Developed claim, I need to demonstrate a specific adaptation myself (for example, adjust an existing weapon or movement parameter, predict its effect, run a focused test and record the actual result and commit).

---

#### System Interrelations — Developed (proposed)

**Where can we examine your work?**

- [Checkpoint capture, validation and restoration](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-persistence.js#L5-L18)
- [Checkpoint round-trip, malformed data and exclusion tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/release.test.js#L10-L15)
- [Actual HTTP-origin storage reload test](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/hosted_browser_check.py)
- [Release evaluation and checkpoint tradeoffs](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v9-release-evaluation.md)
- [Successful RC2 GitHub Actions run](https://github.com/yyryang-source/Neon-Core/actions/runs/48252626810)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The real-time game introduces dependencies between wave progression, equipment, player health, enemy placement, random-number state and persistence. A checkpoint must restore these related values consistently instead of simply saving a wave number.

The implementation saves at stable wave boundaries, records the mission, seed, player, loadout, enemies, counters and RNG state, validates the data, then reconstructs the simulation and its navigation field. It rejects invalid states rather than partially applying them. Training sessions and completed or abandoned missions are handled separately from active campaign saves.

An arbitrary-frame save would need to capture transient projectiles, input events and additional time-dependent simulation state. A wave-boundary checkpoint avoids those dependencies and provides a reproducible recovery point, at the cost of losing progress within the current wave. The game communicates that limitation.

**How was the work evaluated?**

Regression tests check checkpoint round trips, the deterministic next simulation step, gear and seed restoration, invalid versions and values, unavailable storage, and exclusion of tutorial and terminal states. The final CI additionally navigated the actual modular game pages over HTTP, reloaded the browser with native localStorage and confirmed that the correct seed and loadout were restored. This is direct evidence of persistence interacting with mission state rather than just testing isolated serialization functions.

**What was your individual contribution?**

I requested completion of the existing gameplay and its supporting systems and set the final feature-freeze requirement. The checkpoint boundary and validation details were proposed and implemented with assistance, not independently selected or implemented by me.

**What assistance did you receive, and what did you personally verify or change?**

ChatGPT implemented checkpoint persistence, validation, restoration and automated tests, and checked CI. I have not yet documented a personally reproduced checkpoint test or an independently authored change to the system. Before submitting this proposed Developed claim, I need to reproduce a save/reload scenario, explain which state must persist and why, and record a specific verified adaptation or diagnosis of an existing boundary condition.

---

#### Interaction Loops — Developed (proposed)

**Where can we examine your work?**

- [Practical tutorial objectives and completion conditions](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-tutorial.js#L15-L40)
- [Arena HUD, reward and feedback flow](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-ui.js#L8-L24)
- [Tutorial negative cases and complete progression test](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/tutorial.test.js#L7-L15)
- [Seven-lesson browser walkthrough](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/tutorial_browser_check.py)
- [Tutorial evaluation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v7-tutorial-evaluation.md)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

I explicitly requested new-player teaching so the game would introduce its existing mechanics rather than leave players to discover every control without assistance. The seven-step tutorial creates repeated cycles of instruction, player action, simulation response and progression. It teaches movement to a beacon, projectile contact, dash displacement, EMP, camera selection, live combat and upgrade selection.

The tutorial uses actual gameplay outcomes as completion conditions. A shot must hit the target, walking alone cannot complete the dash exercise, and the player must make an upgrade choice before finishing. Retry rebuilds the current exercise, while skipping or finishing training starts a fresh campaign. This connects the learning loop to the main Arena loop of action, enemy response, feedback, reward and subsequent combat.

A static control list is useful for reference, but it cannot establish whether a player has successfully performed a mechanic. The practical tutorial gives feedback immediately after an attempted action. Retry and skip provide control over the pacing of that feedback loop.

**How was the work evaluated?**

Unit tests exercise incorrect actions, wrong-direction firing, dash displacement, EMP, camera gating, failure recovery and upgrade selection. A complete browser walkthrough verifies all seven lessons, retry, skip and transition to a fresh mission. These results establish that the instructional loop functions. They do not establish human comprehension, enjoyment or a measured usability improvement.

**What was your individual contribution?**

I identified the need for direct player controls and explicitly requested a practical beginner tutorial. I directed the project to complete its existing gameplay flow and subsequently freeze new features.

**What assistance did you receive, and what did you personally verify or change?**

ChatGPT designed and implemented the tutorial controller, feedback interface and automated walkthrough. I have not yet documented a personal tutorial playthrough or an independently implemented change based on observed feedback. Before submitting this proposed Developed claim, I need to complete the exercises myself, identify a concrete feedback or progression issue, revise the existing behavior or explain a specific adaptation, and record the verification result.

---

### Submission and verification status

The [verified RC2 workflow](https://github.com/yyryang-source/Neon-Core/actions/runs/48252626810) passed 115 unit tests, ten browser checks, both standalone build checks and 42 responsive mode/viewport combinations, including an actual HTTP-origin storage test. These results establish software behavior, not independent student mastery. The three proposed claims require personal evidence and confirmation of self-directed project scope before formal submission. No group-project claim is included here. No grading form has been submitted.
