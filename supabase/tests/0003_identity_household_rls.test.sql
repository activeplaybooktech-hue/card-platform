begin;

select plan(6);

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

select lives_ok(
  $test$
    do $block$
    begin
      begin
        perform 1 from family.family;
        raise exception 'DIRECT_READ_WAS_ALLOWED';
      exception when insufficient_privilege then
        null;
      end;
    end
    $block$
  $test$,
  'authenticated clients cannot read Household tables directly'
);

select lives_ok(
  $test$
    do $block$
    begin
      begin
        perform 1 from iam.device_registration;
        raise exception 'DIRECT_READ_WAS_ALLOWED';
      exception when insufficient_privilege then
        null;
      end;
    end
    $block$
  $test$,
  'authenticated clients cannot read device tables directly'
);

select lives_ok(
  $test$
    do $block$
    begin
      begin
        update family.child_profile
        set nickname = 'Forbidden'
        where id = '40000000-0000-0000-0000-000000000001';
        raise exception 'DIRECT_WRITE_WAS_ALLOWED';
      exception when insufficient_privilege then
        null;
      end;
    end
    $block$
  $test$,
  'authenticated clients cannot mutate child profiles directly'
);

reset role;
set local role anon;
select lives_ok(
  $test$
    do $block$
    begin
      begin
        perform 1 from iam.profile;
        raise exception 'ANONYMOUS_READ_WAS_ALLOWED';
      exception when insufficient_privilege then
        null;
      end;
    end
    $block$
  $test$,
  'anonymous clients cannot read adult profiles directly'
);

reset role;
create temporary table core_api_probe (
  family_count integer not null,
  child_profile_count integer not null
) on commit drop;
grant insert, select on core_api_probe to core_api_identity;
set local role core_api_identity;
insert into core_api_probe (family_count, child_profile_count)
select
  (select count(*)::integer from family.family),
  (select count(*)::integer from family.child_profile);

reset role;
select is(
  (select family_count from core_api_probe),
  1,
  'Core API identity can read the synthetic Household'
);
select is(
  (select child_profile_count from core_api_probe),
  2,
  'Core API identity can read scoped child-profile rows'
);

select * from finish();
rollback;
