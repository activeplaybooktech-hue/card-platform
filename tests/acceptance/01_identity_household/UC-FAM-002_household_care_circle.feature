@baseline_IDENTITY-HOUSEHOLD-1.1 @UC-FAM-002 @backend_implemented @ui_pending
Feature: Household care circle

  @screen_F-007 @state_DEFAULT
  Scenario: Data minimization primer remains informational
    Given an authenticated household owner opens the data explanation before making a choice
    When the F-007 default screen is shown
    Then the screen explains the minimum child profile fields and the excluded sensitive fields
    And the screen states that child profile data is not used for behavioural advertising
    And no consent choice or accepted event is recorded from this screen
    And the owner can open the detailed choices or return safely

  @screen_F-007 @states_informational
  Scenario Outline: Data explanation states remain non-consenting
    Given an authenticated household owner has not submitted a consent choice
    When the F-007 screen presents <state>
    Then the screen explains what happened and the safe next step
    And no consent choice or accepted event is recorded
    And the screen does not invent consent categories, defaults, or a receipt

    Examples:
      | state               |
      | LOADING             |
      | SUCCESS             |
      | ERROR_RECOVERABLE   |
      | ERROR_BLOCKING      |
      | OFFLINE             |
      | SESSION_EXPIRED     |
      | READ_ONLY           |
      | CONFIRMATION        |
      | REDUCED_MOTION      |
      | LARGE_TEXT          |

  @screen_F-007 @states_not_applicable
  Scenario Outline: Non-applicable data explanation states fail closed
    When visual evidence is requested for F-007 <state>
    Then the prototype marks the visual review gate as not ready
    And no screenshot baseline is eligible for approval

    Examples:
      | state                       |
      | EMPTY                       |
      | PERMISSION_REQUIRED         |
      | PERMISSION_DENIED           |
      | DESTRUCTIVE_CONFIRMATION    |

  @screen_F-008 @state_DEFAULT
  Scenario: F-008 creation screen explains the atomic result
    Given an authenticated adult continues from the data explanation without a committed household result
    When the F-008 default screen is shown
    Then the display name is clearly optional
    And the selected region and language are visible before the create action
    And the screen explains that the adult will manage the new space first
    And the screen states that no child profile or invitation is created at this step
    And showing the screen does not create a household or membership
    And any submitted create command must commit the household and initial membership atomically

  Scenario: Household creation is delivered twice
    Given an authorized adult has no committed result for the command
    When identical create-household commands use the same Idempotency-Key
    Then exactly one household and one initial owner membership are committed
    And exactly one audit and outbox event lineage exists

  Scenario: Accept and revoke race on a one-time invitation
    Given an active one-time invitation
    When acceptance and revocation execute concurrently
    Then exactly one terminal invitation transition wins
    And membership exists only when ACCEPTED is the committed transition
    And the losing command returns a deterministic conflict

  Scenario: Two administrators update one membership version
    Given two authorized commands read the same membership version
    When both submit different role or scope changes
    Then only one update commits
    And the other returns STALE_RESOURCE_VERSION without partial authorization change

  Scenario: Removing the last owner is denied
    Given a household has one active owner
    When a command attempts to revoke or demote that owner without an approved succession transition
    Then the command is denied with FAMILY_LAST_OWNER_REQUIRED
    And the household remains controllable

  Scenario Outline: Child profile rejects data outside the allowlist
    Given an authorized adult creates or edits a child profile
    When the payload includes <field>
    Then the backend rejects the field
    And telemetry and audit do not contain its raw value

    Examples:
      | field              |
      | exact_date_of_birth|
      | child_credential   |
      | photo              |
      | voice              |
      | free_text          |

  @screen_F-010 @state_DEFAULT @state_CONFIRMATION
  Scenario: F010 reviews only minimum child profile data before create
    Given an authenticated owner or co-admin opens F-010 for one active household
    When the adult chooses an age band and language and reviews the form
    Then nickname remains optional
    And no create command is sent before explicit confirmation
    And the request contains no exact birth date, credential, photo, voice, biometric, or free text
    And the screen states that the child receives no separate sign-in account

  @screen_F-010 @state_SUCCESS
  Scenario: F010 reports success only after the dependent profile commits
    Given an authorized F-010 create intent has stable idempotency and correlation identifiers
    When the nested Core API create operation returns a valid committed HTTP 201 result
    Then exactly one dependent child profile is reported as created
    And no child authentication principal is created or linked
    And an identical retry reuses the same create intent
    And raw child values are absent from telemetry and audit metadata

  Scenario: Member limit copy does not invent commerce behaviour
    Given OD-004 remains open
    When FAMILY_MEMBER_LIMIT is shown
    Then the recovery does not promise an upgrade path
    And the affected CTA remains marked OWNER DECISION REQUIRED

  @screen_F-037 @state_DEFAULT
  Scenario: F037 shows active adults and pending invitations separately
    Given an authenticated adult is authorized by the backend to view one household
    When the F-037 default screen is shown from a committed projection
    Then active adult accounts and pending invitations are grouped separately
    And each permission label uses plain Vietnamese
    And viewing the screen creates no membership or invitation side effect

  @screen_F-037 @state_LOADING
  Scenario: F037 loading does not expose stale actions
    Given an authorized F-037 projection is still loading
    When the loading screen is shown
    Then member and invitation data are represented without real values
    And the invitation action is disabled
    And no write is reported as complete

  @screen_F-037 @state_EMPTY
  Scenario: F037 empty invite group retains the active household owner
    Given an active household has no pending invitation
    When the F-037 empty screen is shown
    Then the active adult membership remains visible
    And only the pending-invitation group is empty
    And the screen never implies that the household has no owner

  @screen_F-037 @state_SUCCESS
  Scenario: F037 invite success does not grant access before acceptance
    Given a new invitation was committed by the dedicated invitation flow
    When F-037 returns in the success screen
    Then the invitation appears in the pending group
    And the screen states that the recipient has no access before acceptance
    And the screen does not emit another invitation command

  @screen_F-037 @state_ERROR_RECOVERABLE
  Scenario: F037 marks last-known data and offers safe retry
    Given a timestamped last-known projection exists
    When refreshing F-037 fails with a retryable error
    Then the screen identifies when the visible data was last updated
    And write actions are unavailable on the stale projection
    And the adult can retry or return safely

  @screen_F-037 @state_ERROR_BLOCKING
  Scenario: F037 blocking failure hides household data
    Given the backend cannot establish a trusted household projection
    When the F-037 blocking-error screen is shown
    Then no member or invitation value is displayed
    And the screen states that no change was made
    And the adult can return or open help

  @screen_F-037 @state_OFFLINE
  Scenario: F037 offline view never implies a write succeeded
    Given a timestamped last-known F-037 projection and no network connection
    When the offline screen is shown
    Then the screen identifies when the data was last updated
    And member-management actions are unavailable until reconnection
    And no invitation, permission change or revocation is reported as complete

  @screen_F-037 @state_PERMISSION_REQUIRED @not_applicable
  Scenario: F037 requires no operating-system permission
    When F-037 is opened by an authenticated adult
    Then the screen requests no camera, microphone, photo, or device permission
    And backend authorization is not presented as an operating-system permission prompt

  @screen_F-037 @state_PERMISSION_DENIED
  Scenario: F037 denies cross-household access without data disclosure
    Given an adult lacks an approved grant for the requested household
    When the backend denies the F-037 projection
    Then no member or invitation value is displayed
    And the denial is audited without logging household data
    And the adult can return safely

  @screen_F-037 @state_SESSION_EXPIRED
  Scenario: F037 hides the list when sign-in expires
    Given an adult sign-in is no longer valid
    When the F-037 session-expired screen is shown
    Then the member and invitation list is hidden
    And the adult is directed to sign in again
    And no prior action is reported as recorded

  @screen_F-037 @state_READ_ONLY
  Scenario: F037 read-only view exposes only the permitted self summary
    Given the backend grants an adult only the approved self-view permission
    When the F-037 read-only screen is shown
    Then only that adult's own membership summary is visible
    And other members and pending invitations are hidden
    And no write action is available

  @screen_F-037 @state_CONFIRMATION @not_applicable
  Scenario: F037 routes commands to their dedicated confirmation screens
    Given an authorized adult views F-037
    When the adult chooses to invite or inspect a member
    Then F-037 performs navigation only
    And the dedicated downstream screen owns any required confirmation

  @screen_F-037 @state_DESTRUCTIVE_CONFIRMATION @not_applicable
  Scenario: F037 has no direct destructive command
    Given an authorized adult views F-037
    When the member list is available
    Then no revoke, demote, or owner-transfer command is present on the list
    And destructive confirmation remains the responsibility of the member-detail flow

  @screen_F-037 @state_REDUCED_MOTION
  Scenario: F037 reduced motion preserves meaning and actions
    Given reduced motion is enabled
    When the F-037 reduced-motion screen is shown
    Then decorative and loading motion is removed
    And all labels, statuses, and available actions remain equivalent to the default screen

  @screen_F-037 @state_LARGE_TEXT
  Scenario: F037 large text reflows without hiding actions
    Given large text is enabled
    When the F-037 large-text screen is shown on a supported viewport
    Then member rows reflow without horizontal scrolling or ellipsis
    And every label and action remains reachable by vertical scrolling

  @screen_F-039 @state_DEFAULT
  Scenario: F039 explains member access before any change
    Given an authenticated adult is authorized by the backend to manage one caregiver membership
    When the F-039 default screen is shown from the current membership version
    Then the current plain-language access level and child-profile count are visible
    And owner transfer is not offered as a role choice
    And the save action remains disabled until the adult makes a change
    And viewing the screen has no membership side effect

  @screen_F-039 @state_LOADING
  Scenario: F039 loading does not expose editable stale values
    Given the latest membership projection is still loading
    When the F-039 loading screen is shown
    Then synthetic placeholders replace member and access values
    And every write action is disabled
    And no permission change is reported as complete

  @screen_F-039 @state_EMPTY @not_applicable
  Scenario: F039 has no empty membership detail
    Given F-039 requires an existing membership resource
    When the resource does not exist or is no longer visible
    Then the flow uses a blocking or denied state instead of an empty editor
    And no empty-state visual baseline is eligible for approval

  @screen_F-039 @state_SUCCESS
  Scenario: F039 success follows one committed role change
    Given an authorized role change and its audit and outbox records commit atomically
    When the F-039 success screen is shown
    Then the new plain-language access level is visible
    And the screen states that the change has been recorded
    And the screen does not submit another command

  @screen_F-039 @state_ERROR_RECOVERABLE
  Scenario: F039 stale update keeps the committed access unchanged
    Given another authorized command has changed the membership version
    When F-039 receives STALE_RESOURCE_VERSION
    Then the adult is asked to load the latest information
    And the attempted change is explicitly described as not saved
    And no partial authorization change is shown

  @screen_F-039 @state_ERROR_BLOCKING
  Scenario: F039 audit failure stops the sensitive command safely
    Given a membership change cannot append its mandatory audit or outbox record
    When F-039 receives AUDIT_WRITE_FAILED
    Then the screen states that the previous access remains in effect
    And the adult can return or open help
    And no success result is shown

  @screen_F-039 @state_OFFLINE
  Scenario: F039 offline view is read only
    Given a timestamped last-known membership projection and no network connection
    When the F-039 offline screen is shown
    Then the projection can be read but not changed or revoked
    And the adult is asked to reconnect before sending a command
    And no offline write is reported as complete

  @screen_F-039 @state_PERMISSION_REQUIRED
  Scenario: F039 asks for recent verification before a sensitive change
    Given the backend requires recent authentication for the requested membership change
    When the F-039 verification-required screen is shown
    Then the adult is told why verification is needed in plain Vietnamese
    And the pending intent is not described as committed
    And the adult can verify again or cancel safely

  @screen_F-039 @state_PERMISSION_DENIED
  Scenario: F039 denied access hides member details
    Given the adult lacks an approved backend permission for the requested membership
    When the backend denies the F-039 projection or command
    Then member details are not displayed
    And the denial states that no access or data changed
    And the denial is audited without logging child data

  @screen_F-039 @state_SESSION_EXPIRED
  Scenario: F039 hides member details when sign-in expires
    Given the adult sign-in is no longer valid
    When the F-039 sign-in-expired screen is shown
    Then member details are hidden
    And the adult is directed to sign in again
    And no pending change is reported as recorded

  @screen_F-039 @state_READ_ONLY
  Scenario: F039 read-only view removes change and revoke controls
    Given the backend permits the adult to read but not manage the membership
    When the F-039 read-only screen is shown
    Then current access information remains understandable
    And the adult cannot change a role, child access, or revoke membership
    And the safe return action remains available

  @screen_F-039 @state_CONFIRMATION
  Scenario: F039 role confirmation compares before and after
    Given an authorized adult selected a non-owner role change
    When the F-039 confirmation screen is shown
    Then the previous and proposed access levels are compared in plain Vietnamese
    And unchanged child-profile access is stated explicitly
    And no owner-transfer behaviour is invented
    And the adult can confirm or return to editing

  @screen_F-039 @state_DESTRUCTIVE_CONFIRMATION
  Scenario: F039 revoke confirmation explains immediate access loss
    Given an authorized adult requests caregiver membership revocation
    When the F-039 destructive confirmation screen is shown
    Then the loss of family content and shared child-profile access is explained
    And the screen states that the adult account and owned family data are not deleted
    And revocation occurs only after explicit confirmation
    And last-owner or succession behaviour is not offered by this fixture

  @screen_F-039 @state_REDUCED_MOTION
  Scenario: F039 reduced motion preserves access meaning
    Given reduced motion is enabled
    When the F-039 reduced-motion screen is shown
    Then decorative and loading motion is removed
    And role, child access, status, and available actions remain equivalent to default

  @screen_F-039 @state_LARGE_TEXT
  Scenario: F039 large text reflows without hiding member controls
    Given large text is enabled
    When the F-039 large-text screen is shown on a supported viewport
    Then member access choices reflow without horizontal scrolling or ellipsis
    And every label and action remains reachable by vertical scrolling

  @screen_F-038 @state_DEFAULT @state_CONFIRMATION
  Scenario: F-038 shows invitation access before send
    Given an authenticated adult is authorized by the backend to invite members to one household
    And the invitation uses deterministic synthetic recipient, child, content, and expiry data
    When the F-038 default and confirmation screens are shown
    Then the recipient and way of participating are visible before send
    And the selected child and content access are visible before send
    And the invitation expiry is visible before send
    And the screen states that the invited adult has no access until accepting
    And opening or reviewing the screen creates no invitation or membership

  @screen_F-038 @state_LOADING
  Scenario: F-038 does not claim access while sending
    Given an authorized invitation command has no terminal result
    When the F-038 loading screen is shown
    Then duplicate submission is disabled
    And the screen does not report that an invitation or access was created

  @screen_F-038 @state_SUCCESS
  Scenario: F-038 sent state does not grant membership
    Given an invitation, audit record, and outbox message committed successfully
    When the F-038 success screen is shown
    Then the masked recipient and expiry remain visible
    And the invitation is described as waiting for the recipient
    And no membership or access is reported before acceptance

  @screen_F-038 @state_ERROR_RECOVERABLE
  Scenario: F-038 retry preserves one invitation intent
    Given an invitation command has no confirmed terminal result
    When the retryable-error screen offers another attempt
    Then the screen says the invitation has not been sent
    And a retry must reuse the same idempotency intent
    And no duplicate invitation is reported

  @screen_F-038 @state_ERROR_BLOCKING
  Scenario: Member limit copy does not invent commerce behaviour
    Given the backend blocks a new invitation because the household member limit is reached
    When the F-038 blocking-error screen is shown
    Then the screen says the invitation has not been sent
    And the screen does not invent an upgrade, price, quota, or ownership path
    And the existing household members and access remain unchanged

  @screen_F-038 @state_OFFLINE
  Scenario: F-038 offline state does not claim send
    Given the adult reviewed an invitation without a network connection
    When the F-038 offline screen is shown
    Then the screen says the information on screen has not been saved
    And no invitation, membership, or new access is reported
    And the adult can reconnect or leave safely

  @screen_F-038 @state_PERMISSION_DENIED
  Scenario: F-038 denies missing invite permission
    Given the backend denies the current actor or household membership
    When the F-038 permission-denied screen is shown
    Then protected household data is not disclosed
    And the screen states that no data or access changed
    And the adult can return or request help

  @screen_F-038 @state_SESSION_EXPIRED
  Scenario: F-038 requires sign in before send
    Given the adult authentication is no longer valid
    When the F-038 expired-login screen is shown
    Then the invitation is not reported as sent
    And the adult is directed to sign in again
    And no data or access change is reported

  @screen_F-040 @state_DEFAULT
  Scenario: F040 shows child access one profile at a time
    Given an authenticated adult is authorized by the backend to manage one caregiver membership
    And the current projection allows Mai An to view only the synthetic profile Bé Mây
    When the F-040 default screen is shown
    Then every synthetic child profile has an independently labelled checkbox
    And only Bé Mây is selected
    And no option shares every child profile automatically
    And opening the screen has no membership side effect

  @screen_F-040 @state_LOADING
  Scenario: F040 loading does not expose stale editable access
    Given the latest membership version and child projection are still loading
    When the F-040 loading screen is shown
    Then synthetic placeholders replace caregiver and child values
    And the save action is disabled
    And no child access change is reported as complete

  @screen_F-040 @state_EMPTY
  Scenario: F040 explains when there is no child profile to share
    Given an authorized household has no active child profile
    When the F-040 empty screen is shown
    Then the screen explains that there is no profile to share
    And the adult can create a minimal child profile or return
    And the caregiver access remains unchanged

  @screen_F-040 @state_CONFIRMATION @state_SUCCESS
  Scenario: F040 confirms and commits one explicit child access change
    Given the adult selects the synthetic profile Bé Nắng in addition to Bé Mây
    When the F-040 confirmation screen is shown and the adult confirms
    Then the pending addition and unchanged profiles are explained before submit
    And success appears only after membership scope, authorization version, audit, and outbox commit atomically
    And Bé Sóc is not reported as shared

  @screen_F-040 @state_ERROR_RECOVERABLE
  Scenario: F040 stale update preserves committed child access
    Given another authorized command changed the membership version
    When F-040 receives STALE_RESOURCE_VERSION
    Then the adult is asked to load the latest list
    And the attempted selection is explicitly described as not saved
    And the previously committed child access remains unchanged

  @screen_F-040 @state_ERROR_BLOCKING
  Scenario: F040 audit failure stops child access change safely
    Given a child access command cannot append its mandatory audit or outbox record
    When F-040 receives AUDIT_WRITE_FAILED
    Then caregiver and child details are hidden when their integrity cannot be confirmed
    And the screen states that no change was made
    And no success result is shown

  @screen_F-040 @state_OFFLINE
  Scenario: F040 offline projection is read only
    Given a timestamped last-known child access projection and no network connection
    When the F-040 offline screen is shown
    Then the current selection can be read but not changed
    And the adult is asked to reconnect before sending a command
    And no offline write is reported as complete

  @screen_F-040 @state_PERMISSION_DENIED
  Scenario: F040 denied access hides caregiver and child data
    Given the backend denies the current actor, household, or target membership
    When the F-040 permission-denied screen is shown
    Then caregiver and child profile details are not displayed
    And the screen states that no permission or data changed
    And the denial is audited without raw child data

  @screen_F-040 @state_SESSION_EXPIRED
  Scenario: F040 discards an uncommitted selection after sign-in expires
    Given the adult sign-in is no longer valid
    When the F-040 sign-in-expired screen is shown
    Then caregiver and child profile details are hidden
    And the adult is directed to sign in again
    And the uncommitted selection is discarded without changing current access

  @screen_F-040 @state_READ_ONLY
  Scenario: F040 read-only view disables every child checkbox
    Given the backend permits the adult to read but not update the membership child access
    When the F-040 read-only screen is shown
    Then the current child access remains understandable
    And every checkbox is disabled
    And no save action is available

  @screen_F-040 @states_not_applicable
  Scenario Outline: F040 non-applicable states fail closed
    When visual evidence is requested for F-040 <state>
    Then the dedicated prototype marks the visual review gate as not ready
    And no screenshot baseline is eligible for approval

    Examples:
      | state                    |
      | PERMISSION_REQUIRED      |
      | DESTRUCTIVE_CONFIRMATION |

  @screen_F-040 @state_REDUCED_MOTION
  Scenario: F040 reduced motion preserves child access meaning
    Given reduced motion is enabled
    When the F-040 reduced-motion screen is shown
    Then decorative motion is removed
    And caregiver, child selections, and available actions remain equivalent to default

  @screen_F-040 @state_LARGE_TEXT
  Scenario: F040 large text reflows without hiding child access
    Given large text is enabled
    When the F-040 large-text screen is shown on a supported viewport
    Then caregiver and child rows reflow without horizontal scrolling or ellipsis
    And every label and action remains reachable by vertical scrolling
