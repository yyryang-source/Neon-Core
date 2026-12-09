# Neon Core — Tactical Survival V2.0

An offline, browser-based tactical combat prototype for ECS 179. Survive three enemy waves by managing hull, energy and focus. Each enemy announces its next move; select an action, inspect its forecast, and choose a persistent upgrade after each victory. No external assets or runtime dependencies.

## Play

Open `index.html` in a modern browser. Keys 1–6 perform actions; 1–3 select upgrades; R restarts. Changing difficulty restarts the mission. Hover or keyboard-focus an enabled action to see the full forecast; each enabled action also shows its projected hull and energy, including on touch devices. Training, Standard and Expert are deterministic difficulty modes. Strikes and successful blocks build focus; Overdrive consumes three focus for 14 damage. The final boss changes its attack pattern at half health, starting on the following turn.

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

- Node.js 18+: `node --test tests/game.test.js`
- Optional route search: `node tests/solver.js` (memory-intensive breadth-first search).
- Optional browser acceptance: `python -m pip install playwright`, `python -m playwright install chromium`, then `python tests/browser_check.py`. Set `CHROMIUM_PATH` to use a system Chromium.

## Authorship

V1 and V2 source, documentation and automated tests were generated with ChatGPT assistance. The reported tests were actually executed in the generation environment; they are not evidence of independent student authorship or human playtesting. Review course AI rules, make and evaluate your own changes, and disclose assistance accurately before making any individual claim. No competency grade is guaranteed.
