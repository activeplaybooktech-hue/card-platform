-- PRE-TRAFFIC rollback only for migration 004.
-- This script refuses to run after Identity/Household 1.1 data or events exist.
-- It deliberately keeps append-only audit protection and read-only RLS hardening.
begin;

set local lock_timeout = '10s';

do $$
begin
  if current_setting('app.rollback_ticket', true) is null
     or current_setting('app.pre_traffic_confirmed', true) <> 'true' then
    raise exception 'ROLLBACK_REQUIRES_TICKET_AND_PRE_TRAFFIC_CONFIRMATION';
  end if;

  if exists (select 1 from iam.auth_challenge)
     or exists (select 1 from family.household_invite)
     or exists (select 1 from family.member_child_scope)
     or exists (select 1 from family.ownership_transfer)
     or exists (select 1 from iam.device_registration)
     or exists (select 1 from iam.adult_session)
     or exists (select 1 from iam.idempotency_record)
     or exists (select 1 from iam.break_glass_grant)
     or exists (
       select 1 from audit.domain_event_outbox
       where event_type in (
         'IdentityAccountChanged', 'AuthenticationFactorChanged', 'RecoveryChanged',
         'HouseholdChanged', 'HouseholdInviteChanged', 'MembershipChanged',
         'ChildProfileChanged', 'DeviceTrustChanged', 'SessionRevoked'
       )
     ) then
    raise exception 'ROLLBACK_FORBIDDEN_AFTER_1_1_TRAFFIC_USE_FORWARD_FIX';
  end if;

  if exists (select 1 from family.family where display_name is null)
     or exists (select 1 from iam.profile where version <> 1 or authorization_version <> 1)
     or exists (select 1 from family.family where version <> 1 or authorization_version <> 1)
     or exists (select 1 from family.family_member where version <> 1 or authorization_version <> 1)
     or exists (select 1 from family.child_profile where version <> 1) then
    raise exception 'ROLLBACK_PRECONDITION_FAILED_EXISTING_ROWS_CHANGED';
  end if;
end
$$;

drop trigger if exists trg_device_limits on iam.device_registration;
drop trigger if exists trg_household_invite_transition on family.household_invite;
drop trigger if exists trg_family_member_limits on family.family_member;
drop trigger if exists trg_family_owner_membership_from_family on family.family;
drop trigger if exists trg_family_owner_membership_from_member on family.family_member;
drop function if exists iam.enforce_device_limits();
drop function if exists family.guard_invite_transition();
drop function if exists family.enforce_membership_limits();
drop function if exists family.assert_active_owner_membership();
drop function if exists iam.current_authorization_policy();

drop table iam.break_glass_grant;
drop table iam.idempotency_record;
drop table iam.adult_session;
drop table iam.device_registration;
drop table family.ownership_transfer;
drop table family.member_child_scope;
drop table family.household_invite;
drop table iam.auth_challenge;
drop table iam.authorization_policy;

drop index if exists family.family_one_active_coadmin_idx;
drop index if exists family.family_one_active_owner_idx;
drop index if exists family.family_member_account_active_idx;
drop index if exists family.family_one_owned_household_per_account_idx;

alter table family.child_profile
  drop constraint if exists child_profile_version_check,
  drop column version;
alter table family.family_member
  drop constraint if exists family_member_revoked_at_check,
  drop constraint if exists family_member_authorization_version_check,
  drop constraint if exists family_member_version_check,
  drop constraint if exists family_member_id_unique,
  drop column revoked_at,
  drop column authorization_version,
  drop column version,
  drop column id;
alter table family.family_member drop constraint if exists family_member_status_check;
alter table family.family_member
  add constraint family_member_status_check check (status in ('INVITED', 'ACTIVE', 'SUSPENDED', 'REMOVED'));
alter table family.family
  alter column display_name set not null,
  drop constraint if exists family_authorization_version_check,
  drop constraint if exists family_version_check,
  drop column authorization_version,
  drop column version;
alter table iam.profile
  drop constraint if exists profile_authorization_version_check,
  drop constraint if exists profile_version_check,
  drop constraint if exists profile_status_check,
  drop constraint if exists profile_account_kind_adult_check,
  drop column authorization_version,
  drop column version,
  drop column status,
  drop column account_kind;

commit;
