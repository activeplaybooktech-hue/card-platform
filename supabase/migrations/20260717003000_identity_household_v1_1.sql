-- Identity & Household contract 1.1.0.
-- Expand migration. Apply after 001_production_baseline.sql and before
-- 005_identity_household_rls.sql. All production commands still use Core API.
begin;

set local lock_timeout = '10s';
set local statement_timeout = '120s';

do $$
begin
  if not exists (select 1 from pg_roles where rolname = 'core_api_identity') then
    create role core_api_identity nologin noinherit nobypassrls;
  end if;
  if not exists (select 1 from pg_roles where rolname = 'outbox_publisher') then
    create role outbox_publisher nologin noinherit nobypassrls;
  end if;
end
$$;

create table iam.authorization_policy (
  policy_version text primary key,
  is_active boolean not null default false,
  max_owned_households_per_account integer not null check (max_owned_households_per_account = 1),
  max_memberships_per_account integer not null check (max_memberships_per_account between 1 and 20),
  max_caregivers_per_household integer not null check (max_caregivers_per_household between 0 and 20),
  max_trusted_devices_per_account integer not null check (max_trusted_devices_per_account between 1 and 20),
  max_trusted_devices_per_household integer not null check (max_trusted_devices_per_household between 1 and 100),
  recent_auth_high_risk_seconds integer not null check (recent_auth_high_risk_seconds = 300),
  recent_auth_administration_seconds integer not null check (recent_auth_administration_seconds = 900),
  break_glass_max_seconds integer not null check (break_glass_max_seconds = 1800),
  effective_from timestamptz not null,
  created_at timestamptz not null default now()
);
create unique index authorization_policy_one_active_idx
  on iam.authorization_policy (is_active)
  where is_active;

insert into iam.authorization_policy (
  policy_version,
  is_active,
  max_owned_households_per_account,
  max_memberships_per_account,
  max_caregivers_per_household,
  max_trusted_devices_per_account,
  max_trusted_devices_per_household,
  recent_auth_high_risk_seconds,
  recent_auth_administration_seconds,
  break_glass_max_seconds,
  effective_from
) values ('IH-SEC-1.0.0', true, 1, 5, 4, 3, 10, 300, 900, 1800, '2026-07-17T00:00:00Z');

alter table iam.profile
  add column account_kind text not null default 'ADULT',
  add column status text not null default 'ACTIVE',
  add column version integer not null default 1,
  add column authorization_version bigint not null default 1;
alter table iam.profile
  add constraint profile_account_kind_adult_check check (account_kind = 'ADULT'),
  add constraint profile_status_check check (status in ('ACTIVE', 'SUSPENDED', 'CLOSED')),
  add constraint profile_version_check check (version > 0),
  add constraint profile_authorization_version_check check (authorization_version > 0);

alter table family.family
  alter column display_name drop not null,
  add column version integer not null default 1,
  add column authorization_version bigint not null default 1;
alter table family.family
  add constraint family_version_check check (version > 0),
  add constraint family_authorization_version_check check (authorization_version > 0);
create unique index family_one_owned_household_per_account_idx
  on family.family (owner_user_id);

alter table family.family_member
  add column id uuid not null default gen_random_uuid(),
  add column version integer not null default 1,
  add column authorization_version bigint not null default 1,
  add column revoked_at timestamptz;
alter table family.family_member drop constraint if exists family_member_status_check;
update family.family_member
set revoked_at = coalesce(joined_at, created_at)
where status = 'REMOVED' and revoked_at is null;
alter table family.family_member
  add constraint family_member_status_check check (status in ('INVITED', 'ACTIVE', 'SUSPENDED', 'REVOKED', 'REMOVED')),
  add constraint family_member_id_unique unique (id),
  add constraint family_member_version_check check (version > 0),
  add constraint family_member_authorization_version_check check (authorization_version > 0),
  add constraint family_member_revoked_at_check check ((status in ('REVOKED', 'REMOVED')) = (revoked_at is not null));
create unique index family_one_active_owner_idx
  on family.family_member (family_id)
  where role = 'ACCOUNT_OWNER' and status = 'ACTIVE';
create unique index family_one_active_coadmin_idx
  on family.family_member (family_id)
  where role = 'FAMILY_ADMIN' and status = 'ACTIVE';
create index family_member_account_active_idx
  on family.family_member (user_id, family_id)
  where status = 'ACTIVE';

alter table family.child_profile
  add column version integer not null default 1;
