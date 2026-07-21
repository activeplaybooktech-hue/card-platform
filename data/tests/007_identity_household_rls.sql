-- Behavioural RLS test. Run on an isolated Supabase database after reset.
-- Synthetic UUIDs only; transaction always rolls back.
begin;

insert into auth.users (id, aud, role, email, created_at, updated_at)
values
  ('10000000-0000-0000-0000-000000000001', 'authenticated', 'authenticated', 'owner@example.test', now(), now()),
  ('10000000-0000-0000-0000-000000000002', 'authenticated', 'authenticated', 'caregiver@example.test', now(), now()),
  ('10000000-0000-0000-0000-000000000003', 'authenticated', 'authenticated', 'outsider@example.test', now(), now());

insert into iam.profile (user_id) values
  ('10000000-0000-0000-0000-000000000001'),
  ('10000000-0000-0000-0000-000000000002'),
  ('10000000-0000-0000-0000-000000000003');

insert into family.family (id, display_name, owner_user_id)
values ('20000000-0000-0000-0000-000000000001', 'Synthetic Household', '10000000-0000-0000-0000-000000000001');
insert into family.family_member (id, family_id, user_id, role, status, joined_at)
values
  ('30000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'ACCOUNT_OWNER', 'ACTIVE', now()),
  ('30000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000002', 'CAREGIVER', 'ACTIVE', now());
insert into family.child_profile (id, family_id, nickname, age_band, language_mode)
values
  ('40000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001', 'Mẫu A', '24_35_MONTHS', 'VI'),
  ('40000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000001', 'Mẫu B', '36_47_MONTHS', 'VI');
insert into family.member_child_scope (membership_id, child_profile_id)
values ('30000000-0000-0000-0000-000000000002', '40000000-0000-0000-0000-000000000001');

set local role authenticated;
select set_config('request.jwt.claim.sub', '10000000-0000-0000-0000-000000000002', true);

do $$
begin
  begin
    perform 1 from family.family;
    raise exception 'Expected direct client business-read denial';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from iam.device_registration;
    raise exception 'Expected direct client device-read denial';
  exception when insufficient_privilege then
    null;
  end;
  begin
    update family.child_profile set nickname = 'Forbidden'
    where id = '40000000-0000-0000-0000-000000000001';
    raise exception 'Expected direct client business-write denial';
  exception when insufficient_privilege then
    null;
  end;
end
$$;

reset role;
set local role core_api_identity;
do $$
begin
  if (select count(*) from family.family) <> 1 then
    raise exception 'Core API identity cannot read the synthetic Household';
  end if;
  if (select count(*) from family.child_profile) <> 2 then
    raise exception 'Core API identity cannot read the synthetic child profiles';
  end if;
end
$$;

reset role;
rollback;
