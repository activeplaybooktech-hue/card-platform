# Local Supabase foundation

This project is local-only and is not linked to any remote Supabase project. It contains one technical RLS probe, no domain tables, no users, and no seed rows.

Run `pnpm dev:supabase`, `pnpm db:reset`, and `pnpm db:test:rls` after Docker Desktop and Supabase CLI are installed. The migration is forward-fixed by a later ordered migration; for a local reset, discard the local containers with the documented reset command rather than editing an applied migration.
