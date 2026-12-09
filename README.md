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

The release is feature-frozen. RC2 fixes narrow-screen overflow reported by GitHub Actions and verifies both standalone builds. See [release gate](docs/final-acceptance.md) for the exact local results, remaining hardware/public-host gates and reproducible manual checks. The [RC2 GitHub Actions run](https://github.com/yyryang-source/Neon-Core/actions/runs/48252626810) completed successfully: 115 unit tests, 10 browser suites, 42 responsive combinations, both standalone builds, and the actual HTTP-origin reload test passed. Public deployment and human/hardware acceptance remain separate.

## Competency Claims

### Yourui Yang (yyryang-source)

**What project or work is this claim based on?**

These claims are based on Neon Core, my separate ECS 179 game project, not Recall or Fall. The project includes seven tactical survival modes and a five-wave real-time Arena campaign. I directed the project toward real-time player movement, camera control, practical beginner training, a complete gameplay flow, and a feature freeze focused on refining existing mechanics.

The four detailed core sections below are proposed Mastered assessment targets; the complete twelve-competency portfolio follows the course rubric. The implementation and automated evaluation provide technical evidence for review; they do not establish that I independently authored the systems or have already achieved the requested levels. My own decisions and the assistance received are distinguished below.

The evidence is pinned to the verified RC2 code revision `38ae7ce95841cd112e6239658f1d75a1acf42468`. [Final GitHub Actions results](https://github.com/yyryang-source/Neon-Core/actions/runs/48252626810): 115/115 unit tests, 10/10 browser checks, 42 responsive mode/viewport combinations, both standalone build checks, and actual HTTP-origin checkpoint restoration passed.


### Complete competency profile — all twelve assessed competencies

This is the complete evidence portfolio for Neon Core as a standalone project. The [ECS 179 official competency rubric](https://github.com/dr-jam/GameplayProgramming#assessed-competencies) defines twelve assessed competencies in three domains. Its self-directed-work allowance is one to three claims, subject to instructional-team approval. The twelve entries below document the entire competency profile; they are not twelve simultaneous formal submissions. Suggested formal submission candidates, once personal evidence is established and the instructor approves the project, are Game Systems, System Interrelations, and Interaction Loops. Other entries are available as supporting documentation or alternatives.

| Domain | Competency | Evidence / assessment target |
| --- | --- | --- |
| Software Engineering | Engine Usage | Browser-engine experience only; Godot criterion not established |
| Software Engineering | Design Patterns | Mastered target; personal application still to demonstrate |
| Software Engineering | Debugging and Testing | Developed target; personal diagnosis still to demonstrate |
| Software Engineering | Code Standards and Review | Developed target; independent review still to demonstrate |
| Software Engineering | Versioning and Team Development | Individual Git evidence; team coordination not established |
| Design | Game Systems | Mastered target; personal application still to demonstrate |
| Design | System Interrelations | Mastered target; personal application still to demonstrate |
| Design | Game Design Reasoning | Developed target; personal design analysis still to demonstrate |
| Design | Design Context | Developed target; personal contextual evaluation still to demonstrate |
| User Experience | Interaction Design | Mastered target; personal design evaluation still to demonstrate |
| User Experience | Interaction Loops | Mastered target; personal application still to demonstrate |
| User Experience | Evaluation and Iteration | Technical iteration evidence; human play evaluation still to demonstrate |

The assessment targets are proposed levels, not verified grades. All entries use the actual RC2 implementation and distinguish my recorded project-direction decisions from AI-assisted technical implementation and testing.

---

#### Game Systems — Mastered (assessment target)

**Where can we examine your work?**

- [Arena movement, collision and navigation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L6-L14)
- [Real-time combat, equipment, enemies and progression](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L18-L41)
- [Tactical action, enemy and module definitions](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/actions.js#L3-L30)
- [Movement, physics, enemy behavior and complete campaign tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/arena.test.js#L4-L23)
- [Weapon, armor and rarity regression tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/release.test.js#L6-L9)
- [Arena technical evaluation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v6-arena-evaluation.md) and [Release evaluation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v9-release-evaluation.md)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The original tactical game had resource management, enemy intentions, upgrades and turn-based attacks, but lacked spatial combat and direct movement. I identified this gap and requested a real-time Arena with free movement and camera controls while retaining the existing tactical modes. The Arena provides a distinct gameplay system where movement, positioning, combat, enemy AI and progression interact continuously.

Movement uses acceleration, deceleration and normalized directional input. The simulation advances at a fixed 120 Hz step, making its behavior independent of ordinary rendering-rate changes. Collision movement is subdivided and resolved along separate axes, allowing sliding along obstacles and preventing dash-speed wall crossing. The combat system integrates projectile damage, dash immunity, EMP, cooldowns and weapon-dependent firing behavior. A shared breadth-first navigation field supports enemies moving around obstacles, while scouts, hunters, gunners and the Titan have different combat behaviors. The final Boss telegraphs attacks and increases its barrage in the second phase.

The three weapons and three hull types create different tradeoffs between damage, firing cadence, speed and survivability. Persistent upgrades give players choices between immediate combat performance and later progression. The tactical modes offer another set of resource, enemy behavior, equipment and reward systems, including seeded encounters and branching events.

The technical design favors a fixed-step simulation over directly applying variable frame times. The former simplifies reproducible movement and collision verification at the expense of managing an accumulator. Obstacle-aware navigation is more involved than direct pursuit, but supports a spatial combat system in which walls have meaningful gameplay consequences.

**How was the work evaluated?**

Automated tests compare movement at 30, 60 and 120 FPS, verify diagonal normalization, dash immunity, collision sliding, projectile impacts, enemy navigation, Boss telegraphing and terminal states. The automated campaign solver completed five waves and eliminated 23 enemies at each of three seeds (179, 42 and 123). Equipment tests verify actual damage, projectile velocity, firing cooldown and armor mitigation instead of merely checking displayed labels. These results establish functional mechanics and reachable campaign victories. They do not establish equal balance across all nine loadouts; comparative human playtesting remains necessary.

**What was your individual contribution?**

I requested the independent game, identified the missing player movement and camera systems, and directed the development toward a playable real-time mode alongside the original game. I also set the final scope restriction: improve existing functionality rather than add new modes. The algorithms, implementation details and automated experiments were assisted work; I have not yet documented a separately authored combat modification or personal balance experiment.

**What assistance did you receive?**

ChatGPT assisted with the design and implementation of the mechanics, navigation, loadouts, solver, regression tests and documentation. My understanding, independent modifications and personal evaluation must be assessed separately from generated implementation evidence.

---

#### System Interrelations — Mastered (assessment target)

**Where can we examine your work?**

- [Shared transaction resolver and combat ordering](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/game.js#L23-L42)
- [Preview, committed actions, progression and replay](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/game.js#L43-L65)
- [Checkpoint capture, validation, restoration and storage](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-persistence.js#L5-L18)
- [Training state isolation and progression](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-tutorial.js#L15-L40)
- [Checkpoint round-trip, invalid data and storage failure tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/release.test.js#L10-L15)
- [Actual HTTP browser persistence test](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/hosted_browser_check.py)
- [Tactical state regression tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/game.test.js)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The game must coordinate player input, resource costs, enemy intentions, damage, progression, UI feedback and persistence without producing contradictory state. The tactical mode solves this by using a shared pure resolver for both action forecasts and committed actions. The resolver checks legality, applies costs and effects, accounts for armor, handles lethal damage, and resolves the previously announced enemy response when appropriate. The preview does not mutate the live game, and a destroyed enemy cannot retaliate. Reward selection and replay also respect valid state transitions.

Arena has a related challenge: restoring a mission while preserving the relationships between its map seed, equipment, hull, enemies, wave progression and random-number state. The checkpoint records these values at the beginning of a wave and validates them before reconstructing the simulation. Navigation is recomputed during restoration. Practice and terminal states are excluded from campaign checkpoints. Finishing or abandoning the mission clears the checkpoint.

An arbitrary-frame save would need to preserve transient projectiles, input events, visual effects and more time-dependent state. The wave-boundary approach instead chooses a stable transition between progression and combat. This reduces the complexity of restoring consistent gameplay, but the player loses progress within the current wave when returning to the saved checkpoint. That limitation is explicitly documented.

The tutorial is also isolated from the campaign. A training upgrade or retry cannot change the formal mission loadout. Menu and pause states freeze the simulation while the interface owns interaction. These boundaries prevent unrelated subsystems from accidentally changing campaign progress.

**How was the work evaluated?**

Tactical tests verify forecast/commit equivalence, illegal-action rejection, lethal-hit ordering and persistent upgrades. Checkpoint tests verify exact round trips, deterministic subsequent simulation, invalid version and value rejection, storage failures, and training/terminal exclusion. The final GitHub CI additionally loaded the actual modular pages over HTTP and verified native localStorage across a reload, including the restored seed and loadout. This is stronger than simulated storage alone, although the public hosting environment and physical devices remain separate acceptance gates.

**What was your individual contribution?**

I requested that the standalone game have an appropriate tutorial, complete gameplay flow and final regression-focused refinement. My scope decisions required existing gameplay to be preserved while these systems were integrated. I have not yet recorded an independently implemented state-boundary change or personally reproduced the checkpoint experiment.

**What assistance did you receive?**

ChatGPT implemented the transaction resolver, progression boundaries, checkpoint validation, storage integration and automated tests. It also investigated CI failures and documented the results.

---

#### Design Patterns — Mastered (assessment target)

**Where can we examine your work?**

- [Command-like action objects and Strategy-style enemy policies](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/actions.js#L3-L18)
- [Shared transaction path and legality checks](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/game.js#L23-L42)
- [Observer subscriptions, snapshots and replay](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/game.js#L43-L65)
- [Bounded projectile Object Pool](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L15)
- [Projectile lifecycle and simulation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L28-L41)
- [Camera policies and screen-to-world transformation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L43-L45)
- [Pool reuse regression](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/arena.test.js#L13) and [Camera regression tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/arena.test.js#L21-L22)
- [Observer and resolver tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/game.test.js)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The project uses design patterns to address distinct gameplay programming problems rather than adding abstractions solely for their own sake.

Tactical actions are represented by objects containing their cost, conditions and behavior. This is a command-like dispatch structure, not a full undoable Command implementation. The same transaction path handles actions coming from UI controls, keyboard input, forecast calculations or replay. This avoids duplicating combat rules in event handlers.

Enemy intent is selected through a Strategy-style table. Different enemy behaviors can use different policies while sharing a common interface. The UI displays the resulting intent rather than implementing every enemy's behavior. The Game class also uses Observer-style notifications: subscribers receive isolated snapshots after successful state changes. This reduces the coupling between rendering and the live combat state.

Arena introduces a bounded Object Pool for short-lived projectiles. Objects are reused after expiration or collision instead of continuously extending the projectile collection. The pool rejects a spawn when capacity is exhausted rather than overwriting an active projectile. The tradeoff is a finite capacity; a direct benchmark against an allocation-based approach has not yet established a measured performance improvement.

Camera behavior is encapsulated in a component with smooth follow, aim lead, dead zone and overview policies. The screen-to-world transformation connects aiming to the camera position and zoom. These are selected policies within one component, rather than four separate Strategy classes.

**How was the work evaluated?**

Tactical regression tests verify observer notifications, unsubscribe behavior, isolation of returned snapshots, illegal-action rejection and consistency between forecasts and committed actions. Replay tests exercise accepted commands and malformed records. Arena tests verify projectile pool exhaustion, reuse of an existing object, clearing, camera smoothing, dead zone, lookahead, overview, clamping, zoom and coordinate transformation. This demonstrates functional pattern application and identifies architectural tradeoffs, but an independent extension or comparison remains necessary to support my own Mastered-level judgment.

**What was your individual contribution?**

I required the original gameplay to remain available when the real-time game was added and requested regression-focused refinement after feature completion. The specific patterns and architectural decisions above were implemented with assistance; I have not recorded an independently implemented pattern extension or performance comparison.

**What assistance did you receive?**

ChatGPT proposed and implemented the action dispatch, enemy policies, observer interface, projectile pooling and camera component. It also created and executed the associated regression tests.

---

#### Interaction Loops — Mastered (assessment target)

**Where can we examine your work?**

- [Tactical action forecasts and feedback interface](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/ui.js)
- [Seeded encounters, equipment, talents and branching choices](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/campaign.js#L5-L42)
- [Seven practical tutorial exercises and completion logic](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-tutorial.js#L15-L40)
- [Arena HUD, menu flow and combat feedback](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-ui.js#L8-L24)
- [Tutorial negative cases and full exercise progression](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/tutorial.test.js#L7-L15)
- [Tutorial browser walkthrough](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/tutorial_browser_check.py)
- [Menu, pause and result browser tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/menu_browser_check.py)
- [Tutorial design evaluation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v7-tutorial-evaluation.md) and [Final release acceptance](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/final-acceptance.md)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The tactical mode establishes a repeated decision loop: observe enemy intent, inspect the action forecast, commit a decision, observe its consequences and adapt. Focus gained through strikes or successful blocks enables Overdrive. Adaptive enemies respond to repeated player actions, encouraging variation. Between encounters, rewards, talents, equipment and event decisions create a longer progression loop that changes the player's options in subsequent combat.

The Arena provides a real-time loop based on movement, aiming, reading enemy warnings, firing, dodging, receiving feedback and adjusting position. Health, cooldown indicators, damage numbers, minimap information, audio and combat effects communicate the consequences of player actions. Between waves the player chooses an upgrade that affects the next encounter. Victory and defeat screens summarize the run and offer a direct return to gameplay.

I specifically requested new-player instruction rather than leaving the player to discover every control unaided. The seven-stage Flight Training tutorial teaches movement to a beacon, real projectile contact, actual dash displacement, EMP, camera selection, live combat and an upgrade choice. Progress depends on successful simulated objectives, not only a keypress. Shooting in the wrong direction does not complete the firing lesson, and ordinary walking does not satisfy the dash objective. Retry reconstructs the current exercise, while Skip or completion starts a fresh mission.

A static control list is useful as a reference but cannot confirm that the player successfully performed a mechanic. Practical lessons create a feedback loop before the player faces more demanding combat. The tradeoff is additional onboarding time, which the retry and skip options address. The tactical forecast toggle also allows comparison between explicit outcome information and intent-only decision-making.

**How was the work evaluated?**

The tutorial tests cover wrong-direction firing, attempts to bypass a lesson, dash displacement, EMP requirements, camera gating, retry after defeat and upgrade completion. The complete automated walkthrough advances through all seven exercises using actual simulation. Browser checks cover tutorial completion, retry, skip, menu transitions, pausing, settings, forecasts, rewards and campaign completion. The responsive regression also verifies 42 tactical mode and viewport combinations with no horizontal overflow.

These checks establish that the functional feedback and progression loops work. They do not prove that human beginners understand the tutorial or enjoy the difficulty curve. A personal playthrough and comparison of player misunderstandings, completion times and feedback would provide stronger evidence of independent design judgment.

**What was your individual contribution?**

I identified the need for direct player controls, requested a practical new-player tutorial, and directed the project to finish the existing game flow rather than expand indefinitely. I have not yet recorded a personally conducted usability comparison or independently implemented a change based on human playtest findings.

**What assistance did you receive?**

ChatGPT implemented the guided training, gameplay feedback, menus, visual effects and automated walkthroughs, and prepared their technical evidence.


---

#### Engine Usage — browser-engine evidence (Godot criterion not established)

**Where can we examine your work?**

- [Canvas rendering, resizing and input integration](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-ui.js#L1-L7)
- [Fixed-step simulation and camera](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L32-L45)
- [Main Arena rendering loop](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-ui.js#L20-L24)
- [Standalone HTML generation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/scripts/build-standalone.py#L1-L14)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

Neon Core uses HTML5 Canvas, browser input events, requestAnimationFrame, browser audio, and local storage rather than Godot. The simulation and rendering are separated so gameplay can be tested without the browser. The camera translates screen coordinates to world coordinates, the display adapts to canvas size and device pixel ratio, and the simulation uses a fixed update step instead of making the rules depend directly on rendering cadence. The standalone builder embeds CSS and JavaScript to create offline-playable files.

**How was the work evaluated?**

Arena tests compare fixed-step results at multiple simulated frame rates and verify camera conversion, movement and collision. Browser tests exercise rendering, input and navigation; the build check verifies both standalone pages. These demonstrate practical use of browser gameplay infrastructure. However, the course specifically defines Engine Usage in terms of Godot architecture and services, so this project alone does not establish that competency.

**What was your individual contribution?**

I requested a playable real-time mode, movement and camera behavior. I did not independently implement the browser engine or demonstrate Godot architecture in this project. My separate Godot coursework should be used for a Godot-specific claim.

**What assistance did you receive?**

ChatGPT implemented the browser engine integration and tests.

---

#### Debugging and Testing — Developed (assessment target)

**Where can we examine your work?**

- [Initial failing CI run](https://github.com/yyryang-source/Neon-Core/actions/runs/48251765480)
- [RC2 mobile overflow and build verification fix](https://github.com/yyryang-source/Neon-Core/commit/38ae7ce95841cd112e6239658f1d75a1acf42468)
- [42 responsive regression cases](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/layout_browser_check.py#L6-L31)
- [Real HTTP storage and navigation check](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/hosted_browser_check.py)
- [Final acceptance report](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/final-acceptance.md)
- [Successful RC2 CI run](https://github.com/yyryang-source/Neon-Core/actions/runs/48252626810)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The release workflow exposed a real defect that the earlier local checks had not detected: at a 390-pixel viewport, the tactical document overflowed horizontally on the CI browser. The fix addressed flexible layout sizing and wrapping instead of hiding the failure or deleting the assertion. The new regression exercises every tactical mode at six viewport widths. A second verification issue was that the local environment blocked HTTP navigation; the actual native-storage test was kept as a CI requirement rather than treating a mocked storage adapter as equivalent.

**How was the work evaluated?**

The initial workflow passed the Node tests and then failed at the browser width assertion. RC2 retained the existing browser assertion, added the responsive matrix, checked both standalone builds and ran the native HTTP persistence test. The second CI run passed 115 unit tests and ten browser checks. The before/after CI records are direct evidence of systematic defect reproduction and regression prevention. The automated diagnosis was assisted; a personal reproduction and explanation are necessary to establish my own level.

**What was your individual contribution?**

I directed development to stop adding functionality and focus on improving the existing release. I have not personally documented reproduction, diagnosis or correction of this CI failure.

**What assistance did you receive?**

ChatGPT retrieved the failure logs, diagnosed the layout problem, implemented the fix, extended regression coverage and checked the successful CI run.

---

#### Code Standards and Review — Developed (assessment target)

**Where can we examine your work?**

- [Menu state model and validated preferences](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-menu.js#L2-L20)
- [Input normalization module](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-input.js#L2-L5)
- [Checkpoint validation and storage interface](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-persistence.js#L5-L18)
- [Deterministic standalone builder](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/scripts/build-standalone.py#L1-L14)
- [CI verification configuration](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/.github/workflows/verify.yml)
- [Release regression tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/release.test.js)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The existing design separates simulation, input, menu state, persistence, tutorial and presentation so that responsibilities can be inspected and tested without launching a full game. Explicit legality checks and normalized settings establish predictable interfaces. The standalone builder defines a reproducible source of truth, and CI rejects generated HTML that differs from its source. The final review scope was restricted to an observed defect and verification improvements, preserving existing gameplay rules rather than performing unrelated refactors.

**How was the work evaluated?**

The menu and release suites cover invalid transitions, bad settings, malformed checkpoints and input boundaries. Both generated HTML files match their sources, and the full RC2 CI passes. These checks establish behavioral consistency, not a complete style audit. Several JavaScript modules use dense long lines; no independent peer review, lint baseline or comprehensive readability assessment is documented.

**What was your individual contribution?**

I specified that refinement should preserve existing features and avoid unnecessary expansion. I have not recorded my own line-by-line code review or independently applied a style correction.

**What assistance did you receive?**

ChatGPT organized the modules, implemented validation and build checks, and performed the assisted release review.

---

#### Versioning and Team Development — individual Git evidence (team criterion not established)

**Where can we examine your work?**

- [Neon Core commit history](https://github.com/yyryang-source/Neon-Core/commits/main/)
- [V6 Arena release](https://github.com/yyryang-source/Neon-Core/commit/c581f0ab5755f98107c79c5242fe1970f623c806)
- [V7 Flight Training](https://github.com/yyryang-source/Neon-Core/commit/b7f8d20fa5dc1309495f7fb49632a4c66028236b)
- [V9 release](https://github.com/yyryang-source/Neon-Core/commit/827af777ba2ce171e4c7c643eec1b098c661df16)
- [RC2 defect correction](https://github.com/yyryang-source/Neon-Core/commit/38ae7ce95841cd112e6239658f1d75a1acf42468)
- [Successful RC2 CI run](https://github.com/yyryang-source/Neon-Core/actions/runs/48252626810)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The solo project uses a public Git repository and incremental releases to preserve a traceable development history. Major milestones separate the real-time Arena, training, menu flow, equipment and checkpoint improvements. The final candidate is pinned to a verified code revision, making the evidence reproducible even if README documentation changes later. The first failed CI run is preserved rather than rewritten, and its corrective commit can be compared with the previous release.

**How was the work evaluated?**

The repository history and the two CI runs establish traceable releases and regression-oriented versioning. They do not establish an actual team review, merge negotiation, peer communication or coordinated multi-person development. The course combines Git with explicit team process, so the individual project is supporting evidence only; team-related evidence belongs in the separate group project.

**What was your individual contribution?**

I created the public Neon Core repository and requested iterative development and final feature freeze. GitHub actions and code commits were carried out with assistance. This is a solo project, not a team coordination claim.

**What assistance did you receive?**

ChatGPT performed GitHub commits, version verification, CI configuration and release documentation.

---

#### Game Design Reasoning — Developed (assessment target)

**Where can we examine your work?**

- [Tactical action and enemy behavior rules](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/actions.js#L3-L30)
- [Seeded encounters and reward alternatives](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/campaign.js#L5-L42)
- [Arena loadout and combat rules](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L18-L41)
- [Rogue Sector evaluation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v5-evaluation.md)
- [Loadout and release tradeoffs](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v9-release-evaluation.md)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The two game styles expose different decisions. Tactical combat emphasizes visible enemy intent, resource tradeoffs and action selection; Arena emphasizes timing, position and aiming. A useful design analysis is the Mechanics–Dynamics–Aesthetics relationship: energy costs, cooldowns, armor and upgrade rules are mechanics; resource conservation, dodging and build selection are resulting dynamics; tension, tactical confidence and mastery are intended player experiences rather than measured outcomes. Loadout differences provide tradeoffs instead of a single strictly superior stat profile. Seeded encounters allow repeatable comparison, and story choices influence later encounters rather than acting only as decoration.

**How was the work evaluated?**

Automated route checks show that multiple modes and builds are reachable. Weapon tests show that the declared profiles change actual combat behavior. These are technical observations, not evidence that the intended aesthetics are experienced by players. A personal design critique comparing at least two loadouts or the forecast-on/off experience would be needed to justify revisions using design theory.

**What was your individual contribution?**

I requested improvements to actual gameplay, player controls and onboarding, then chose refinement over indefinite feature expansion. The design analysis above is an assisted explanation of the existing rules, not a documented personal design-theory experiment.

**What assistance did you receive?**

ChatGPT proposed the mechanics, wrote the implementation and evaluation, and produced automated route evidence.

---

#### Design Context — Developed (assessment target)

**Where can we examine your work?**

- [Browser controls, touch support and gamepad mapping](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-ui.js#L3-L7)
- [Analog input and control priority](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-input.js#L2-L5)
- [Mission and camera settings](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-menu.js#L2-L20)
- [Responsive viewport acceptance](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/layout_browser_check.py)
- [Release scope and hardware limitations](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v9-release-evaluation.md)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The project combines turn-based tactical survival with a top-down action-arena format. The former offers deliberative information and discrete commands; the latter requires real-time movement and aiming. The browser platform was chosen for straightforward distribution without external game assets. Keyboard and mouse, touch controls and standard-mapped gamepads provide platform-specific interaction paths. Reduced-motion and audio preferences are relevant to user comfort, while the responsive layout attempts to keep actions accessible at different viewport sizes.

**How was the work evaluated?**

Browser checks establish that the desktop controls, responsive layouts, simulated touch actions and mocked controller mapping work in the tested environment. The 42-case matrix checks seven tactical modes at six viewport widths. Actual phone multi-touch, physical controllers, accessibility feedback and a historical/genre comparison by the student remain unverified. The project does not claim that simulated inputs establish universal platform usability.

**What was your individual contribution?**

I requested a playable independent game, real-time controls and beginner onboarding. I have not recorded an independent platform study, genre comparison or user-context evaluation.

**What assistance did you receive?**

ChatGPT implemented the platform adaptation and tests and prepared this contextual analysis.

---

#### Interaction Design — Mastered (assessment target)

**Where can we examine your work?**

- [Seven practical tutorial objectives](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-tutorial.js#L15-L40)
- [Keyboard, pointer and buffered input](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-ui.js#L3-L7)
- [HUD, menu and visual feedback](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-ui.js#L8-L24)
- [Camera policies](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L43-L45)
- [Tutorial tests](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/tutorial.test.js#L7-L15)
- [Menu browser acceptance](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/menu_browser_check.py)
- [Tutorial evaluation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v7-tutorial-evaluation.md)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The problem is making movement, aiming, dash, EMP and upgrades legible to a new player. The game presents a practical tutorial, visible objective beacons, progress, explicit retry and skip controls, HUD indicators and feedback from actual simulation results. A successful shot must hit a target, and the dash lesson requires displacement rather than a keypress. Four camera policies provide different relationships between the player and the visible environment. Input normalization, cooldown indicators, hit particles and sound communicate action and consequence. The menu freezes combat during settings or pause so the interface does not punish a player for reading instructions.

**How was the work evaluated?**

Unit and browser tests exercise negative tutorial cases, completion, retry, skip, camera switching, pause and real input interactions. They establish responsive functional behavior, not subjective clarity. A human usability comparison and personally chosen interface revision would be needed for an independent Mastered claim.

**What was your individual contribution?**

I explicitly identified the missing movement/camera functionality and requested practical beginner teaching. These are recorded product-direction decisions. I have not yet recorded personal usability observations or independently implemented an interface revision.

**What assistance did you receive?**

ChatGPT designed and implemented the instructional interface, input handling, camera integration, feedback and associated tests.

---

#### Evaluation and Iteration — technical iteration evidence (human evaluation pending)

**Where can we examine your work?**

- [V9 initial CI failure](https://github.com/yyryang-source/Neon-Core/actions/runs/48251765480)
- [RC2 responsive correction](https://github.com/yyryang-source/Neon-Core/commit/38ae7ce95841cd112e6239658f1d75a1acf42468)
- [Layout regression](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/layout_browser_check.py)
- [Tutorial walkthrough](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/tests/tutorial_browser_check.py)
- [Manual acceptance procedures](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/final-acceptance.md)
- [Successful RC2 CI run](https://github.com/yyryang-source/Neon-Core/actions/runs/48252626810)

**What did you do, and why does it demonstrate this competency at the level you're claiming?**

The prototype was expanded through successive versions and then deliberately frozen to refine the existing experience. One measured interaction issue was narrow-screen horizontal overflow. The implementation was revised to let controls and layout elements wrap or shrink, and the original failing viewport check was retained. The revision was evaluated against more screen sizes and modes. A separate technical iteration improved standalone consistency and real-storage verification.

**How was the work evaluated?**

The failed-to-passed CI sequence is documented technical evaluation and iteration. It is not human play observation, which the rubric explicitly requires for this competency. No human participant feedback, recorded tutorial confusion, personal before/after playthrough or measured usability improvement has been documented. The manual checklist defines how to collect that missing evidence: complete tutorial and missions, record obstacles and completion outcomes, revise a specific issue, and compare the same task before and after the change.

**What was your individual contribution?**

I directed the project toward refinement and final acceptance rather than new features. I have not documented a personally observed play problem and independent revision yet; this entry is not a completed formal claim.

**What assistance did you receive?**

ChatGPT performed the automated evaluation, diagnosed and corrected the layout issue, ran regressions and documented the remaining manual checks.

---

### Optional specialization evidence (not additional core competencies)

Technical Art: procedural ship and arena rendering, particles, visual hit feedback and synthesized audio are documented in [Arena rendering](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-ui.js#L20-L24) and [V9 release evaluation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/v9-release-evaluation.md). Procedural Content Generation: deterministic layouts and keyed random encounters are documented in [Arena layout](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/arena-engine.js#L6-L7) and [campaign generation](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/src/campaign.js#L3-L13). These are project evidence for possible specializations, not independently verified student achievements or substitutes for the twelve core competencies.

---

### Verification and assessment limits

The competency sections describe separate technical problems and evidence rather than treating the same completed feature as proof of every competency. The final software CI passed, including real HTTP storage restoration, but public deployment, physical device/controller testing, human gameplay balance and independent student evaluation remain separate requirements. These are assessment targets, not awarded grades. See the [final acceptance checklist](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/final-acceptance.md) and [claim preparation worksheet](https://github.com/yyryang-source/Neon-Core/blob/38ae7ce95841cd112e6239658f1d75a1acf42468/docs/claim-worksheet.md) for the remaining personal evaluation tasks.

