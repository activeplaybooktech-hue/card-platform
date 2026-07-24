@UC-SCAN-001 @phase_2_card_selection @role_order
Feature: Selection role and order remain deterministic and Owner controlled

  @UC-SCAN-001.03 @BR-SEL-002
  Scenario: Display order is not reconstructed from event arrival
    Given a CardSelectionSet has an explicit total order and version
    When selection update events arrive at a consumer
    Then the consumer uses the aggregate order for that version
    And it does not derive order from camera detection UI layout or event arrival time

  @UC-SCAN-001.03 @BR-SEL-006
  Scenario: Open OD-023 prevents role inference
    Given no Owner-approved role grammar profile exists
    When a client or service tries to infer roles from topic scan order or screen position
    Then the inferred roles are not accepted as domain truth
    And submission to a role-requiring profile remains blocked
    And the editable ordered set is preserved

  @UC-SCAN-001.03 @BR-SEL-006
  Scenario: Free-text role is rejected
    Given a released approved grammar profile allows a defined role vocabulary
    When a client submits a role value outside that profile
    Then the role assignment has no side effect
    And the current draft version remains available for review

  @UC-SCAN-001.03 @BR-SEL-001 @BR-SEL-002 @BR-SEL-006
  Scenario: Same submitted input and profiles normalize identically
    Given the same selection IDs order approved roles set version and grammar profile version
    When the submitted snapshot is normalized more than once
    Then the normalized selection input is identical
    And provenance retains the grammar and aggregate versions
