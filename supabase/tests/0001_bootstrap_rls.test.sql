begin;

select plan(5);

select has_schema('app_private', 'private technical schema exists');
select has_table('public', 'bootstrap_rls_probe', 'technical RLS probe exists');
select is(
  (select relrowsecurity from pg_class where oid = 'public.bootstrap_rls_probe'::regclass),
  true,
  'RLS is active'
);
select results_eq(
  $$select policyname from pg_policies where schemaname = 'public' and tablename = 'bootstrap_rls_probe' order by policyname$$,
  $$values ('bootstrap_no_client_access'::name)$$,
  'deny-all policy is the only policy'
);
select is_empty(
  'select * from public.bootstrap_rls_probe',
  'technical probe contains no seeded data'
);

select * from finish();
rollback;
