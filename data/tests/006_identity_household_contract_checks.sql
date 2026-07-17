-- Static database contract checks after migrations 001, 004 and policy 005.
do $$
declare
  missing text[];
begin
  select array_agg(required_name) into missing
  from (
    values
      ('authorization_policy_one_active_idx'),
      ('family_one_owned_household_per_account_idx'),
      ('family_one_active_owner_idx'),
      ('family_one_active_coadmin_idx'),
      ('ownership_transfer_one_pending_per_family_idx'),
      ('outbox_identity_household_dedupe_idx')
  ) expected(required_name)
  where not exists (
    select 1 from pg_indexes i where i.indexname = expected.required_name
  );
  if missing is not null then
    raise exception 'Missing Identity/Household indexes: %', missing;
  end if;

  if exists (
    select 1
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname in ('iam', 'family')
      and c.relname in (
        'profile', 'authorization_policy', 'auth_challenge', 'device_registration',
        'adult_session', 'idempotency_record', 'break_glass_grant', 'family',
        'family_member', 'household_invite', 'member_child_scope',
        'ownership_transfer', 'child_profile'
      )
      and (not c.relrowsecurity or not c.relforcerowsecurity)
  ) then
    raise exception 'Identity/Household table missing ENABLE/FORCE RLS';
  end if;

  if exists (
    select 1
    from pg_policies
    where schemaname in ('iam', 'family', 'audit')
      and roles && array['anon', 'authenticated']::name[]
  ) then
    raise exception 'Client business-table RLS policy exists';
  end if;

  if exists (
    select 1
    from information_schema.role_table_grants
    where grantee in ('anon', 'authenticated')
      and table_schema in ('iam', 'family', 'audit')
  ) then
    raise exception 'Client business-table SQL privilege exists';
  end if;

  if (select count(*) from iam.authorization_policy where is_active) <> 1 then
    raise exception 'Exactly one active authorization policy is required';
  end if;
end
$$;
