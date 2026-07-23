-- Pre-traffic rollback only. After invitation scope data exists, forward-fix.
begin;

do $$
begin
  if current_setting('app.pre_traffic_confirmed', true) is distinct from 'true'
     or nullif(current_setting('app.rollback_ticket', true), '') is null then
    raise exception 'PRE_TRAFFIC_CONFIRMATION_AND_ROLLBACK_TICKET_REQUIRED';
  end if;
  if exists (select 1 from family.household_invite_child_scope) then
    raise exception 'FORWARD_FIX_REQUIRED: household invitation scope data exists';
  end if;
end
$$;

drop table family.household_invite_child_scope;
drop index family.child_profile_id_family_uidx;
drop index family.household_invite_id_family_uidx;

commit;
