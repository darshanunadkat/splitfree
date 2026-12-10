# State

Updated: 2026-12-10 by setup

## Phase
Week 0: validate and warm up. Week 0 starts Monday 2026-12-14 (assumed; change if wrong).

## Done
- Repo scaffold: `core/` with splits, balances and debt simplification (13 tests passing).
- Supabase schema + row-level security draft in `supabase/migrations/0001_init.sql`.
- CI workflow for core tests (`.github/workflows/ci.yml`).
- GitHub repo created: https://github.com/darshanunadkat/splitfree (public), with `main` and `ops` branches.
- Labels created: bug, feature, research, from-reddit, ready.
- Issues #1-#10 opened from the first-issues list (ops/ISSUES.md removed).

## In flight
- Nothing yet.

## Needs the human
- [ ] Check the name "SplitFree": domain, App Store, Google Play, Reddit username.
- [ ] Add the repo to the Claude session so agents can open issues and PRs.
- [ ] Supabase: create a free project; add `SUPABASE_URL` and `SUPABASE_ANON_KEY` as GitHub Actions secrets yourself.
- [ ] Apple Developer Program ($99/year) and Google Play Console ($25 once).
- [ ] Expo account; connect EAS to the repo.
- [ ] Reddit: use an account with real history, or start commenting genuinely now (no links) for 2 weeks before launch.
- [ ] Sign in to Reddit in the browser the scout uses; keep the Claude desktop app open at 8:47 and 18:47.
- [ ] Start the orchestrator with `ops/prompts/orchestrator.md`, then ask it to create the scout and metrics scheduled tasks.

## Gate progress
- Waitlist signups: 0 / 200
- Splitwise limits confirmed: no

## Supabase (updated 2026-12-10)
- Project `splitfree`, ref `gsnuktpgfzeslewnxngo`, us-east-1, Postgres 17.
- Applied: `0001_init` (6 tables, RLS on all, helper functions).
- Pending: `0002_private_helpers` moves the RLS helpers out of the public API
  (fixes Supabase security lint 0029). It drops two functions and recreates
  six policies, so Supabase asks for confirmation before it runs.
- Use the publishable key (`sb_publishable_...`) in the app, not the legacy anon JWT.
- No profile row is created on sign-up yet; the app or a trigger must create it.
