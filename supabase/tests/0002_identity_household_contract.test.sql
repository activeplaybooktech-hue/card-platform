begin;

select plan(8);

select is_empty(
  $$
    select required_name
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
    )
  $$,
  'all Identity and Household invariant indexes exist'
);

select is_empty(
  $$
    select c.relname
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
  $$,
  'all Identity and Household business tables enable and force RLS'
);

select is_empty(
  $$
    select policyname
    from pg_policies
    where schemaname in ('iam', 'family', 'audit')
      and roles && array['anon', 'authenticated']::name[]
  $$,
  'no client business-table RLS policy exists'
);

select is_empty(
  $$
    select table_name
    from information_schema.role_table_grants
    where grantee in ('anon', 'authenticated')
      and table_schema in ('iam', 'family', 'audit')
  $$,
  'no client business-table SQL privilege exists'
);

select is(
  (select count(*)::integer from iam.authorization_policy where is_active),
  1,
  'exactly one authorization policy is active'
);

select is_empty(
  $$
    select column_name
    from information_schema.columns
    where table_schema = 'family'
      and table_name = 'child_profile'
      and column_name in (
        'user_id', 'auth_user_id', 'credential_id', 'session_id', 'child_credential',
        'password', 'exact_date_of_birth', 'date_of_birth', 'birth_date',
        'photo', 'photo_url', 'voice', 'voice_url', 'free_text', 'school',
        'precise_location'
      )
  $$,
  'ChildProfile has no authentication, exact birth, biometric or free-text fields'
);

select is(
  (
    select count(*)::integer
    from pg_constraint
    where conname = 'child_profile_no_unrestricted_preferences_check'
      and conrelid = 'family.child_profile'::regclass
  ),
  1,
  'ChildProfile compatibility preferences remain constrained to an empty object'
);

select is_empty(
  $$
    select table_name || '.' || column_name
    from information_schema.columns
    where table_schema = 'iam'
      and table_name in ('device_registration', 'adult_session')
      and column_name in (
        'ip_address', 'last_ip_address', 'gps', 'latitude', 'longitude',
        'precise_location', 'camera_frame', 'raw_integrity_token',
        'integrity_token', 'access_token', 'refresh_token'
      )
  $$,
  'device and adult-session tables contain no forbidden location, camera, raw integrity or token fields'
);

select * from finish();
rollback;
