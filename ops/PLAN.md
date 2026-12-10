# SplitFree plan (source of truth for agents)

Full plan: https://claude.ai/artifact/Wn13EH9S19qeejLxDb6opX
Board: https://claude.ai/artifact/1XCdWSUxrasPyo5qEtWv5v

## Goal
Open-source, MIT-licensed Splitwise replacement: native iOS/Android + web, free hosted
version, friends join by link with no account. Target: 1,000 active groups (a group with
an expense in the last 7 days) at week 19.

## Phases and gates
| Weeks | Phase | Gate to pass before the next phase |
| --- | --- | --- |
| 0 | Validate, warm up Reddit account, landing page | 200 waitlist signups; Splitwise free-plan limits confirmed |
| 1-3 | Core: `core/`, Supabase schema + RLS, MVP screens | 5 real friend groups use the web build for a week |
| 4-5 | Mobile: offline outbox, push, multi-currency, TestFlight/Play | 20 testers, no open data-loss bugs |
| 6 | Splitwise CSV import, MIT repo public, app stores, launch posts | Both apps live, launch posts up |
| 7-12 | Grow: ship weekly from `from-reddit` issues | 400 active groups |
| 13-19 | Pro (~$3/mo): receipt scanning, recurring, export | Day-90 checkpoint |

## Day-90 checkpoint (week 19)
- 1,000+ active groups: keep going.
- 300-999: fix the drop-off, 6 more weeks.
- Under 300: stop; reuse the stack for freelancer invoicing.

## Hard rules for every agent
1. Never post, comment, vote or message on Reddit. Draft only; the human approves each draft.
2. Never merge to main. Open PRs; the human merges.
3. Never enter passwords, payment details or secrets; never submit to app stores.
4. Money is integer cents + ISO currency. Splits must sum to the total exactly.
5. Tests first. `npm test` must pass before a PR is opened.
6. Read `ops/STATE.md` at the start; the orchestrator rewrites it at the end of each cycle.
