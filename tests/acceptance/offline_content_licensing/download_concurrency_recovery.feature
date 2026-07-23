@documentation @offline @download @recovery @concurrency
Feature: Download concurrency, resume and recovery

  @OCL-AC-DL-001
  Scenario: One active Download Job exists per device
    Given device D has active Download Job J for an exact pack release
    When the same command and idempotency key are repeated
    Then Download Job J is returned
    And no duplicate job or byte range is created

  @OCL-AC-DL-002
  Scenario: A different download request cannot race the active job
    Given device D has active Download Job J
    When a different pack or payload requests an active job
    Then it is queued or DOWNLOAD_JOB_CONFLICT is returned
    And Job J remains unchanged

  @OCL-AC-DL-003
  Scenario: Restart resumes only exact verified byte ranges
    Given a crash left verified ranges for an immutable object
    When the job restarts with the same manifest digest, object identity, expected size and SHA-256 digest
    Then only missing ranges are requested
    And previously verified ranges are not downloaded again

  @OCL-AC-DL-004
  Scenario Outline: Resume identity mismatch never mixes bytes
    Given partial bytes exist for an earlier object
    When the current object has a different <identity_fact>
    Then DOWNLOAD_RESUME_IDENTITY_MISMATCH is returned
    And only the mismatched partial object is discarded
    And no bytes from different identities are merged

    Examples:
      | identity_fact |
      | manifest digest |
      | immutable object version |
      | ETag contract |
      | declared size |
      | expected SHA-256 digest |

  @OCL-AC-DL-005
  Scenario: Cancel wins a pause or resume race
    Given Download Job J is PAUSED
    When cancel and resume commands race with version guards
    Then exactly one terminal ordering commits
    And CANCELLED cannot be retried in place
    And a later download requires a new DownloadIntent

  @OCL-AC-DL-006
  Scenario: Metered consent is required for every new intent
    Given the device uses a metered network
    When an adult creates a new DownloadIntent
    Then explicit confirmation is required for that intent
    And a previous intent confirmation is not reused
