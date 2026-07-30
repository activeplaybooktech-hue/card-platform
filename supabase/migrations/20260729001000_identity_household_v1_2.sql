-- Identity & Household additive contract 1.2.0.
-- Apply after 20260722001000_identity_household_invite_scope.sql.
-- Business access remains Core API only; RLS is forced as defense-in-depth.
begin;

set local lock_timeout = '10s';
set local statement_timeout = '120s';

alter table iam.authorization_policy
  add column shared_parent_inactivity_seconds integer not null default 300;
alter table iam.authorization_policy
  add constraint authorization_policy_shared_parent_timeout_check
    check (shared_parent_inactivity_seconds = 300);

alter table iam.adult_session
  add column subject_digest text;
alter table iam.adult_session
  add constraint adult_session_subject_digest_check
    check (subject_digest is null or length(subject_digest) between 32 and 256);

alter table family.household_invite
  add column recipient_hint text;
alter table family.household_invite
  add constraint household_invite_recipient_hint_check
    check (
      recipient_hint is null
      or (
        length(recipient_hint) between 3 and 96
        and recipient_hint !~ '[[:space:]]'
      )
    );
comment on column family.household_invite.recipient_hint is
  'Masked recipient hint only. Raw email/phone is never stored in the Household schema.';

create table iam.account_preference (
  user_id uuid primary key references auth.users(id) on delete cascade,
  text_size text not null default 'STANDARD'
    check (text_size in ('STANDARD', 'LARGE')),
  reduce_motion boolean not null default false,
  captions boolean not null default true,
  language text not null default 'VI'
    check (language in ('VI', 'EN')),
  data_saver boolean not null default true,
  version integer not null default 1 check (version > 0),
  updated_at timestamptz not null default now()
);
comment on table iam.account_preference is
  'Adult-account accessibility and data-use preferences. OS notification permission and analytics consent are not stored here.';

create table iam.security_alert (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  alert_type text not null check (alert_type = 'NEW_DEVICE'),
  channel text not null default 'IN_APP' check (channel = 'IN_APP'),
  device_id uuid references iam.device_registration(id) on delete set null,
  occurred_at timestamptz not null,
  observed_at timestamptz not null default now(),
  seen_at timestamptz,
  status text not null default 'UNREAD'
    check (status in ('UNREAD', 'ACKNOWLEDGED', 'RESOLVED', 'EXPIRED')),
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  check (observed_at >= occurred_at),
  check ((status = 'UNREAD') = (seen_at is null))
);
create index security_alert_user_recent_idx
  on iam.security_alert (user_id, occurred_at desc, id);

create table iam.shared_device_mode (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references family.family(id) on delete cascade,
  device_id uuid not null references iam.device_registration(id) on delete cascade,
  state text not null
    check (state in ('ADULT_READY', 'PARENT_MODE', 'DISABLED', 'REVOKED')),
  configured_by_user_id uuid not null references auth.users(id),
  active_adult_user_id uuid references auth.users(id),
  parent_mode_expires_at timestamptz,
  offline_authorization_digest text,
  offline_authorization_expires_at timestamptz,
  version integer not null default 1 check (version > 0),
  authorization_version bigint not null default 1 check (authorization_version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (device_id),
  check (
    (state = 'PARENT_MODE') =
      (active_adult_user_id is not null and parent_mode_expires_at is not null)
  ),
  check (
    (offline_authorization_digest is null) =
      (offline_authorization_expires_at is null)
  ),
  check (
    offline_authorization_digest is null
    or length(offline_authorization_digest) between 32 and 256
  )
);
create index shared_device_mode_family_idx
  on iam.shared_device_mode (family_id, state, device_id);

alter table iam.account_preference enable row level security;
alter table iam.account_preference force row level security;
alter table iam.security_alert enable row level security;
alter table iam.security_alert force row level security;
alter table iam.shared_device_mode enable row level security;
alter table iam.shared_device_mode force row level security;

grant select, insert, update on iam.account_preference to core_api_identity;
grant select, insert, update on iam.security_alert to core_api_identity;
grant select, insert, update on iam.shared_device_mode to core_api_identity;
grant select (recipient_hint) on family.household_invite to core_api_identity;
grant update (recipient_hint) on family.household_invite to core_api_identity;

create policy core_api_account_preference_v1_2
  on iam.account_preference for all to core_api_identity
  using (true)
  with check (true);

create policy core_api_security_alert_v1_2
  on iam.security_alert for all to core_api_identity
  using (true)
  with check (true);

create policy core_api_shared_device_mode_v1_2
  on iam.shared_device_mode for all to core_api_identity
  using (true)
  with check (true);

commit;
