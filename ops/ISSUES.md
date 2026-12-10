# First issues to open on GitHub

The orchestrator opens these as GitHub issues once the repo exists, then deletes this file.

1. **Generate the Expo app** in `app/` (tabs template), add it to workspaces, import `@splitfree/core`. Label: feature.
2. **Landing page with waitlist**: one static page (name, one-line pitch, email field). Host on GitHub Pages or Vercel. Label: feature.
3. **Confirm Splitwise free-plan limits** from Splitwise's own site and app; record in `ops/research/splitwise-limits.md` with links. Label: research.
4. **Supabase schema review**: review `supabase/migrations/0001_init.sql`, add an edge function for joining by invite token, add RLS tests. Label: feature.
5. **Group and expense screens (MVP)**: create group, add members by name, add expense with the four split types, balances view. Label: feature.
6. **Settle up screen**: show `simplifyDebts` payments, record a settlement. Label: feature.
7. **Share link join flow**: open invite link, pick your name from the member list or add yourself, no account needed. Label: feature.
8. **Multi-currency rules**: balances per currency; no automatic FX in v1. Label: feature.
9. **Splitwise CSV importer** in `import/` with fixtures and tests. Label: feature.
10. **Offline outbox**: SQLite queue that only clears after the server confirms. Label: feature.
