# V2 technical evaluation

## Game Systems
V1's enemies use only periodic attacks. V2 introduces a focus resource, Overdrive, repairs, energy drain and a boss phase threshold. Focus is earned from strikes or successful blocking, encouraging different behavior from repeatedly selecting the largest attack. Difficulty scales enemy damage and changes initial resources. The deterministic route search finds victory at all three levels; this demonstrates reachability, not optimal human balance. The same route wins Training with 22 hull and Standard with 8; Expert requires a different route in the search results and finishes with 2 hull.

## System Interrelations
The turn uses a snapshot of the announced enemy intent. A player's hit that crosses the Titan's half-health threshold therefore changes the next turn rather than retroactively changing the advertised attack. Lethal damage ends the encounter before enemy repair or retaliation. Focus and upgrades persist between waves; shield and disruption expire at the end of a turn. Invalid actions leave state unchanged. The tests exercise each boundary and 120 seeded simulated runs.

## Design Patterns
Action objects dispatch behavior through a common transaction path; enemy strategies choose intent; subscribers receive isolated snapshots. V1's mutable turn handler could have been retained with a separate UI prediction function, but separate implementations risk divergence. V2 instead calls the same pure resolver for preview and commit. The cost is a small state-copy allocation per prediction; the benefit is identical rule ordering and easily testable behavior. Automated tests verify that predictions do not mutate state and agree with committed outcomes for all action choices along three winning routes. No independent latency benchmarking was performed.

## Interaction Loops
V2 adds a forecast between enemy intent and action commitment, a persistent focus meter, and outcome telemetry. The browser acceptance script exercises the forecast, complete win, loss, difficulty switch, input and mobile width. These checks are automated, not human playtesting. To evaluate usability independently, compare sessions with and without forecasts; record mistaken choices, time per turn and player feedback. A possible drawback is that exact forecasts reduce uncertainty and may make combat feel less challenging.

## Limits
No human playtest, mobile hardware test, accessibility audit, deployment, or instructor grading has been completed. The code is an AI-assisted prototype; the student's own design decisions and evaluation must be documented separately.
