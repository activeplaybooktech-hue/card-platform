// DO NOT EDIT MANUALLY. Generated from contracts/schemas/**/*.json by tools/scripts/generate.mjs.

// Source: contracts/schemas/card-master.schema.json
export interface CardMaster {
card_master_id: string
stable_code: string
type: ("ENTITY" | "ACTION" | "ATTRIBUTE" | "STATE" | "RELATION" | "EVENT" | "PROCESS" | "SEQUENCE" | "SOCIAL_SITUATION" | "STORY" | "SYMBOL" | "IMAGINATION")
version: string
status: ("DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "STAGING" | "RELEASED" | "SUSPENDED" | "RETIRED")
names: {
vi: string
en: string
regional_variants?: string[]
}
/**
 * @minItems 1
 */
age_bands: [("0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS"), ...(("0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS"))[]]
/**
 * @minItems 1
 */
development_domains: [("PHYSICAL" | "COGNITIVE" | "LANGUAGE_COMMUNICATION" | "SOCIAL_EMOTIONAL" | "AESTHETIC_CREATIVE"), ...(("PHYSICAL" | "COGNITIVE" | "LANGUAGE_COMMUNICATION" | "SOCIAL_EMOTIONAL" | "AESTHETIC_CREATIVE"))[]]
topic_codes?: string[]
truth_scope: ("DEFINITIONAL" | "TYPICAL" | "POSSIBLE" | "CONDITIONAL" | "CONTEXTUAL" | "IMAGINARY" | "NOT_APPLICABLE")
content_summary_vi?: string
caregiver_principles?: string[]
safety_tags?: string[]
evidence_ids?: string[]
created_at: string
created_by?: string
approved_at?: (string | null)
approved_by?: (string | null)
payload_hash?: string
}

// Source: contracts/schemas/content-pack-manifest.schema.json
export interface OfflineContentPackManifest {
pack_id: string
release_id: string
version: string
min_app_version: string
generated_at: string
/**
 * @minItems 1
 */
files: [{
path: string
sha256: string
size_bytes: number
media_type: string
}, ...({
path: string
sha256: string
size_bytes: number
media_type: string
})[]]
signature: {
algorithm: "ED25519"
key_id: string
value: string
}
}

// Source: contracts/schemas/dynamic-episode.schema.json
export interface DynamicEpisode {
episode_id: string
event_id: string
version: string
status: ("DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "STAGING" | "RELEASED" | "SUSPENDED" | "RETIRED")
delivery: ("VIDEO" | "LOTTIE" | "RIVE" | "THREE_D" | "STATIC_SEQUENCE")
asset_id: string
/**
 * @minItems 1
 */
language_assets: [{
language: ("vi" | "en")
text: string
audio_asset_id: string
}, ...({
language: ("vi" | "en")
text: string
audio_asset_id: string
})[]]
handoff: {
caregiver_prompt_vi: string
caregiver_prompt_en?: string
real_world_activity_id: string
screen_state: ("STATIC_FRAME" | "DIMMED" | "AUDIO_ONLY")
}
/**
 * @minItems 1
 */
age_bands: [("0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS"), ...(("0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS"))[]]
no_autoplay: true
checksum?: string
release_id?: (string | null)
}

// Source: contracts/schemas/entitlement.schema.json
export interface Entitlement {
entitlement_id: string
account_id: string
entitlement_type: ("OWNED_DIGITAL_CORE" | "OWNED_PHYSICAL_TWIN" | "SUBSCRIPTION_LIBRARY" | "TRIAL_ACCESS" | "SCHOOL_LICENSE" | "CAREGIVER_SHARED_ACCESS")
resource_id: string
status: ("PENDING" | "ACTIVE" | "SUSPENDED" | "EXPIRED" | "REFUNDED" | "REVOKED")
granted_at: string
expires_at?: (string | null)
source: ("PURCHASE" | "PACK_ACTIVATION" | "SUBSCRIPTION" | "GIFT" | "SCHOOL_ASSIGNMENT" | "ADMIN_ADJUSTMENT")
source_reference?: string
}

// Source: contracts/schemas/events/AccountPreferencesChanged.payload.schema.json
export interface AccountPreferencesChangedPayload {
account_id: string
changed_fields: ("TEXT_SIZE" | "REDUCE_MOTION" | "CAPTIONS" | "LANGUAGE" | "DATA_SAVER")[]
version: number
}

// Source: contracts/schemas/events/AuthenticationFactorChanged.payload.schema.json
export interface AuthenticationFactorChanged {
account_id: string
change_type: ("ENROLLED" | "REMOVED" | "ROTATED")
factor_type: ("PASSKEY" | "EMAIL_OTP")
factor_reference?: string
authorization_version: number
}

// Source: contracts/schemas/events/CardCombinationResolved.payload.schema.json
export interface CardCombinationResolved {
session_id: string
/**
 * @minItems 1
 */
concept_ids: [string, ...(string)[]]
resolution_type: ("FACTUAL" | "CONTEXTUAL" | "IMAGINARY" | "UNRESOLVED" | "SAFETY_BLOCKED")
episode_id: (string | null)
}

// Source: contracts/schemas/events/CardMasterApproved.payload.schema.json
export interface CardMasterApproved {
card_master_id: string
version: string
approved_by: string
}

// Source: contracts/schemas/events/ChildProfileChanged.payload.schema.json
export interface ChildProfileChanged {
family_id: string
child_profile_id: string
change_type: ("CREATED" | "UPDATED" | "ARCHIVED")
version: number
}

// Source: contracts/schemas/events/ContentRolledBack.payload.schema.json
export interface ContentRolledBack {
release_id: string
rollback_target_release_id: string
reason: string
}

// Source: contracts/schemas/events/DeviceTrustChanged.payload.schema.json
export interface DeviceTrustChanged {
account_id: string
device_id: string
state: ("UNTRUSTED" | "TRUST_PENDING" | "TRUSTED" | "REVOKED")
version: number
authorization_version: number
reason_code?: string
}

// Source: contracts/schemas/events/domain-event-envelope.schema.json
export interface DomainEventEnvelope {
event_id: string
event_type: string
event_version: number
aggregate_id: string
aggregate_version: number
occurred_at: string
actor: {
type: ("USER" | "OPERATOR" | "SERVICE" | "AGENT")
id: string
}
correlation_id: string
causation_id?: (string | null)
payload: {
[k: string]: unknown
}
}

// Source: contracts/schemas/events/DynamicEpisodeApproved.payload.schema.json
export interface DynamicEpisodeApproved {
episode_id: string
event_id: string
version: string
approved_by: string
}

// Source: contracts/schemas/events/HouseholdChanged.payload.schema.json
export interface HouseholdChanged {
family_id: string
change_type: ("CREATED" | "UPDATED" | "OWNER_TRANSFERRED")
version: number
authorization_version: number
previous_owner_id?: string
new_owner_id?: string
}

// Source: contracts/schemas/events/HouseholdInviteChanged.payload.schema.json
export interface HouseholdInviteChanged {
family_id: string
invite_id: string
state: ("PENDING" | "ACCEPTED" | "DECLINED" | "REVOKED" | "EXPIRED")
version: number
membership_id?: string
}

// Source: contracts/schemas/events/IdentityAccountChanged.payload.schema.json
export interface IdentityAccountChanged {
account_id: string
change_type: ("CREATED" | "STATUS_CHANGED")
account_status?: ("ACTIVE" | "SUSPENDED" | "CLOSED")
authorization_version: number
}

// Source: contracts/schemas/events/MembershipChanged.payload.schema.json
export interface MembershipChanged {
family_id: string
membership_id: string
change_type: ("ACTIVATED" | "ROLE_CHANGED" | "SCOPE_CHANGED" | "REVOKED")
role: ("ACCOUNT_OWNER" | "FAMILY_ADMIN" | "CAREGIVER")
version: number
authorization_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/ChargebackReviewRequired.payload.schema.json
export interface ChargebackReviewRequiredPayloadV12 {
event_id: string
occurred_at: string
case_ref: string
source_ref: string
reason_category: string
risk_tier: string
state: string
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/EffectiveEntitlementChanged.payload.schema.json
export interface EffectiveEntitlementChangedPayloadV12 {
event_id: string
occurred_at: string
subject_scope_ref: string
source_categories: string[]
availability: ("ALLOW" | "DENY" | "REVALIDATION_REQUIRED")
effective_until: string
projection_version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/GiftClaimed.payload.schema.json
export interface GiftClaimedPayloadV12 {
event_id: string
occurred_at: string
gift_ref: string
ownership_ref: string
recipient_ref: string
claimed_at: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/GiftPrepared.payload.schema.json
export interface GiftPreparedPayloadV12 {
event_id: string
occurred_at: string
gift_ref: string
source_ref: string
recipient_binding_type: string
expires_at: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/GiftStateChanged.payload.schema.json
export interface GiftStateChangedPayloadV12 {
event_id: string
occurred_at: string
gift_ref: string
from_state: string
to_state: string
reason_category: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/HouseholdAccessGranted.payload.schema.json
export interface HouseholdAccessGrantedPayloadV12 {
event_id: string
occurred_at: string
grant_ref: string
ownership_ref: string
household_ref: string
scope_ref: string
state: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/HouseholdAccessGrantStateChanged.payload.schema.json
export interface HouseholdAccessGrantStateChangedPayloadV12 {
event_id: string
occurred_at: string
grant_ref: string
ownership_ref: string
from_state: string
to_state: string
scope_digest: string
reason_category: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/HouseholdAccessRevoked.payload.schema.json
export interface HouseholdAccessRevokedPayloadV12 {
event_id: string
occurred_at: string
grant_ref: string
ownership_ref: string
scope_ref: string
revoked_at: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/MandatoryRemedyAdjustmentRecorded.payload.schema.json
export interface MandatoryRemedyAdjustmentRecordedPayloadV12 {
event_id: string
occurred_at: string
adjustment_ref: string
source_type: string
affected_source_ref: string
effect_category: string
state: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OfflineLicenseIssued.payload.schema.json
export interface OfflineLicenseIssuedPayloadV12 {
event_id: string
occurred_at: string
license_ref: string
lineage_ref: string
device_ref: string
scope_digest: string
issued_at: string
expires_at: string
policy_version: number
revocation_version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OfflineLicenseReplaced.payload.schema.json
export interface OfflineLicenseReplacedPayloadV12 {
event_id: string
occurred_at: string
old_license_ref: string
new_license_ref: string
lineage_ref: string
expires_at: string
policy_version: number
revocation_version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OfflineLicenseRevoked.payload.schema.json
export interface OfflineLicenseRevokedPayloadV12 {
event_id: string
occurred_at: string
license_ref: string
lineage_ref: string
reason_category: string
revoked_at: string
revocation_version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OfflineLicenseStateChanged.payload.schema.json
export interface OfflineLicenseStateChangedPayloadV12 {
event_id: string
occurred_at: string
license_ref: string
lineage_ref: string
from_state: string
to_state: string
reason_category: string
expires_at: string
revocation_version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OwnershipRightCreated.payload.schema.json
export interface OwnershipRightCreatedPayloadV12 {
event_id: string
occurred_at: string
ownership_ref: string
owner_person_ref: string
source_type: string
source_ref: string
state: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OwnershipRightStateChanged.payload.schema.json
export interface OwnershipRightStateChangedPayloadV12 {
event_id: string
occurred_at: string
ownership_ref: string
from_state: string
to_state: string
reason_category: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OwnershipTransferAccepted.payload.schema.json
export interface OwnershipTransferAcceptedPayloadV12 {
event_id: string
occurred_at: string
transfer_ref: string
ownership_ref: string
recipient_ref: string
accepted_at: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OwnershipTransferred.payload.schema.json
export interface OwnershipTransferredPayloadV12 {
event_id: string
occurred_at: string
transfer_ref: string
ownership_ref: string
prior_owner_ref: string
new_owner_ref: string
completed_at: string
ownership_version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OwnershipTransferRequested.payload.schema.json
export interface OwnershipTransferRequestedPayloadV12 {
event_id: string
occurred_at: string
transfer_ref: string
ownership_ref: string
owner_ref: string
recipient_ref: string
expires_at: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/OwnershipTransferStateChanged.payload.schema.json
export interface OwnershipTransferStateChangedPayloadV12 {
event_id: string
occurred_at: string
transfer_ref: string
ownership_ref: string
from_state: string
to_state: string
reason_category: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/PackActivated.payload.schema.json
export interface PackActivatedPayloadV12 {
event_id: string
occurred_at: string
pack_ref: string
ownership_ref: string
actor_ref: string
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/PackActivationCredentialStateChanged.payload.schema.json
export interface PackActivationCredentialStateChangedPayloadV12 {
event_id: string
occurred_at: string
credential_ref: string
pack_ref: string
from_state: string
to_state: string
reason_category: string
key_version: number
consumed_outcome_ref: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/PackClaimDisputeStateChanged.payload.schema.json
export interface PackClaimDisputeStateChangedPayloadV12 {
event_id: string
occurred_at: string
case_ref: string
requester_ref: string
from_state: string
to_state: string
reason_category: string
evidence_count: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/RecallActivated.payload.schema.json
export interface RecallActivatedPayloadV12 {
event_id: string
occurred_at: string
recall_ref: string
scope_digest: string
severity: string
effective_at: string
recall_version: number
approval_ref: string
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/RecallSuperseded.payload.schema.json
export interface RecallSupersededPayloadV12 {
event_id: string
occurred_at: string
recall_ref: string
prior_version: number
new_version: number
effective_at: string
approval_ref: string
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/SubscriptionActivated.payload.schema.json
export interface SubscriptionActivatedPayloadV12 {
event_id: string
occurred_at: string
subscription_ref: string
person_ref: string
period_start: string
period_end: string
source_version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/SubscriptionStateChanged.payload.schema.json
export interface SubscriptionStateChangedPayloadV12 {
event_id: string
occurred_at: string
subscription_ref: string
from_state: string
to_state: string
effective_at: string
reason_category: string
source_version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/SupportAdjustmentApplied.payload.schema.json
export interface SupportAdjustmentAppliedPayloadV12 {
event_id: string
occurred_at: string
adjustment_ref: string
case_ref: string
domain_outcome_ref: string
action_category: string
applied_at: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/SupportAdjustmentApproved.payload.schema.json
export interface SupportAdjustmentApprovedPayloadV12 {
event_id: string
occurred_at: string
adjustment_ref: string
case_ref: string
approver_ref: string
approval_ref: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/SupportAdjustmentProposed.payload.schema.json
export interface SupportAdjustmentProposedPayloadV12 {
event_id: string
occurred_at: string
adjustment_ref: string
case_ref: string
action_category: string
resource_ref: string
proposer_ref: string
expires_at: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/SupportAdjustmentRejected.payload.schema.json
export interface SupportAdjustmentRejectedPayloadV12 {
event_id: string
occurred_at: string
adjustment_ref: string
case_ref: string
reviewer_ref: string
reason_category: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/ownership-entitlement/1.2/SupportAdjustmentStateChanged.payload.schema.json
export interface SupportAdjustmentStateChangedPayloadV12 {
event_id: string
occurred_at: string
adjustment_ref: string
case_ref: string
from_state: string
to_state: string
reason_category: string
version: number
correlation_id: string
schema_version: number
}

// Source: contracts/schemas/events/PackActivated.payload.schema.json
export interface PackActivated {
pack_id: string
account_id: string
entitlement_id: string
}

// Source: contracts/schemas/events/PhysicalProofApproved.payload.schema.json
export interface PhysicalProofApproved {
physical_card_id: string
edition: string
proof_asset_id: string
approved_by: string
}

// Source: contracts/schemas/events/RecoveryChanged.payload.schema.json
export interface RecoveryChanged {
account_id: string
recovery_id: string
state: ("PENDING" | "VERIFIED" | "RECOVERED" | "REJECTED")
authorization_version: number
reason_code?: string
}

// Source: contracts/schemas/events/ReleasePublished.payload.schema.json
export interface ReleasePublished {
release_id: string
version: string
published_at: string
}

// Source: contracts/schemas/events/SafetyIssueRaised.payload.schema.json
export interface SafetyIssueRaised {
issue_id: string
subject_id: string
severity: ("LOW" | "MEDIUM" | "HIGH" | "CRITICAL")
reported_by: string
}

// Source: contracts/schemas/events/SecurityAlertChanged.payload.schema.json
export interface SecurityAlertChangedPayload {
alert_id: string
alert_type: "NEW_DEVICE"
channel: "IN_APP"
change_type: ("CREATED" | "ACKNOWLEDGED" | "RESOLVED" | "EXPIRED")
version: number
}

// Source: contracts/schemas/events/SessionRevoked.payload.schema.json
export interface SessionRevoked {
account_id: string
session_id: string
device_id?: string
authorization_version: number
reason_code: ("CURRENT_LOGOUT" | "DEVICE_REVOKED" | "REVOKE_ALL" | "MEMBERSHIP_REVOKED" | "RECOVERY_ROTATION" | "SECURITY_ACTION")
}

// Source: contracts/schemas/events/SharedDeviceModeChanged.payload.schema.json
export interface SharedDeviceModeChangedPayload {
family_id: string
device_id: string
from_state: (null | "ADULT_READY" | "PARENT_MODE" | "DISABLED" | "REVOKED")
to_state: ("ADULT_READY" | "PARENT_MODE" | "DISABLED" | "REVOKED")
version: number
authorization_version: number
}

// Source: contracts/schemas/events/TwinParityPassed.payload.schema.json
export interface TwinParityPassed {
twin_manifest_id: string
version: string
validated_by: string
}

// Source: contracts/schemas/events/VisualMasterApproved.payload.schema.json
export interface VisualMasterApproved {
visual_master_id: string
card_master_id: string
version: string
approved_by: string
}

// Source: contracts/schemas/generation-job.schema.json
export interface MediaGenerationJob {
generation_job_id: string
job_type: ("IMAGE" | "VIDEO" | "AUDIO" | "DERIVATIVE" | "PREPRESS")
subject_id: string
status: ("CREATED" | "QUEUED" | "SUBMITTED" | "GENERATING" | "DOWNLOADING" | "AUTOMATED_QA" | "HUMAN_REVIEW" | "APPROVED" | "REJECTED" | "FAILED" | "CANCELLED" | "BUDGET_BLOCKED")
provider_policy: ("PRIMARY_ONLY" | "PRIMARY_WITH_FALLBACK" | "MANUAL_PROVIDER_SELECTION")
candidate_count: number
budget_limit_usd: number
estimated_cost_usd?: number
actual_cost_usd?: number
idempotency_key: string
created_at: string
correlation_id?: string
}

// Source: contracts/schemas/motion-spec.schema.json
export interface MotionSpec {
motion_spec_id: string
event_id: string
version: string
status: ("DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "STAGING" | "RELEASED" | "SUSPENDED" | "RETIRED")
delivery_policy: ("GENERATIVE_VIDEO" | "DETERMINISTIC_2D" | "LOTTIE_MOTION" | "RIVE_INTERACTIVE" | "THREE_D_RENDER" | "STATIC_SEQUENCE")
duration_seconds: number
start_state: {
[k: string]: (string | number | boolean | null)
}
/**
 * @minItems 1
 * @maxItems 12
 */
phases: [{
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]|[{
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}, {
order: number
name: string
observable_cue: string
hold_ms?: number
}]
end_state: {
[k: string]: (string | number | boolean | null)
}
camera: {
movement: string
framing: string
}
/**
 * @minItems 1
 */
forbidden: [string, ...(string)[]]
safety_note_vi?: string
review_required?: true
}

// Source: contracts/schemas/physical-card.schema.json
export interface PhysicalCardEdition {
physical_card_id: string
card_master_id: string
edition: string
status: ("DESIGN" | "PREFLIGHTED" | "PROOFED" | "TESTED" | "APPROVED_FOR_PRODUCTION" | "IN_PRODUCTION" | "RELEASED" | "SUSPENDED" | "RECALLED" | "RETIRED")
public_identifier: {
type: ("QR" | "DATA_MATRIX")
value: string
}
activation_mode: ("PRIVATE_PACK_CODE" | "ACCOUNT_PURCHASE" | "SCHOOL_LICENSE")
artwork: {
front_asset_id: string
back_asset_id: string
proof_asset_id: string
}
manufacturing: {
width_mm: number
height_mm: number
corner_radius_mm: number
bleed_mm: number
material_spec_id: string
}
compatibility: {
min_digital_release: string
max_digital_release_exclusive: string
}
}

// Source: contracts/schemas/release-manifest.schema.json
export interface ReleaseManifest {
release_id: string
version: string
status: ("DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "PUBLISHING" | "PUBLISHED" | "ROLLED_BACK" | "SUSPENDED")
approved_by: string
approved_at: string
published_at: (string | null)
/**
 * @minItems 1
 */
items: [{
item_type: ("CARD_MASTER" | "VISUAL_MASTER" | "DYNAMIC_EPISODE" | "PHYSICAL_EDITION" | "CONTENT_PACK" | "POLICY")
item_id: string
version: string
sha256: string
}, ...({
item_type: ("CARD_MASTER" | "VISUAL_MASTER" | "DYNAMIC_EPISODE" | "PHYSICAL_EDITION" | "CONTENT_PACK" | "POLICY")
item_id: string
version: string
sha256: string
})[]]
rollback_target: (string | null)
legal_gate_passed?: boolean
security_gate_passed?: boolean
content_gate_passed?: boolean
}

// Source: contracts/schemas/review-decision.schema.json
export interface HumanReviewDecision {
review_id: string
subject_type: ("CARD_MASTER" | "VISUAL_CANDIDATE" | "VISUAL_MASTER" | "MOTION_CANDIDATE" | "DYNAMIC_EPISODE" | "PHYSICAL_PROOF" | "TWIN_MANIFEST" | "RELEASE" | "SAFETY_CLAIM")
subject_id: string
decision: ("APPROVE" | "REJECT" | "REQUEST_REVISION" | "SUSPEND")
reviewer_role: string
reviewer_id: string
decided_at: string
notes?: string
reason_codes?: string[]
expected_version: number
}

// Source: contracts/schemas/session-event.schema.json
export interface PlayLearnSessionEvent {
session_event_id: string
session_id: string
event_type: ("SESSION_STARTED" | "CARD_RECOGNIZED" | "COMBINATION_RESOLVED" | "EPISODE_STARTED" | "EPISODE_COMPLETED" | "SCREEN_HANDOFF_TRIGGERED" | "REAL_WORLD_PLAY_CONFIRMED" | "CAREGIVER_CONTINUE" | "CAREGIVER_CHANGE" | "CAREGIVER_STOP" | "OFFLINE_FALLBACK_USED" | "TECHNICAL_ERROR" | "SESSION_COMPLETED")
occurred_at: string
source: ("FAMILY_APP" | "CORE_API" | "CAREGIVER")
payload: {
[k: string]: unknown
}
}

// Source: contracts/schemas/session-plan.schema.json
export interface PlayLearnSessionPlan {
session_plan_id: string
age_band: ("0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS")
mode: ("CONNECT_RESPOND" | "LOOK_IMITATE" | "FIND_BRING" | "LINK_COMBINE" | "COMPARE_CLASSIFY" | "STORY_ROLEPLAY" | "ROUTINE_SELFCARE" | "CONTEXTUAL_BILINGUAL")
duration_profile: ("TWO_TO_THREE_MIN" | "FIVE_MIN" | "TEN_MIN")
primary_target: string
secondary_target?: (string | null)
language_mode: ("VI" | "BRIDGE_VI_EN" | "EN")
physical_cards: string[]
dynamic_episode: (string | null)
caregiver_invitation: string
handoff_activity: string
/**
 * @maxItems 2
 */
expansion_options?: []|[string]|[string, string]
stop_rule: ("AFTER_ONE_INTERACTION" | "AFTER_ONE_EXPANSION_OR_DISENGAGEMENT" | "CAREGIVER_DECIDES")
offline_fallback?: ("LOCAL_EPISODE" | "STATIC_SEQUENCE" | "CAREGIVER_PROMPT_ONLY")
}

// Source: contracts/schemas/twin-manifest.schema.json
export interface DigitalPhysicalTwinManifest {
twin_manifest_id: string
card_master_id: string
version: string
visual_master_version: string
/**
 * @minItems 1
 */
physical_editions: [{
physical_card_id: string
edition: string
compatible_release_range: string
}, ...({
physical_card_id: string
edition: string
compatible_release_range: string
})[]]
dynamic_episodes: string[]
compatibility_status: ("COMPATIBLE" | "COMPATIBLE_WITH_NOTICE" | "BREAKING_NEW_EDITION_REQUIRED")
validated_at: string
validated_by: string
validation_report_asset_id?: string
}

// Source: contracts/schemas/visual-brief.schema.json
export interface VisualBrief {
visual_brief_id: string
card_master_id: string
version: string
status: ("DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "STAGING" | "RELEASED" | "SUSPENDED" | "RETIRED")
style_id: string
/**
 * @minItems 1
 */
purpose: [("DIGITAL_STATIC_VIEW" | "PHYSICAL_CARD_FRONT" | "VIDEO_REFERENCE" | "STORY_ILLUSTRATION" | "APP_THUMBNAIL"), ...(("DIGITAL_STATIC_VIEW" | "PHYSICAL_CARD_FRONT" | "VIDEO_REFERENCE" | "STORY_ILLUSTRATION" | "APP_THUMBNAIL"))[]]
composition: {
subject_count: number
pose: string
viewing_angle: string
background: string
camera: string
aspect_ratio?: string
}
/**
 * @minItems 1
 */
required_elements: [string, ...(string)[]]
/**
 * @minItems 1
 */
forbidden_elements: [string, ...(string)[]]
age_bands?: ("0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS")[]
generation_policy: {
candidate_count: number
quality_tier: ("DRAFT" | "STANDARD" | "MASTER")
provider_policy: ("PRIMARY_ONLY" | "PRIMARY_WITH_FALLBACK" | "MANUAL_PROVIDER_SELECTION")
budget_limit_usd: number
}
}
