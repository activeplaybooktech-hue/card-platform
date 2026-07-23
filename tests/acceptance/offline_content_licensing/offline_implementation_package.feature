@documentation @offline @implementation_package
Feature: Offline implementation package remains complete and non-authorizing

  Scenario: Every implementation task has a complete trace card
    Given the implementation task catalogue
    When the package validator reads every task row
    Then capability, feature, use case, business rule, screen, state, API, error, event, entity transition, Gherkin, visual, security, NFR, DoR and DoD references are present

  Scenario: Every implementation task has a matching brief and trace row
    Given thirty planned implementation tasks
    When catalogue, task files and implementation traceability are compared
    Then the same unique task IDs exist in all three sources

  Scenario: Contract gaps remain Change Requests
    Given OpenAPI, schema, event, error and state gaps
    When the implementation package is reviewed
    Then eight explicit Change Requests identify authority and acceptance
    And no released contract is silently changed

  Scenario: Download completion remains transport only
    Given a task implementing Download Job
    When its trace card and architecture are inspected
    Then DOWNLOADED does not mean verified, installed, active, licensed or entitled

  Scenario: Device persistence cannot create rights
    Given local pack, license and receipt records
    When a local architecture task is implemented
    Then it cannot create OwnershipRight
    And it cannot resolve Effective Entitlement

  Scenario: Production providers and keys remain outside the package
    Given the worker, storage and signing plans
    When package boundaries are validated
    Then no storage or CDN provider is selected or called
    And no production signing key is created or stored

  Scenario: Operator screens wait for canonical authority
    Given Operator Console implementation tasks
    When no canonical Operator Screen ID has been approved
    Then those tasks remain blocked by CR-OCL-IMP-006
    And no screen, prototype, screenshot or golden is invented

  Scenario: Flutter golden remains human gated
    Given sixty deterministic F-026 BA renders
    When the Flutter implementation task is planned
    Then their status remains PENDING_HUMAN_REVIEW
    And the production Flutter golden remains NOT_CREATED

  Scenario: Child Runtime receives only safe projections
    Given a technical, integrity, license or recall condition
    When runtime projects local content state
    Then Child Runtime receives ACTIVE_USABLE, SAFE_FALLBACK or SAFE_STOP_REQUIRED
    And it receives no paywall, technical jargon, generative AI route or autoplay

  Scenario: Package scope excludes production implementation
    Given approval of the implementation package plan
    When the package files are created
    Then only planning, Change Request, traceability, review and acceptance validation artefacts are added
    And application, service, worker, OpenAPI, migration, infrastructure and package files are unchanged
