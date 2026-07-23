-- Local Supabase wiring only. Production login-role membership is provisioned
-- by infrastructure and must never reuse the local postgres account.
begin;

grant core_api_identity to postgres;
grant outbox_publisher to postgres;

commit;
