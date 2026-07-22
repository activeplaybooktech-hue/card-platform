-- RLS baseline. Production operations still go through Core API.
begin;
alter table iam.profile enable row level security;
alter table family.family enable row level security;
alter table family.family_member enable row level security;
alter table family.child_profile enable row level security;
alter table family.play_session enable row level security;
alter table family.play_session_event enable row level security;
alter table commerce.entitlement enable row level security;
alter table support.ticket enable row level security;

create policy profile_self_read on iam.profile for select using (user_id = auth.uid());
create policy profile_self_update on iam.profile for update using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy family_member_read on family.family for select using (
  exists (select 1 from family.family_member fm where fm.family_id = id and fm.user_id = auth.uid() and fm.status='ACTIVE')
);
create policy family_owner_insert on family.family for insert with check (owner_user_id = auth.uid());
create policy family_owner_update on family.family for update using (owner_user_id = auth.uid()) with check (owner_user_id = auth.uid());

create policy family_members_visible on family.family_member for select using (
  exists (select 1 from family.family_member self where self.family_id = family_member.family_id and self.user_id=auth.uid() and self.status='ACTIVE')
);

create policy child_profile_family_read on family.child_profile for select using (
  exists (select 1 from family.family_member fm where fm.family_id = child_profile.family_id and fm.user_id=auth.uid() and fm.status='ACTIVE')
);
create policy child_profile_admin_write on family.child_profile for all using (
  exists (select 1 from family.family_member fm where fm.family_id = child_profile.family_id and fm.user_id=auth.uid() and fm.role in ('ACCOUNT_OWNER','FAMILY_ADMIN') and fm.status='ACTIVE')
) with check (
  exists (select 1 from family.family_member fm where fm.family_id = child_profile.family_id and fm.user_id=auth.uid() and fm.role in ('ACCOUNT_OWNER','FAMILY_ADMIN') and fm.status='ACTIVE')
);

create policy session_family_read on family.play_session for select using (
  exists (select 1 from family.family_member fm where fm.family_id=play_session.family_id and fm.user_id=auth.uid() and fm.status='ACTIVE')
);
create policy session_family_insert on family.play_session for insert with check (
  exists (select 1 from family.family_member fm where fm.family_id=play_session.family_id and fm.user_id=auth.uid() and fm.status='ACTIVE')
);
create policy session_event_family_read on family.play_session_event for select using (
  exists (select 1 from family.play_session ps join family.family_member fm on fm.family_id=ps.family_id where ps.id=play_session_event.play_session_id and fm.user_id=auth.uid() and fm.status='ACTIVE')
);

create policy entitlement_self_read on commerce.entitlement for select using (account_user_id=auth.uid());
create policy ticket_self_read on support.ticket for select using (requester_user_id=auth.uid());
create policy ticket_self_insert on support.ticket for insert with check (requester_user_id=auth.uid());

-- No client policies are created for knowledge/content/media/physical/factory/release/audit.
-- Those schemas are backend-only through dedicated service identities.
commit;
