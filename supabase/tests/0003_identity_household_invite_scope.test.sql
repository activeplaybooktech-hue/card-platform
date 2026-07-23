begin;

select plan(4);

select has_table(
  'family',
  'household_invite_child_scope',
  'invitation child scope storage exists'
);

select ok(
  (
    select c.relrowsecurity and c.relforcerowsecurity
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'family' and c.relname = 'household_invite_child_scope'
  ),
  'invitation child scope enables and forces RLS'
);

select is_empty(
  $$
    select table_name
    from information_schema.role_table_grants
    where grantee in ('anon', 'authenticated')
      and table_schema = 'family'
      and table_name = 'household_invite_child_scope'
  $$,
  'clients have no direct invitation child scope privilege'
);

select is(
  (
    select count(*)::integer
    from pg_policies
    where schemaname = 'family'
      and tablename = 'household_invite_child_scope'
      and 'core_api_identity' = any(roles)
  ),
  1,
  'only the Core API policy owns invitation child scope access'
);

select * from finish();
rollback;
