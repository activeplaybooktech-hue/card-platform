# Local Supabase foundation

This project is local-only and is not linked to any remote Supabase project. It applies the released production baseline plus Identity/Household 1.1 migrations, retains the technical RLS probe, and contains only explicitly synthetic seed rows.

The final local migration grants the non-login `core_api_identity` and `outbox_publisher` roles to the local `postgres` account so integration tests can use `SET LOCAL ROLE`. Production login-role membership remains an infrastructure responsibility and must not reuse this local wiring.

Run `pnpm dev:supabase`, `pnpm db:reset`, and `pnpm db:test:rls` after Docker Desktop and Supabase CLI are installed. The migration is forward-fixed by a later ordered migration; for a local reset, discard the local containers with the documented reset command rather than editing an applied migration.
