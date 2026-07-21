begin;

create schema if not exists app_private;
revoke all on schema app_private from public, anon, authenticated;

create table public.bootstrap_rls_probe (
  fixture_id text primary key,
  fixture_marker text not null check (fixture_marker = 'SYNTHETIC_NON_PRODUCTION'),
  created_at timestamptz not null default statement_timestamp()
);

alter table public.bootstrap_rls_probe enable row level security;
alter table public.bootstrap_rls_probe force row level security;

create policy bootstrap_no_client_access
on public.bootstrap_rls_probe
as restrictive
for all
to public
using (false)
with check (false);

revoke all on public.bootstrap_rls_probe from public, anon, authenticated;

comment on table public.bootstrap_rls_probe is
  'CODEX-000 technical RLS harness only. Contains no business or production data.';

commit;
