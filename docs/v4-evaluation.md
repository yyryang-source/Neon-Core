# Expedition gameplay evaluation

Expedition adds five distinct encounters and an irreversible module choice after the first fight. Assault specializes in burst damage, Engineer in recovery and energy economy, and Bulwark in mitigation with counterattack. Each skill costs two energy and has a two-action cooldown. Warden armor is applied before lethal-hit checks; the Reaver's announced jamming suppresses regeneration. Adaptive intent reacts to committed repeated actions, never the current preview. Old modes are not rebalanced.

| Module | Final hull | Actions |
| --- | ---: | ---: |
| Assault | 19 | 15 |
| Engineer | 20 | 18 |
| Bulwark | 29 | 19 |

A bounded beam search found these routes; unit tests replayed each to victory. These are examples, not optimal routes or human win rates.

The 13 added checks cover mode isolation, reward gating, cooldown, armor absorption and caps, lethal ordering, jam, module effects, pure forecasts, replay compatibility, and all three victories. Existing 33 tests pass unchanged. Browser checks exercise five-wave play, module selection, enemy intent, cooldown, complete Bulwark victory, restart and mobile width. Both prior browser suites passed.

A separate mode preserves existing replay records and balance assumptions. The early module choice encourages replay, but there is no evidence yet that the three modules are equally balanced or enjoyable for human players. Compare blind playthroughs and actual feedback before claiming mastery. The AI-assisted implementation is a prototype; distinguish personal changes and evaluation from generated work.
