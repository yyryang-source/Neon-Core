# V9 RC2 — final acceptance gate

## Scope

Feature freeze: no gameplay balancing or new mechanics. The GitHub Actions run 48251765480 on commit 26fb3b2 passed the Node suite and original build check, then failed in `tests/browser_check.py` at the 390-pixel viewport assertion. RC2 addresses the responsive layout without weakening the existing assertion: narrow headers stack, controls and grid children can shrink, and labels and cards wrap. The standalone generator now verifies both the Arena and tactical HTML files. All gameplay JavaScript is unchanged.

## Actual local verification

- `node --test tests/*.test.js`: 115 passed, 0 failed, 0 skipped.
- `python scripts/build-standalone.py --check`: both pages match source.
- Eight existing browser suites passed under local Chromium, plus `layout_browser_check.py`: 42 combinations of seven modes and six viewport widths (320, 360, 390, 600, 768 and 1100 pixels), no horizontal document overflow or page errors.
- `hosted_browser_check.py`: local environment blocks HTTP navigation (`ERR_BLOCKED_BY_ADMINISTRATOR`). This is not a pass. GitHub CI must run the real modular-page navigation and native localStorage reload test without fallback. The existing controlled storage test is not a substitute.

## CI and public deployment gates

Check [Actions](https://github.com/yyryang-source/Neon-Core/actions) on the exact candidate commit. Required: all Node, build and browser steps pass, including the HTTP-origin suite. Do not declare a final release while the run is pending or failed. Enable Pages with main / root (or equivalent static hosting) and open the deployed URL on a real browser. Confirm navigation from tactical to Arena, no missing scripts, complete one tutorial, launch and save a mission, reload the hosted page, restore the checkpoint, and confirm the correct seed and loadout. Localhost CI is not the public deployment test.

## Manual acceptance checklist (not yet performed)

| Gate | Procedure | Passing criterion |
| --- | --- | --- |
| Desktop gameplay | Complete tutorial then a five-wave Arena mission, including pause, restart and upgrade | No stuck states; correct win/loss and statistics |
| Phone touch | On a physical phone, move and aim simultaneously, shoot, dash and EMP | Controls respond, no unwanted page scroll, menus remain reachable |
| Physical gamepad | Connect a standard mapped controller; move, aim, fire, dash, EMP, pause and navigate | No stuck input after release or reconnect; controls usable |
| Hosted persistence | Save and return, close and reopen the hosted page, restore | Start-of-wave checkpoint restores seed, gear and progress |
| Human balance | Play at least one run per loadout and record outcomes, friction and observations | Record actual data; investigate reproducible blockers rather than assuming equal balance |
| Audio and visual comfort | Listen to music/effects and test mute and reduced motion | No unwanted sound, controls and legibility acceptable |

Status: local candidate passed all runnable regressions; actual GitHub CI, public deployment, physical hardware and human experience gates are separate and must be verified. This report describes assisted prototype verification, not an independent student contribution or awarded competency.
