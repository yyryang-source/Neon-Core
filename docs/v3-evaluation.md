# V3 evaluation — adaptive tactics and reproducible missions

## Game Systems
Adaptive difficulty begins with 42 hull and 8 energy. The other modes retain their V2 settings. After two identical committed strikes or pulses, the next base attack adds two damage. Repeated charge or repair adds one energy drain; repeated guarding may trigger a three-hull enemy repair if the enemy is damaged. A scheduled enemy repair remains unchanged. The rule is deliberately deterministic, local, and telegraphed rather than an opaque predictive model. Switching actions clears the streak; switching waves resets it. The player can therefore adapt instead of being punished by hidden random choices.

Two verified routes win Adaptive: the V2 Standard route with 14/42 hull and the more varied Expert route with 22/42 hull. The routes differ in several actions, so these numbers illustrate viable choices, not a controlled causal comparison or human win rate. The unit tests isolate the counterfire, drain and rebuild rules directly. No exhaustive Adaptive solver run was performed.

## System Interrelations
The intent resolver reads the prior committed action streak before executing the current action. The same transaction calculates preview and real effects, so switching actions cannot retroactively cancel an announced counter. Accepted commands append to history exactly once; a reward records its command and clears the enemy-specific streak. A replay stores the mode and commands, not editable hull values. Reconstructing from the initial state preserves progression, metrics and the log; malformed commands are rejected before replacing the live state.

## Design Patterns
Enemy policy is separated from UI presentation; the adaptive rule decorates the existing strategy output. Replay is a command log, not full state persistence or a general undo mechanism. Reconstructing commands validates state transitions and is more portable than trusting serialized internal state, at the cost of replay time proportional to the command history and repeated snapshot copies. The version and 10,000-command validation limit bound the accepted format; the browser also rejects files over 1 MB. V2 replay files are not supported (V2 did not expose replay export). Unit tests check round-trip equality, terminal transitions, invalid commands and observer notifications.

## Interaction Loops
Adaptive mode adds a visible explanation of the enemy's counter and rewards varying tactics. A forecast checkbox hides both the detailed forecast and the mini-predictions without changing combat rules. The replay can reproduce an exact mission after reset for comparisons. Browser checks exercise a full Adaptive victory, real file download/import, invalid replay rejection, viewport width and console errors. Human usability observations remain to be collected; compare paired sessions and record turn time, errors and player feedback before claiming an evaluated usability improvement.

## Verification and limits
- 33 automated Node tests passed: 21 V2 regression tests and 12 new tests, including 120 seeded Adaptive runs and replay equivalence.
- Both V2 and V3 automated browser acceptance suites passed in Chromium.
- No human playtest, accessibility audit or GitHub Pages deployment verification was performed.
