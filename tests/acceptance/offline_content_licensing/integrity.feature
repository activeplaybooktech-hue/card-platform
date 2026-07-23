@documentation @offline @integrity
Feature: Manifest and asset integrity verification

  Background:
    Given a target pack is isolated in staging
    And the prior active generation is healthy

  Scenario: Manifest is verified before asset descriptors are trusted
    When the verifier receives a manifest
    Then it validates bounds, schema, version and signature first
    And it does not use asset paths or sizes before those checks pass

  Scenario Outline: A mandatory integrity failure quarantines the target
    Given the target has <failure>
    When verification runs
    Then Integrity Verification becomes FAILED and then QUARANTINED
    And no Pack Activation Record is created
    And the prior active generation remains unchanged

    Examples:
      | failure |
      | an invalid manifest signature |
      | an unsupported manifest version |
      | a mismatched release identifier |
      | a mismatched asset count |
      | a missing required asset |
      | an asset size mismatch |
      | an asset checksum mismatch |

  Scenario: Verification pass creates a deterministic receipt
    Given every mandatory check passes
    When verification completes
    Then the receipt binds the manifest digest, file-set digest, pack release and verifier versions
    And the Installed Pack is not active until a separate atomic activation

  Scenario: Retry creates a linked attempt
    Given a prior verification failed due to an interrupted read
    When retry is permitted
    Then a new attempt references the prior attempt
    And no prior failed receipt is rewritten as passed

  Scenario: Extra or ambiguous asset cannot leak into runtime
    Given the actual staged file set differs from the signed required set
    When verification completes
    Then the target fails according to the approved packaging policy
    And Child Runtime cannot address the extra or ambiguous path
