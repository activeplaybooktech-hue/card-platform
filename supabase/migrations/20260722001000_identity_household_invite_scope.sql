-- BE-003 additive storage for explicit invitation child scope.
-- Apply after 005_identity_household_rls.sql. Core API remains the only writer.
begin;

set local lock_timeout = '10s';
set local statement_timeout = '120s';

create unique index household_invite_id_family_uidx
  on family.household_invite (id, family_id);
create unique index child_profile_id_family_uidx
  on family.child_profile (id, family_id);

create table family.household_invite_child_scope (
  invite_id uuid not null,
  family_id uuid not null,
  child_profile_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (invite_id, child_profile_id),
  foreign key (invite_id, family_id)
    references family.household_invite (id, family_id) on delete cascade,
  foreign key (child_profile_id, family_id)
    references family.child_profile (id, family_id) on delete cascade
);

comment on table family.household_invite_child_scope is
  'Explicit dependent-profile scope requested by an adult invitation; contains no child authentication data.';

alter table family.household_invite_child_scope enable row level security;
alter table family.household_invite_child_scope force row level security;

grant select, insert, update, delete on family.household_invite_child_scope
  to core_api_identity;
create policy core_api_invite_child_scope_all_v1_1
  on family.household_invite_child_scope for all
  to core_api_identity using (true) with check (true);

revoke all privileges on family.household_invite_child_scope
  from anon, authenticated;

commit;
