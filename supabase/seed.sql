-- Deterministic local Identity fixture. It is synthetic, uses the reserved
-- example.test domain and contains no raw session token or provider secret.
insert into auth.users (id, aud, role, email, created_at, updated_at)
values (
  '50000000-0000-4000-8000-000000000001',
  'authenticated',
  'authenticated',
  'adult@example.test',
  now(),
  now()
);

insert into iam.profile (user_id, display_name, locale)
values (
  '50000000-0000-4000-8000-000000000001',
  'Synthetic Adult',
  'vi-VN'
);

insert into iam.adult_session (
  id,
  user_id,
  session_reference_digest,
  expires_at,
  authorization_version
) values (
  '51000000-0000-4000-8000-000000000001',
  '50000000-0000-4000-8000-000000000001',
  repeat('a', 64),
  '2099-01-01T00:00:00Z',
  1
);
