-- Production Implementation Pack 8.0
-- PostgreSQL/Supabase baseline. Review before applying to any environment.
begin;

create extension if not exists pgcrypto;
create extension if not exists citext;
create extension if not exists pg_trgm;
create extension if not exists ltree;
create extension if not exists vector;

create schema if not exists iam;
create schema if not exists family;
create schema if not exists taxonomy;
create schema if not exists knowledge;
create schema if not exists content;
create schema if not exists media;
create schema if not exists physical;
create schema if not exists commerce;
create schema if not exists factory;
create schema if not exists release;
create schema if not exists audit;
create schema if not exists support;

create type content.lifecycle_status as enum ('DRAFT','REVIEW_REQUIRED','APPROVED','STAGING','RELEASED','SUSPENDED','RETIRED');
create type content.age_band as enum ('0_5_MONTHS','6_11_MONTHS','12_17_MONTHS','18_23_MONTHS','24_35_MONTHS','36_47_MONTHS','48_59_MONTHS');
create type knowledge.truth_scope as enum ('DEFINITIONAL','TYPICAL','POSSIBLE','CONDITIONAL','CONTEXTUAL','IMAGINARY','NOT_APPLICABLE');
create type factory.review_decision as enum ('APPROVE','REJECT','REQUEST_REVISION','SUSPEND');
create type commerce.entitlement_status as enum ('PENDING','ACTIVE','SUSPENDED','EXPIRED','REFUNDED','REVOKED');

