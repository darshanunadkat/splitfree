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
- Applied migrations: `0001_init`, `0002_private_helpers`, `0003_grants_and_profiles`.
  Repo files in `supabase/migrations/` match the live database.
- RLS smoke test (`supabase/tests/rls_smoke.sql`) passed 17/17 checks; Supabase
  security advisor reports no issues.
- A profile row is created automatically on sign-up (trigger on auth.users).
- Use the publishable key (`sb_publishable_...`) in the app, not the legacy anon JWT.
- Not built yet: joining a group by invite link (#7). Plan: Supabase anonymous
  sign-in for guests + a `join_group(token, name)` function.
- Generate DB types for the app with the Supabase connector or CLI when #1 starts.

## Research
- Issue #3 done: see `ops/research/splitwise-limits.md`. The daily cap is real but the
  exact number (3 or 4) is unconfirmed; check in the app before quoting it. Many small
  competitors already target "Splitwise alternative", so lead with open source,
  self-hosting, no account for friends, and no ads.
