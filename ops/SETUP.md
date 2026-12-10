# One-time setup (you, about two hours)

- [ ] Check the name: domain, App Store, Google Play, Reddit username.
- [x] Create the GitHub repo `splitfree` (public, no README), then from this folder:
      `git init && git add . && git commit -m "Initial scaffold" && git branch -M main && git remote add origin git@github.com:<you>/splitfree.git && git push -u origin main`
- [x] Create labels: bug, feature, research, from-reddit, ready. Create an `ops` branch.
- [x] Add the repo to the Claude session so agents can open issues and PRs.
- [ ] Supabase: create a free project; add `SUPABASE_URL` and `SUPABASE_ANON_KEY` as GitHub Actions secrets yourself.
- [ ] Apple Developer Program ($99/year) and Google Play Console ($25 once).
- [ ] Expo account; connect EAS to the repo.
- [ ] Reddit: use an account with real history, or start commenting genuinely now (no links) for 2 weeks before launch.
- [ ] Sign in to Reddit in the browser the scout uses; keep the Claude desktop app open at 8:47 and 18:47.
- [ ] Start the orchestrator with `ops/prompts/orchestrator.md`, then ask it to create the scout and metrics scheduled tasks.
