@documentation @offline @download
Feature: Download intent, transport and resume

  Background:
    Given the target pack is published, eligible and compatible
    And the active installed version is protected

  Scenario: Download intent is idempotent
    When two identical requests use the same idempotency key
    Then they return one Download Intent and one Download Job lineage
    And no duplicate bytes or audit outcome is created

  Scenario: A changed intent reusing the key conflicts
    When a second request changes the device or pack release under the same key
    Then DOWNLOAD_JOB_CONFLICT is returned
    And the original job is unchanged

  Scenario: Resume keeps exact verified parts
    Given the network was lost after some parts were verified
    When the network returns and the job resumes
    Then exact verified parts from the same manifest lineage are retained
    And only missing or invalid parts are requested

  Scenario: Expired access reference does not erase progress
    Given a download URL expires during transfer
    When the device refreshes download references
    Then the same job and verified parts are preserved
    And the refreshed reference is not treated as an Offline License

  Scenario: App close and device reboot recover the job
    Given a durable checkpoint exists
    When the app closes or the device restarts
    Then the job resumes from a consistent state
    And no partial target is visible to Child Runtime

  Scenario: Mobile data requires approved confirmation
    Given policy requires confirmation for metered data
    When no adult confirmation exists
    Then the job enters METERED_NETWORK_CONFIRMATION_REQUIRED
    And Child Play receives no commerce or data-cost prompt

  Scenario: Recall wins during download
    Given a newer recall version affects the target
    When the download job observes it
    Then the job cannot progress to install or activation
    And the existing safe active version remains unchanged
