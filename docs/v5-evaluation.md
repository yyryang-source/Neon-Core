# V5 — Rogue Sector and Endless

## Design decisions

Seven-wave Rogue Sector and unbounded Endless use a stateless seed/wave/salt hash to generate enemy types, equipment slot and rarity, talent offers and inter-sector events. Every seventh encounter is a boss. Difficulty grows with wave count, then caps to avoid unbounded damage and hull values. The first clear installs a module; subsequent rewards alternate between equipment/talent/service and one of two seeded narrative events. Equipment cannot downgrade; talents are limited to two ranks on each of three tracks. Event branches last one encounter, with explicit risk and recovery options.

The original five modes retain their exact rules and replay formats. V5 records the seed and accepted commands instead of arbitrary state. A deterministic resolver applies weapon damage before enemy armor, defense before shield, and utility regeneration only on surviving, non-jammed turns. Forecasts use the same resolver without changing state. Local records are per-mode best wave counts, then fewer actions and more remaining hull. Achievements are derived from run state and merged without duplicates. Animation and synthesized sound do not change combat state; sound is opt-in and motion is reduced when requested.

## Verification

- 63 Node tests passed: 46 legacy checks and 17 new checks (see v5-test-results.txt).
- Bounded beam search (`node tests/v5_solver.js`) produced the routes in v5-routes.jsonl. Independent replay tests re-execute those accepted commands and check the resulting state.

| Mode | Seed | Waves cleared | Actions | Remaining hull |
| --- | ---: | ---: | ---: | ---: |
| Rogue | 42 | 7 | 23 | 26 |
| Rogue | 12345 | 7 | 24 | 26 |
| Endless | 42 | 10 | 31 | 56 |

Endless then accepts a reward and enters wave 11. These are example search routes, not optimal routes, win rates, or human balance evidence. All four browser scripts passed. Local navigation is blocked in the generation environment, so the browser tests inline source and the V5 profile check uses a storage shim. Actual hosted/local-file persistence, audio perception and manual playtesting remain unverified. Replays accept up to 10,000 commands and imports up to 1 MB; Endless itself has no fixed final wave, but exceptionally long runs may exceed replay limits. The game is single-player with local-only records; no server leaderboard or anti-cheat is claimed.

## Competency evidence candidates

Game Systems: `src/campaign.js` (equipment, progression and story decisions); System Interrelations: `src/game.js` (modifier/armor/shield order and replay); Design Patterns: separate campaign and profile modules, pure resolver and observer; Interaction Loops: `src/ui.js` (combat feedback, seed selection, upgrade/event decisions and local records). `tests/v5.test.js` and `tests/v5_browser_check.py` provide reproducible checks. AI-assisted prototype evidence is not a substitute for a student's own implementation, independent decisions or evaluation. Document personal modifications and disclose assistance accurately.