alter table family.child_profile
  add constraint child_profile_version_check check (version > 0),
  add constraint child_profile_no_unrestricted_preferences_check check (preferences = '{}'::jsonb);
comment on column family.child_profile.preferences is
  'Deprecated compatibility column. Must remain empty; Core API accepts only nickname, age_band and language_mode.';

create table iam.auth_challenge (
  id uuid primary key default gen_random_uuid(),
  purpose text not null check (purpose in ('REGISTER', 'LOGIN', 'RECOVERY', 'STEP_UP')),
  method text not null check (method in ('PASSKEY', 'EMAIL_OTP')),
  subject_digest text not null check (length(subject_digest) between 32 and 256),
  secret_digest text not null check (length(secret_digest) between 32 and 256),
  status text not null default 'PENDING' check (status in ('PENDING', 'VERIFIED', 'CONSUMED', 'EXPIRED', 'REJECTED')),
  attempt_count integer not null default 0 check (attempt_count between 0 and 20),
  max_attempts integer not null check (max_attempts between 1 and 20),
  expires_at timestamptz not null,
  verified_at timestamptz,
  consumed_at timestamptz,
  account_user_id uuid references auth.users(id) on delete cascade,
  version integer not null default 1 check (version > 0),
  correlation_id uuid not null,
  created_at timestamptz not null default now(),
  check (expires_at > created_at),
  check (consumed_at is null or verified_at is not null)
);
create index auth_challenge_pending_subject_idx
  on iam.auth_challenge (subject_digest, purpose, expires_at)
  where status = 'PENDING';

create table family.household_invite (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references family.family(id) on delete cascade,
  token_digest text not null unique check (length(token_digest) between 32 and 256),
  recipient_digest text not null check (length(recipient_digest) between 32 and 256),
  requested_role text not null check (requested_role in ('FAMILY_ADMIN', 'CAREGIVER')),
  status text not null default 'PENDING' check (status in ('PENDING', 'ACCEPTED', 'DECLINED', 'REVOKED', 'EXPIRED')),
  expires_at timestamptz not null,
  accepted_by_user_id uuid references auth.users(id),
  terminal_at timestamptz,
  version integer not null default 1 check (version > 0),
  created_by_user_id uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  check (expires_at > created_at),
  check ((status = 'PENDING') = (terminal_at is null)),
  check ((status = 'ACCEPTED') = (accepted_by_user_id is not null))
);
create index household_invite_family_pending_idx
  on family.household_invite (family_id, expires_at)
  where status = 'PENDING';

