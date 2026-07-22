-- Identity & Household RLS 1.1.0.
-- Defense-in-depth only. Business queries and commands use Core API.
begin;

set local lock_timeout = '10s';

alter table iam.profile enable row level security;
alter table iam.profile force row level security;
alter table iam.authorization_policy enable row level security;
alter table iam.authorization_policy force row level security;
alter table iam.auth_challenge enable row level security;
alter table iam.auth_challenge force row level security;
alter table iam.device_registration enable row level security;
alter table iam.device_registration force row level security;
alter table iam.adult_session enable row level security;
alter table iam.adult_session force row level security;
alter table iam.idempotency_record enable row level security;
alter table iam.idempotency_record force row level security;
alter table iam.break_glass_grant enable row level security;
alter table iam.break_glass_grant force row level security;
alter table family.family enable row level security;
alter table family.family force row level security;
alter table family.family_member enable row level security;
alter table family.family_member force row level security;
alter table family.household_invite enable row level security;
alter table family.household_invite force row level security;
alter table family.member_child_scope enable row level security;
alter table family.member_child_scope force row level security;
alter table family.ownership_transfer enable row level security;
alter table family.ownership_transfer force row level security;
alter table family.child_profile enable row level security;
alter table family.child_profile force row level security;
alter table audit.audit_log enable row level security;
alter table audit.audit_log force row level security;
alter table audit.domain_event_outbox enable row level security;
alter table audit.domain_event_outbox force row level security;

drop policy if exists profile_self_read on iam.profile;
drop policy if exists profile_self_update on iam.profile;
drop policy if exists family_member_read on family.family;
drop policy if exists family_owner_insert on family.family;
drop policy if exists family_owner_update on family.family;
drop policy if exists family_members_visible on family.family_member;
drop policy if exists child_profile_family_read on family.child_profile;
drop policy if exists child_profile_admin_write on family.child_profile;

create or replace function family.has_active_membership(target_family_id uuid)
returns boolean
language sql
stable
security definer
set search_path = family, auth, pg_catalog
as $$
  select exists (
    select 1
    from family.family_member fm
    where fm.family_id = target_family_id
      and fm.user_id = auth.uid()
      and fm.status = 'ACTIVE'
  )
$$;

create or replace function family.can_read_member(target_family_id uuid, target_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = family, auth, pg_catalog
as $$
  select exists (
    select 1
    from family.family_member self
    where self.family_id = target_family_id
      and self.user_id = auth.uid()
      and self.status = 'ACTIVE'
      and (self.role in ('ACCOUNT_OWNER', 'FAMILY_ADMIN') or target_user_id = auth.uid())
  )
$$;

create or replace function family.can_read_child(target_family_id uuid, target_child_id uuid)
returns boolean
language sql
stable
security definer
set search_path = family, auth, pg_catalog
as $$
  select exists (
    select 1
    from family.family_member self
    where self.family_id = target_family_id
      and self.user_id = auth.uid()
      and self.status = 'ACTIVE'
      and (
        self.role in ('ACCOUNT_OWNER', 'FAMILY_ADMIN')
        or (
          self.role = 'CAREGIVER'
          and exists (
            select 1
            from family.member_child_scope scope
            where scope.membership_id = self.id
              and scope.child_profile_id = target_child_id
          )
        )
      )
  )
$$;

revoke all on function family.has_active_membership(uuid) from public;
revoke all on function family.can_read_member(uuid, uuid) from public;
revoke all on function family.can_read_child(uuid, uuid) from public;
revoke execute on function family.has_active_membership(uuid) from anon, authenticated;
revoke execute on function family.can_read_member(uuid, uuid) from anon, authenticated;
revoke execute on function family.can_read_child(uuid, uuid) from anon, authenticated;

-- OD-066: mobile/web clients use Supabase Auth only. They have no direct
-- PostgREST access to business tables, including reads. Core API owns every
-- business query/command and RLS remains forced as defense-in-depth.

grant usage on schema iam, family, audit to core_api_identity;
grant select on iam.authorization_policy to core_api_identity;
grant select, insert, update, delete on
  iam.profile,
  iam.auth_challenge,
  iam.device_registration,
  iam.adult_session,
  iam.idempotency_record,
  iam.break_glass_grant,
  family.family,
  family.family_member,
  family.household_invite,
  family.member_child_scope,
  family.ownership_transfer,
  family.child_profile
to core_api_identity;
grant insert on audit.audit_log, audit.domain_event_outbox to core_api_identity;
grant usage, select on sequence audit.audit_log_id_seq to core_api_identity;

create policy core_api_authorization_policy_read_v1_1
  on iam.authorization_policy for select
  to core_api_identity
  using (true);
create policy core_api_profile_all_v1_1
  on iam.profile for all to core_api_identity using (true) with check (true);
create policy core_api_challenge_all_v1_1
  on iam.auth_challenge for all to core_api_identity using (true) with check (true);
create policy core_api_device_all_v1_1
  on iam.device_registration for all to core_api_identity using (true) with check (true);
create policy core_api_session_all_v1_1
  on iam.adult_session for all to core_api_identity using (true) with check (true);
create policy core_api_idempotency_all_v1_1
  on iam.idempotency_record for all to core_api_identity using (true) with check (true);
create policy core_api_break_glass_all_v1_1
  on iam.break_glass_grant for all to core_api_identity using (true) with check (true);
create policy core_api_family_all_v1_1
  on family.family for all to core_api_identity using (true) with check (true);
create policy core_api_family_member_all_v1_1
  on family.family_member for all to core_api_identity using (true) with check (true);
create policy core_api_invite_all_v1_1
  on family.household_invite for all to core_api_identity using (true) with check (true);
create policy core_api_member_child_scope_all_v1_1
  on family.member_child_scope for all to core_api_identity using (true) with check (true);
create policy core_api_owner_transfer_all_v1_1
  on family.ownership_transfer for all to core_api_identity using (true) with check (true);
create policy core_api_child_profile_all_v1_1
  on family.child_profile for all to core_api_identity using (true) with check (true);
create policy core_api_audit_insert_v1_1
  on audit.audit_log for insert to core_api_identity with check (true);
create policy core_api_outbox_insert_v1_1
  on audit.domain_event_outbox for insert to core_api_identity with check (true);

grant usage on schema audit to outbox_publisher;
grant select, update (published_at, publish_attempts) on audit.domain_event_outbox to outbox_publisher;
create policy outbox_publisher_read_v1_1
  on audit.domain_event_outbox for select
  to outbox_publisher
  using (published_at is null);
create policy outbox_publisher_delivery_update_v1_1
  on audit.domain_event_outbox for update
  to outbox_publisher
  using (published_at is null)
  with check (publish_attempts >= 0);

-- No anon/authenticated policy exists for any Identity/Household business table.
revoke all privileges on
  iam.profile,
  iam.authorization_policy,
  iam.auth_challenge,
  iam.device_registration,
  iam.adult_session,
  iam.idempotency_record,
  iam.break_glass_grant,
  family.family,
  family.family_member,
  family.household_invite,
  family.member_child_scope,
  family.ownership_transfer,
  family.child_profile,
  audit.audit_log,
  audit.domain_event_outbox
from anon, authenticated;

commit;