create table iam.profile (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  locale text not null default 'vi-VN',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table family.family (
  id uuid primary key default gen_random_uuid(),
  display_name text not null check (length(display_name) between 1 and 120),
  owner_user_id uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table family.family_member (
  family_id uuid not null references family.family(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('ACCOUNT_OWNER','FAMILY_ADMIN','CAREGIVER')),
  status text not null default 'ACTIVE' check (status in ('INVITED','ACTIVE','SUSPENDED','REMOVED')),
  joined_at timestamptz,
  created_at timestamptz not null default now(),
  primary key (family_id,user_id)
);

create table family.child_profile (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references family.family(id) on delete cascade,
  nickname text check (nickname is null or length(nickname) <= 80),
  age_band content.age_band not null,
  language_mode text not null default 'VI' check (language_mode in ('VI','BRIDGE_VI_EN','EN')),
  preferences jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  archived_at timestamptz
);
comment on table family.child_profile is 'Dependent profile; never an authentication account. No exact birth date, photo, voice, school or precise location in baseline.';

create table taxonomy.topic (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  name_vi text not null,
  name_en text,
  path ltree,
  status content.lifecycle_status not null default 'DRAFT',
  version text not null default '0.1.0',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table knowledge.evidence_source (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  title text not null,
  source_url text,
  source_type text not null check (source_type in ('PRIMARY_RESEARCH','SYSTEMATIC_REVIEW','OFFICIAL_GUIDANCE','LAW','STANDARD','OFFICIAL_TECH_DOC','INTERNAL_RESEARCH')),
  publication_date date,
  retrieved_at timestamptz,
  notes text,
  checksum text,
  created_at timestamptz not null default now()
);

create table knowledge.concept (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  concept_type text not null check (concept_type in ('ENTITY','ACTION','ATTRIBUTE','STATE','RELATION','EVENT','PROCESS','SEQUENCE','SOCIAL_SITUATION','STORY','SYMBOL','IMAGINATION')),
  current_version_id uuid,
  created_at timestamptz not null default now()
);

create table knowledge.concept_version (
  id uuid primary key default gen_random_uuid(),
  concept_id uuid not null references knowledge.concept(id) on delete restrict,
  semantic_version text not null,
  status content.lifecycle_status not null default 'DRAFT',
  name_vi text not null,
  name_en text not null,
  regional_variants jsonb not null default '[]'::jsonb,
  truth_scope knowledge.truth_scope not null,
  age_bands content.age_band[] not null,
  development_domains text[] not null,
  summary_vi text,
  evidence_ids uuid[] not null default '{}',
  safety_tags text[] not null default '{}',
  payload_hash text,
  created_by text not null,
  created_at timestamptz not null default now(),
  approved_by text,
  approved_at timestamptz,
  unique(concept_id,semantic_version),
  check (status <> 'RELEASED' or (approved_by is not null and approved_at is not null))
);
alter table knowledge.concept add constraint concept_current_version_fk foreign key (current_version_id) references knowledge.concept_version(id) deferrable initially deferred;

create table knowledge.predicate (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  label_vi text not null,
  label_en text not null,
  inverse_predicate_id uuid references knowledge.predicate(id),
  allowed_subject_types text[] not null default '{}',
  allowed_object_types text[] not null default '{}'
);

create table knowledge.relation (
  id uuid primary key default gen_random_uuid(),
  subject_concept_id uuid not null references knowledge.concept(id),
  predicate_id uuid not null references knowledge.predicate(id),
  object_concept_id uuid not null references knowledge.concept(id),
  truth_scope knowledge.truth_scope not null,
  min_age_months integer not null default 0 check (min_age_months between 0 and 71),
  max_age_months integer not null default 59 check (max_age_months between min_age_months and 71),
  reality_mode text not null check (reality_mode in ('FACT','IMAGINATION','BOTH')),
  safety_level text not null default 'NORMAL' check (safety_level in ('NORMAL','CAUTION','BLOCKED')),
  evidence_status text not null default 'UNVERIFIED' check (evidence_status in ('UNVERIFIED','REVIEWED','APPROVED')),
  status content.lifecycle_status not null default 'DRAFT',
  version integer not null default 1,
  created_at timestamptz not null default now(),
  unique(subject_concept_id,predicate_id,object_concept_id,reality_mode,version)
);
create index relation_subject_idx on knowledge.relation(subject_concept_id,predicate_id) where status in ('APPROVED','RELEASED');
create index relation_object_idx on knowledge.relation(object_concept_id,predicate_id) where status in ('APPROVED','RELEASED');

create table content.card_master (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  concept_id uuid not null references knowledge.concept(id),
  current_version_id uuid,
  created_at timestamptz not null default now()
);

create table content.card_master_version (
  id uuid primary key default gen_random_uuid(),
  card_master_id uuid not null references content.card_master(id),
  semantic_version text not null,
  status content.lifecycle_status not null default 'DRAFT',
  payload jsonb not null,
  payload_hash text not null,
  created_by text not null,
  created_at timestamptz not null default now(),
  approved_by text,
  approved_at timestamptz,
  unique(card_master_id,semantic_version),
  check (status not in ('APPROVED','STAGING','RELEASED') or approved_by is not null)
);
alter table content.card_master add constraint card_master_current_version_fk foreign key(current_version_id) references content.card_master_version(id) deferrable initially deferred;

create table content.visual_brief (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null,
  card_master_id uuid not null references content.card_master(id),
  semantic_version text not null,
  status content.lifecycle_status not null default 'DRAFT',
  payload jsonb not null,
  payload_hash text not null,
  created_by text not null,
  created_at timestamptz not null default now(),
  approved_by text,
  approved_at timestamptz,
  unique(stable_code,semantic_version)
);

create table media.asset (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null,
  asset_type text not null check (asset_type in ('IMAGE_CANDIDATE','VISUAL_MASTER','VIDEO_CANDIDATE','DYNAMIC_MASTER','AUDIO_MASTER','DERIVATIVE','PROOF','PREFLIGHT_REPORT','PACK','AUDIT_EVIDENCE')),
  lifecycle_status content.lifecycle_status not null default 'DRAFT',
  storage_uri text not null,
  sha256 text not null check (sha256 ~ '^[a-f0-9]{64}$'),
  media_type text not null,
  size_bytes bigint not null check (size_bytes >= 0),
  width integer,
  height integer,
  duration_ms integer,
  immutable boolean not null default false,
  provenance jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique(stable_code,sha256)
);

create table content.visual_master (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null,
  card_master_id uuid not null references content.card_master(id),
  semantic_version text not null,
  asset_id uuid not null references media.asset(id),
  status content.lifecycle_status not null,
  approved_by text not null,
  approved_at timestamptz not null,
  created_at timestamptz not null default now(),
  unique(stable_code,semantic_version)
);

create table content.motion_spec (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null,
  event_concept_id uuid not null references knowledge.concept(id),
  semantic_version text not null,
  status content.lifecycle_status not null default 'DRAFT',
  delivery_policy text not null check (delivery_policy in ('GENERATIVE_VIDEO','DETERMINISTIC_2D','LOTTIE_MOTION','RIVE_INTERACTIVE','THREE_D_RENDER','STATIC_SEQUENCE')),
  payload jsonb not null,
  payload_hash text not null,
  approved_by text,
  approved_at timestamptz,
  unique(stable_code,semantic_version)
);

create table content.dynamic_episode (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null,
  event_concept_id uuid not null references knowledge.concept(id),
  motion_spec_id uuid not null references content.motion_spec(id),
  semantic_version text not null,
  status content.lifecycle_status not null default 'DRAFT',
  delivery text not null check (delivery in ('VIDEO','LOTTIE','RIVE','THREE_D','STATIC_SEQUENCE')),
  master_asset_id uuid not null references media.asset(id),
  language_assets jsonb not null,
  handoff_payload jsonb not null,
  age_bands content.age_band[] not null,
  no_autoplay boolean not null default true check (no_autoplay),
  approved_by text,
  approved_at timestamptz,
  unique(stable_code,semantic_version)
);

create table physical.physical_card (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  card_master_id uuid not null references content.card_master(id),
  created_at timestamptz not null default now()
);

create table physical.physical_edition (
  id uuid primary key default gen_random_uuid(),
  physical_card_id uuid not null references physical.physical_card(id),
  semantic_version text not null,
  status text not null check (status in ('DESIGN','PREFLIGHTED','PROOFED','TESTED','APPROVED_FOR_PRODUCTION','IN_PRODUCTION','RELEASED','SUSPENDED','RECALLED','RETIRED')),
  public_identifier_type text not null check (public_identifier_type in ('QR','DATA_MATRIX')),
  public_identifier_value text not null unique,
  material_spec_id text not null,
  manufacturing_spec jsonb not null,
  front_asset_id uuid references media.asset(id),
  back_asset_id uuid references media.asset(id),
  proof_asset_id uuid references media.asset(id),
  min_digital_release text not null,
  max_digital_release_exclusive text not null,
  approved_by text,
  approved_at timestamptz,
  unique(physical_card_id,semantic_version)
);

create table physical.pack (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  name_vi text not null,
  status content.lifecycle_status not null default 'DRAFT',
  core_digital_resource_id text not null,
  created_at timestamptz not null default now()
);

create table physical.pack_component (
  pack_id uuid not null references physical.pack(id) on delete cascade,
  physical_edition_id uuid not null references physical.physical_edition(id),
  quantity integer not null default 1 check (quantity > 0),
  primary key(pack_id,physical_edition_id)
);

create table physical.activation_code (
  id uuid primary key default gen_random_uuid(),
  pack_id uuid not null references physical.pack(id),
  code_hash text not null unique,
  status text not null default 'UNUSED' check (status in ('UNUSED','ACTIVATED','REVOKED','EXPIRED')),
  expires_at timestamptz,
  activated_at timestamptz,
  activated_by_account_id uuid,
  created_at timestamptz not null default now()
);

create table physical.twin_manifest (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null,
  card_master_id uuid not null references content.card_master(id),
  semantic_version text not null,
  visual_master_id uuid not null references content.visual_master(id),
  compatibility_status text not null check (compatibility_status in ('COMPATIBLE','COMPATIBLE_WITH_NOTICE','BREAKING_NEW_EDITION_REQUIRED')),
  payload jsonb not null,
  validation_report_asset_id uuid references media.asset(id),
  validated_by text not null,
  validated_at timestamptz not null,
  unique(stable_code,semantic_version)
);

create table commerce.product (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  product_type text not null check (product_type in ('DIGITAL_DECK','PHYSICAL_PACK','COMBO','SUBSCRIPTION','SCHOOL_LICENSE')),
  name_vi text not null,
  status text not null default 'DRAFT' check (status in ('DRAFT','ACTIVE','SUSPENDED','RETIRED')),
  currency char(3) not null default 'VND',
  price_minor bigint not null check (price_minor >= 0),
  entitlement_template jsonb not null,
  created_at timestamptz not null default now()
);

create table commerce.order_header (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  buyer_user_id uuid not null references auth.users(id),
  status text not null check (status in ('PENDING_PAYMENT','PAID','FULFILLING','FULFILLED','CANCELLED','REFUND_PENDING','REFUNDED','FAILED')),
  currency char(3) not null default 'VND',
  total_minor bigint not null check(total_minor >= 0),
  payment_provider text,
  payment_reference text,
  created_at timestamptz not null default now(),
  paid_at timestamptz
);

create table commerce.order_item (
  order_id uuid not null references commerce.order_header(id) on delete cascade,
  product_id uuid not null references commerce.product(id),
  quantity integer not null check(quantity > 0),
  unit_price_minor bigint not null check(unit_price_minor >= 0),
  primary key(order_id,product_id)
);

create table commerce.entitlement (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  account_user_id uuid not null references auth.users(id),
  entitlement_type text not null check (entitlement_type in ('OWNED_DIGITAL_CORE','OWNED_PHYSICAL_TWIN','SUBSCRIPTION_LIBRARY','TRIAL_ACCESS','SCHOOL_LICENSE','CAREGIVER_SHARED_ACCESS')),
  resource_id text not null,
  status commerce.entitlement_status not null default 'PENDING',
  source text not null check (source in ('PURCHASE','PACK_ACTIVATION','SUBSCRIPTION','GIFT','SCHOOL_ASSIGNMENT','ADMIN_ADJUSTMENT')),
  source_reference text,
  granted_at timestamptz not null default now(),
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  unique(account_user_id,entitlement_type,resource_id,source_reference)
);

create table factory.generation_job (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  job_type text not null check (job_type in ('IMAGE','VIDEO','AUDIO','DERIVATIVE','PREPRESS')),
  subject_id text not null,
  status text not null check (status in ('CREATED','QUEUED','SUBMITTED','GENERATING','DOWNLOADING','AUTOMATED_QA','HUMAN_REVIEW','APPROVED','REJECTED','FAILED','CANCELLED','BUDGET_BLOCKED')),
  provider_policy text not null,
  model_alias text,
  candidate_count integer not null check(candidate_count between 1 and 12),
  budget_limit_usd numeric(12,4) not null check(budget_limit_usd >= 0),
  estimated_cost_usd numeric(12,4) not null default 0,
  actual_cost_usd numeric(12,4) not null default 0,
  idempotency_key text not null unique,
  correlation_id uuid not null,
  payload jsonb not null,
  created_by text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table factory.generation_candidate (
  id uuid primary key default gen_random_uuid(),
  generation_job_id uuid not null references factory.generation_job(id) on delete cascade,
  asset_id uuid not null references media.asset(id),
  sequence_no integer not null,
  qa_status text not null default 'PENDING' check (qa_status in ('PENDING','PASSED','FAILED','NEEDS_REVIEW')),
  aggregate_score numeric(5,2),
  created_at timestamptz not null default now(),
  unique(generation_job_id,sequence_no)
);

create table factory.qa_result (
  id uuid primary key default gen_random_uuid(),
  subject_type text not null,
  subject_id uuid not null,
  suite_code text not null,
  suite_version text not null,
  status text not null check (status in ('PASSED','FAILED','WARNING')),
  score numeric(8,4),
  findings jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create table factory.human_review (
  id uuid primary key default gen_random_uuid(),
  subject_type text not null,
  subject_id uuid not null,
  decision factory.review_decision not null,
  reviewer_user_id uuid references auth.users(id),
  reviewer_role text not null,
  notes text,
  reason_codes text[] not null default '{}',
  expected_version integer not null check(expected_version > 0),
  decided_at timestamptz not null default now()
);

create table release.release_manifest (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null,
  semantic_version text not null,
  status text not null check(status in ('DRAFT','REVIEW_REQUIRED','APPROVED','PUBLISHING','PUBLISHED','ROLLED_BACK','SUSPENDED')),
  payload jsonb not null,
  payload_hash text not null,
  approved_by text,
  approved_at timestamptz,
  published_at timestamptz,
  rollback_target_release_id uuid references release.release_manifest(id),
  unique(stable_code,semantic_version)
);

create table audit.domain_event_outbox (
  id uuid primary key default gen_random_uuid(),
  event_type text not null,
  event_version integer not null default 1,
  aggregate_id text not null,
  aggregate_version integer not null,
  actor jsonb not null,
  correlation_id uuid not null,
  causation_id uuid,
  payload jsonb not null,
  occurred_at timestamptz not null default now(),
  published_at timestamptz,
  publish_attempts integer not null default 0
);
create index outbox_unpublished_idx on audit.domain_event_outbox(occurred_at) where published_at is null;

create table audit.audit_log (
  id bigint generated always as identity primary key,
  occurred_at timestamptz not null default now(),
  actor_type text not null,
  actor_id text not null,
  action text not null,
  resource_type text not null,
  resource_id text not null,
  correlation_id uuid,
  before_hash text,
  after_hash text,
  metadata jsonb not null default '{}'::jsonb
);

create table support.ticket (
  id uuid primary key default gen_random_uuid(),
  stable_code text not null unique,
  requester_user_id uuid not null references auth.users(id),
  category text not null check(category in ('TECHNICAL','CONTENT','PHYSICAL_DAMAGE','REPLACEMENT','REFUND','PRIVACY','SAFETY')),
  status text not null default 'OPEN' check(status in ('OPEN','TRIAGED','IN_PROGRESS','WAITING_CUSTOMER','RESOLVED','CLOSED')),
  severity text not null default 'NORMAL' check(severity in ('NORMAL','HIGH','CRITICAL')),
  subject_id text,
  description text not null,
  assigned_role text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Runtime session data deliberately descriptive, not diagnostic.
create table family.play_session (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references family.family(id) on delete cascade,
  child_profile_id uuid references family.child_profile(id) on delete set null,
  session_plan jsonb not null,
  state text not null,
  release_id uuid references release.release_manifest(id),
  started_at timestamptz not null default now(),
  completed_at timestamptz
);

create table family.play_session_event (
  id uuid primary key default gen_random_uuid(),
  play_session_id uuid not null references family.play_session(id) on delete cascade,
  event_type text not null,
  source text not null check(source in ('FAMILY_APP','CORE_API','CAREGIVER')),
  payload jsonb not null default '{}'::jsonb,
  occurred_at timestamptz not null default now()
);
create index play_session_event_idx on family.play_session_event(play_session_id,occurred_at);

-- Append-only protection for released masters/assets via trigger.
create or replace function audit.reject_update_when_released() returns trigger language plpgsql as $$
begin
  if old.status::text = 'RELEASED' then
    raise exception 'Released records are immutable; create a new version';
  end if;
  return new;
end $$;
create trigger trg_card_master_version_immutable before update or delete on content.card_master_version for each row execute function audit.reject_update_when_released();
create trigger trg_dynamic_episode_immutable before update or delete on content.dynamic_episode for each row execute function audit.reject_update_when_released();

commit;
