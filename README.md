# SplitFree

Open-source bill splitting for friends, trips and roommates. No daily limits, no ads, and friends can join a group from a link without making an account. MIT licensed and self-hostable.

> Status: early development (week 0). Not usable yet.

## What's here

| Folder | What it holds |
| --- | --- |
| `core/` | Pure TypeScript for splits, balances and debt simplification, fully tested |
| `supabase/` | Postgres schema and row-level security |
| `app/` | The Expo app for iOS, Android and web (to be generated, see `ops/ISSUES.md`) |
| `import/` | Splitwise CSV importer (planned) |
| `ops/` | Plan, state and logs for the agents that help build this |

## Develop

```bash
npm install
npm test          # runs core tests
npm run typecheck
```

## Rules for money

- Amounts are integer cents plus an ISO currency code. Never floats.
- Every split adds up to the total exactly; leftover cents go to the largest remainders.
- Balances are computed from expenses and settlements, never stored.

## License

MIT. See `LICENSE`.
