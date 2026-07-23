Feature: Catalogue Order Payment Operator visual batch D
  Batch D provides deterministic Trust Layer evidence without authorizing production behavior.

  Scenario: Batch D covers the approved Operator inventory
    Given the Screen State Catalogue assigns twelve Operator screens to batch D
    Then each screen has one Functional Screen Requirement and one valid manifest
    And every manifest declares exactly fifteen required states with a reason
    And O-031 remains CANONICAL_APPROVED
    And the other eleven screen IDs remain PROVISIONAL_PENDING_ODG_009

  Scenario: Renderable states have deterministic evidence
    Given batch D contains 164 applicable states and 16 not-applicable states
    And 13 applicable final-effect states are blocked by unresolved authority or exact effect
    Then the remaining 151 states have renders at 1440x1024 and 1280x800
    And exactly 302 PNG files are produced from the runnable static prototype
    And blocked and not-applicable states have no PNG file

  Scenario: Operator projection is masked and purpose-bound
    Given an operator opens an assigned commerce record
    Then the screen shows only masked opaque references and safe status categories
    And no raw address, card data, provider secret, provider payload or ChildProfile data is shown
    And a denied resource returns a non-enumerating permission state

  Scenario: Catalogue publication is separation-of-duties gated
    Given an operator drafts a Product, Offer, PriceBook or Promotion version
    When the operator submits the version for review
    Then the success copy says only that the draft or proposal was recorded
    And it does not claim publication or activation
    And the destructive or final activation surface remains blocked until the canonical approval matrix is approved

  Scenario: Payment evidence does not create payment truth
    Given an operator views an Order or PaymentAttempt
    Then Order existence is not represented as verified payment
    And a browser return is not represented as payment evidence
    And one Order may show multiple attempts without implying another charge is safe
    And verified payment does not directly create OwnershipRight or Entitlement

  Scenario: Payment notification reprocessing is safe
    Given a verified payment notification receipt is eligible for reprocessing
    When the operator proposes safe reprocessing
    Then the UI states that no new charge request is sent
    And duplicate receipt handling remains idempotent
    And invalid signatures or mismatched financial tuples produce no fulfillment or rights effect

  Scenario: Reconciliation never silently rewrites history
    Given O-031 visibly selects masked record "Đối soát •••• 204"
    And it identifies a duplicate-notification mismatch
    When a finance operator submits a resolution proposal
    Then the confirmation restates the exact zero VND effect and no accounting entry
    And fulfillment and rights remain unchanged
    And the original transaction and order history remain visible and immutable
    And the proposal remains unapplied pending independent approval
    And success shows safe proposal reference "•••• 842" and the next independent-review step
    And an audit write failure blocks the sensitive effect

  Scenario: Digital and physical fulfillment remain independent
    Given an Order contains digital and physical lines
    Then the Operator fulfillment screen shows separate progress for each request
    And failure in one path does not rewrite verified payment or the other path
    And the human surface cannot write OwnershipRight or Entitlement directly

  Scenario: Mandatory remedy is not a refund flow
    Given an OrderProblemCase is in the Operator queue
    Then reporting or triage changes no money, fulfillment, ownership or entitlement
    And only a verified source, exact effect, different authorized approver and durable audit may lead to a mandatory adjustment
    And Batch D contains no Refund Queue, Refund Review, refund CTA or self-service refund capability

  Scenario: Operator copy and accessibility gates are enforced
    Given a renderable Batch D state is captured
    Then visible and accessibility text contain no internal IDs or implementation vocabulary
    And focus is visible and controls meet the minimum target size
    And reduced-motion and large-text variants are available
    And human keyboard, screen-reader and visual approval remain pending
