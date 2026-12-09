# Neon Core — Tactical Survival V4.0

An offline, browser-based tactical combat prototype for ECS 179. Survive three or five enemy waves by managing hull, energy and focus. No external assets or runtime dependencies.

## Play

Open [play.html](play.html) in a modern browser (download first if viewing on GitHub), or open index.html with the repository files present. Use keys 1–6 for normal actions, 7 for the installed module, 1–3 for rewards, and R to restart. Hover or focus a legal action for an exact forecast.

Training, Standard and Expert retain the V2 rules. Adaptive telegraphs countermeasures to repeated actions. Expedition adds five waves, two enemy mechanics and three combat modules.

## V4 — Expedition

- Five encounters: Scout Drone, Aegis Warden, Sentinel, Void Reaver, Core Titan. The Warden gains persistent armor and the Reaver jams energy regeneration.
- Choose Assault, Engineer or Bulwark after the first wave. Each unlocks a distinct active skill with a two-action cooldown; later rewards carry between waves.
- Existing four modes retain their rules and version-3 replay format; Expedition uses version-4 replays.
- [V4 gameplay evaluation](docs/v4-evaluation.md), [test summary](docs/v4-test-results.txt), [browser checks](docs/v4-browser-results.txt), and [winning routes](tests/v4.test.js).

## V3 — Adaptive and replay

- Opponents react to two consecutive identical actions; responses are based only on committed history and reset between waves.
- Versioned JSON replay export/import reconstructs the mission from accepted commands, rejecting invalid records atomically.
- Forecast toggle supports comparison of information-rich versus intent-only play.
- [V3 evaluation](docs/v3-evaluation.md), [unit results](docs/v3-test-results.txt), [browser results](docs/v3-browser-results.txt).

## Evidence map

| Candidate competency | Implementation | Evaluation |
| --- | --- | --- |
| Game Systems | [actions](src/actions.js), [game](src/game.js) | Combat modules, armor, jam, focus, upgrades and five-wave campaign. |
| System Interrelations | [game](src/game.js), [V4 tests](tests/v4.test.js) | Cooldown, armor before lethal checks, resource boundaries, replay and persistence. |
| Design Patterns | [actions](src/actions.js), [game](src/game.js), [UI](src/ui.js) | Command-like actions, Strategy policies, Observer notifications, pure transaction resolver. |
| Interaction Loops | [UI](src/ui.js), [index](index.html), [browser checks](tests/v4_browser_check.py) | Intent, forecast, action, feedback and progression; module choice and cooldown. |

Earlier evidence: [V2 evaluation](docs/evaluation.md), [claim worksheet](docs/claim-worksheet.md), [V2 unit results](docs/test-results.txt), [V2 browser results](docs/browser-results.txt), [V2 winning routes](docs/solver-results.jsonl), and [V1 baseline](docs/baseline/).

## Verification

Node.js 18+: `node --test tests/game.test.js tests/v3.test.js tests/v4.test.js`.

Optional browser checks: install Playwright and Chromium, then run `python tests/browser_check.py`, `python tests/v3_browser_check.py`, and `python tests/v4_browser_check.py`. Set CHROMIUM_PATH to use system Chromium. The optional solver is for the original three modes.

## Authorship

The V1–V4 prototype, documentation and automated tests were developed with ChatGPT assistance. Automated verification is not evidence of independent student authorship or human playtesting. Follow course AI rules, make and evaluate your own changes, and disclose assistance accurately when claiming individual competencies.
