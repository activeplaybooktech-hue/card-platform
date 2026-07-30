begin;

select plan(7);

select is_empty(
  $$
    select required_name
    from (
      values
        ('account_preference'),
        ('security_alert'),
        ('shared_device_mode')
    ) expected(required_name)
    where not exists (
      select 1
      from information_schema.tables
      where table_schema = 'iam'
        and table_name = expected.required_name
    )
  $$,
  'Identity and Household 1.2 business tables exist'
);

select is_empty(
  $$
    select c.relname
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'iam'
      and c.relname in (
        'account_preference',
        'security_alert',
        'shared_device_mode'
      )
      and (not c.relrowsecurity or not c.relforcerowsecurity)
  $$,
  'Identity and Household 1.2 business tables enable and force RLS'
);

select is_empty(
  $$
    select table_name
    from information_schema.role_table_grants
    where grantee in ('anon', 'authenticated')
      and table_schema = 'iam'
      and table_name in (
        'account_preference',
        'security_alert',
        'shared_device_mode'
      )
  $$,
  'clients have no direct Identity and Household 1.2 table privileges'
);

select is(
  (
    select count(*)::integer
    from pg_policies
    where schemaname = 'iam'
      and tablename in (
        'account_preference',
        'security_alert',
        'shared_device_mode'
      )
      and 'core_api_identity' = any(roles)
  ),
  3,
  'Core API owns one policy for each Identity and Household 1.2 table'
);

select is(
  (
    select shared_parent_inactivity_seconds
    from iam.authorization_policy
    where is_active
  ),
  300,
  'shared Parent Mode uses the approved five-minute inactivity timeout'
);

select is_empty(
  $$
    select column_name
    from information_schema.columns
    where table_schema = 'iam'
      and table_name in ('adult_session', 'account_preference')
      and column_name in (
        'access_token',
        'refresh_token',
        'otp',
        'notification_permission',
        'analytics_consent'
      )
  $$,
  'session credentials, OTP proofs and device-local preferences are not stored'
);

select is(
  (
    select count(*)::integer
    from information_schema.columns
    where (table_schema, table_name, column_name) in (
      ('iam', 'adult_session', 'subject_digest'),
      ('family', 'household_invite', 'recipient_hint')
    )
  ),
  2,
  'session subject digest and masked invitation hint columns exist'
);

select * from finish();
rollback;