create table family.member_child_scope (
  membership_id uuid not null references family.family_member(id) on delete cascade,
  child_profile_id uuid not null references family.child_profile(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (membership_id, child_profile_id)
);

create table family.ownership_transfer (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references family.family(id) on delete cascade,
  source_user_id uuid not null references auth.users(id),
  target_user_id uuid not null references auth.users(id),
  status text not null default 'PENDING' check (status in ('PENDING', 'ACCEPTED', 'CANCELLED', 'EXPIRED')),
  expires_at timestamptz not null,
  terminal_at timestamptz,
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  check (source_user_id <> target_user_id),
  check (expires_at > created_at),
  check ((status = 'PENDING') = (terminal_at is null))
);
create unique index ownership_transfer_one_pending_per_family_idx
  on family.ownership_transfer (family_id)
  where status = 'PENDING';

create table iam.device_registration (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  installation_reference_digest text not null check (length(installation_reference_digest) between 32 and 256),
  display_name text check (display_name is null or length(display_name) <= 80),
  platform text not null check (platform in ('IOS', 'ANDROID', 'WEB')),
  app_version text not null check (length(app_version) between 1 and 40),
  integrity_state text not null default 'UNKNOWN' check (integrity_state in ('UNKNOWN', 'PASS', 'REVIEW', 'FAIL')),
  trust_state text not null default 'UNTRUSTED' check (trust_state in ('UNTRUSTED', 'TRUST_PENDING', 'TRUSTED', 'REVOKED')),
  version integer not null default 1 check (version > 0),
  authorization_version bigint not null default 1 check (authorization_version > 0),
  last_seen_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  unique (user_id, installation_reference_digest),
  check ((trust_state = 'REVOKED') = (revoked_at is not null))
);
create index device_registration_user_trusted_idx
  on iam.device_registration (user_id)
  where trust_state = 'TRUSTED';

create table iam.adult_session (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  device_id uuid references iam.device_registration(id) on delete set null,
  session_reference_digest text not null unique check (length(session_reference_digest) between 32 and 256),
  state text not null default 'ACTIVE' check (state in ('ACTIVE', 'REVOKED', 'EXPIRED')),
  issued_at timestamptz not null default now(),
  last_seen_at timestamptz,
  expires_at timestamptz not null,
  revoked_at timestamptz,
  version integer not null default 1 check (version > 0),
  authorization_version bigint not null check (authorization_version > 0),
  check (expires_at > issued_at),
  check ((state = 'REVOKED') = (revoked_at is not null))
);
create index adult_session_user_active_idx
  on iam.adult_session (user_id, expires_at)
  where state = 'ACTIVE';

create table iam.idempotency_record (
  id uuid primary key default gen_random_uuid(),
  actor_id text not null,
  command_id text not null,
  target_resource text not null,
  idempotency_key_digest text not null check (length(idempotency_key_digest) between 32 and 256),
  request_fingerprint text not null check (length(request_fingerprint) between 32 and 256),
  status text not null check (status in ('IN_PROGRESS', 'COMPLETED', 'FAILED')),
  response_status integer,
  response_reference uuid,
  correlation_id uuid not null,
  expires_at timestamptz not null,
  created_at timestamptz not null default now(),
  completed_at timestamptz,
  unique (actor_id, command_id, target_resource, idempotency_key_digest),
  check (expires_at > created_at),
  check ((status = 'COMPLETED') = (completed_at is not null))
);
create index idempotency_record_cleanup_idx on iam.idempotency_record (expires_at);

create table iam.break_glass_grant (
  id uuid primary key default gen_random_uuid(),
  requester_user_id uuid not null references auth.users(id),
  approver_user_id uuid references auth.users(id),
  ticket_id uuid not null,
  reason text not null check (length(reason) between 10 and 1000),
  command_id text not null,
  resource_type text not null,
  resource_id text not null,
  status text not null default 'PENDING_APPROVAL' check (status in ('PENDING_APPROVAL', 'ACTIVE', 'EXPIRED', 'REVOKED')),
  requested_at timestamptz not null default now(),
  approved_at timestamptz,
  expires_at timestamptz not null,
  revoked_at timestamptz,
  check (expires_at <= requested_at + interval '30 minutes'),
  check (approver_user_id is null or requester_user_id <> approver_user_id),
  check (status <> 'ACTIVE' or approved_at is not null)
);
create index break_glass_active_idx
  on iam.break_glass_grant (requester_user_id, expires_at)
  where status = 'ACTIVE';

create or replace function iam.current_authorization_policy()
returns iam.authorization_policy
language sql
stable
security definer
set search_path = iam, pg_catalog
as $$
  select p
  from iam.authorization_policy p
  where p.is_active
  limit 1
$$;

create or replace function family.enforce_membership_limits()
returns trigger
language plpgsql
security definer
set search_path = family, iam, pg_catalog
as $$
declare
  limits iam.authorization_policy;
  current_count integer;
begin
  if new.status <> 'ACTIVE' then
    return new;
  end if;

  select * into strict limits from iam.current_authorization_policy();
  perform 1 from family.family where id = new.family_id for update;
  perform 1 from iam.profile where user_id = new.user_id for update;

  select count(*) into current_count
  from family.family_member fm
  where fm.user_id = new.user_id
    and fm.status = 'ACTIVE'
    and fm.id <> new.id;
  if current_count >= limits.max_memberships_per_account then
    raise exception using errcode = '23514', message = 'FAMILY_MEMBER_LIMIT';
  end if;

  if new.role = 'CAREGIVER' then
    select count(*) into current_count
    from family.family_member fm
    where fm.family_id = new.family_id
      and fm.status = 'ACTIVE'
      and fm.role = 'CAREGIVER'
      and fm.id <> new.id;
    if current_count >= limits.max_caregivers_per_household then
      raise exception using errcode = '23514', message = 'FAMILY_MEMBER_LIMIT';
    end if;
  end if;
  return new;
end
$$;
create trigger trg_family_member_limits
  before insert or update of family_id, user_id, role, status
  on family.family_member
  for each row execute function family.enforce_membership_limits();

create or replace function family.assert_active_owner_membership()
returns trigger
language plpgsql
security definer
set search_path = family, pg_catalog
as $$
declare
  target_family_id uuid;
  target_owner_id uuid;
begin
  if tg_table_name = 'family' then
    target_family_id := coalesce(new.id, old.id);
  else
    target_family_id := coalesce(new.family_id, old.family_id);
  end if;
  select f.owner_user_id into target_owner_id
  from family.family f
  where f.id = target_family_id;
  if target_owner_id is null then
    return null;
  end if;
  if not exists (
    select 1
    from family.family_member fm
    where fm.family_id = target_family_id
      and fm.user_id = target_owner_id
      and fm.role = 'ACCOUNT_OWNER'
      and fm.status = 'ACTIVE'
  ) then
    raise exception using errcode = '23514', message = 'FAMILY_LAST_OWNER_REQUIRED';
  end if;
  return null;
end
$$;
create constraint trigger trg_family_owner_membership_from_family
  after insert or update of owner_user_id on family.family
  deferrable initially deferred
  for each row execute function family.assert_active_owner_membership();
create constraint trigger trg_family_owner_membership_from_member
  after insert or update or delete on family.family_member
  deferrable initially deferred
  for each row execute function family.assert_active_owner_membership();

create or replace function family.guard_invite_transition()
returns trigger
language plpgsql
set search_path = family, pg_catalog
as $$
begin
  if new.status = old.status then
    return new;
  end if;
  if old.status <> 'PENDING' or new.status not in ('ACCEPTED', 'DECLINED', 'REVOKED', 'EXPIRED') then
    raise exception using errcode = '23514', message = 'FAMILY_INVITE_ALREADY_USED';
  end if;
  new.terminal_at := coalesce(new.terminal_at, now());
  new.version := old.version + 1;
  return new;
end
$$;
create trigger trg_household_invite_transition
  before update of status on family.household_invite
  for each row execute function family.guard_invite_transition();

create or replace function iam.enforce_device_limits()
returns trigger
language plpgsql
security definer
set search_path = iam, family, pg_catalog
as $$
declare
  limits iam.authorization_policy;
  current_count integer;
  over_limit boolean;
begin
  if new.trust_state <> 'TRUSTED' or (tg_op = 'UPDATE' and old.trust_state = 'TRUSTED') then
    return new;
  end if;
  select * into strict limits from iam.current_authorization_policy();
  perform 1 from iam.profile where user_id = new.user_id for update;

  select count(*) into current_count
  from iam.device_registration d
  where d.user_id = new.user_id
    and d.trust_state = 'TRUSTED'
    and d.id <> new.id;
  if current_count >= limits.max_trusted_devices_per_account then
    raise exception using errcode = '23514', message = 'DEVICE_LIMIT_REACHED';
  end if;

  perform 1
  from family.family f
  where exists (
    select 1 from family.family_member fm
    where fm.family_id = f.id and fm.user_id = new.user_id and fm.status = 'ACTIVE'
  )
  order by f.id
  for update;

  select exists (
    select 1
    from family.family f
    join family.family_member actor_membership
      on actor_membership.family_id = f.id
     and actor_membership.user_id = new.user_id
     and actor_membership.status = 'ACTIVE'
    where (
      select count(distinct d.id)
      from family.family_member fm
      join iam.device_registration d on d.user_id = fm.user_id
      where fm.family_id = f.id
        and fm.status = 'ACTIVE'
        and d.trust_state = 'TRUSTED'
        and d.id <> new.id
    ) >= limits.max_trusted_devices_per_household
  ) into over_limit;
  if over_limit then
    raise exception using errcode = '23514', message = 'DEVICE_LIMIT_REACHED';
  end if;
  return new;
end
$$;
create trigger trg_device_limits
  before insert or update of user_id, trust_state
  on iam.device_registration
  for each row execute function iam.enforce_device_limits();

create or replace function audit.reject_audit_mutation()
returns trigger
language plpgsql
as $$
begin
  raise exception 'AUDIT_APPEND_ONLY';
end
$$;
create trigger trg_audit_log_append_only
  before update or delete on audit.audit_log
  for each row execute function audit.reject_audit_mutation();

create unique index outbox_identity_household_dedupe_idx
  on audit.domain_event_outbox (event_type, aggregate_id, aggregate_version, correlation_id);

comment on table iam.auth_challenge is 'Stores purpose-bound digests only; never raw OTP, passkey proof or email.';
comment on table family.household_invite is 'Stores invitation and recipient digests only; no plaintext invite token.';
comment on table iam.device_registration is 'No precise location, IP ownership claim, camera frame or raw integrity token.';
comment on table iam.adult_session is 'No refresh/access token is stored; session_reference_digest is opaque.';

commit;
