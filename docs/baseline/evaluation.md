# Technical evaluation — prototype baseline

## Game Systems

The combat model uses a single action per turn, a cost paid before execution, one energy regenerated after survival, and temporary mitigation. Energy and hull are bounded. The attack cycle increases in intensity across waves. Persistent upgrades trade immediate healing against future capacity. This is a deterministic design: easy to inspect and test, but predictable and potentially solvable by memorization. A randomized alternative would offer variety but make balancing and reproducible testing harder.

## System Interrelations

The simulation owns phase and resources; UI observes snapshots. A lethal attack transitions directly to reward or victory, so a destroyed opponent never retaliates. Reward selection is valid only in the reward phase and switches to the next opponent with a fresh turn index. Invalid or unaffordable actions do not mutate state. A decentralized callback alternative would be more flexible but could create order-of-execution bugs.

## Design Patterns

Action objects hold cost and behavior (command-like dispatch); attack patterns are selected by enemy kind (strategy); listeners subscribe to state changes (observer). Compared with one large conditional in the DOM event handler, this allows tests without a browser and isolates presentation. Tradeoff: the simulation is intentionally centralized and the action objects still mutate shared combat state; this is not a general-purpose event bus or full undoable Command implementation.

## Interaction Loops

The interface exposes incoming damage, energy, costs, and feedback. Each action changes the next decision; upgrades are an inter-wave loop. A search found a successful route with 3 hull and 12 actions, while an always-charge policy was defeated. The browser acceptance check exercised the successful route and the losing path using actual UI controls. These are automated checks, not evidence of human enjoyment or difficulty balance.

## Independently perform and record before claiming

1. Play without the route, log at least two attempts and describe when the intent display influenced your choice.
2. Independently change an enemy strategy or reward rule to solve a problem you identify. Save the before/after numbers, explain the tradeoff, and add a regression test.
3. Independently implement an additional action or alternative strategy using the existing architecture; demonstrate integration and explain why the pattern fits.
4. Run both test suites again and record the actual results. Commit your changes separately so the assessor can see exactly what you contributed.
