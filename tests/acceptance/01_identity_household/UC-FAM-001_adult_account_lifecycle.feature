@baseline_IDENTITY-HOUSEHOLD-1.1 @UC-FAM-001 @backend_implemented @ui_pending
Feature: Adult account lifecycle

  Rule: Adult authentication commands are idempotent and do not enumerate accounts

    Scenario: Identical registration command is replayed
      Given an adult has a valid one-time registration challenge
      When the same registration payload and Idempotency-Key are delivered twice
      Then exactly one adult account is created
      And the replay returns the original response with the same correlation lineage
      And no child authentication account is created

    Scenario: An OTP is expired or replayed
      Given an expired or already consumed one-time challenge
      When an adult submits the challenge
      Then authentication is denied with a non-enumerating recoverable response
      And no session or duplicate account is created
      And the denied outcome is audited without recording the OTP

    Scenario: Recovery races with session revocation
      Given recovery and revoke-all commands target the same account version
      When both commands execute concurrently
      Then the committed version determines one consistent credential and session state
      And the losing stale command has no partial side effects

    Scenario: Audit persistence fails
      Given the mandatory audit record cannot be stored
      When recovery completion is submitted
      Then the command fails closed with AUDIT_WRITE_FAILED
      And credentials and sessions remain in their prior consistent state

    Scenario: A child credential is requested
      Given an authenticated adult manages a child profile
      When the client submits a child password or login credential
      Then the backend rejects the field
      And no authentication principal is created for the child
