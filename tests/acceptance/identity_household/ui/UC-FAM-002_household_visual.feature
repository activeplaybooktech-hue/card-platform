@ui @identity_household @draft
Feature: Household screen trust and child-data design

  Scenario: A Household screen uses minimum child data
    Given a deterministic synthetic ChildProfile fixture
    When the screen displays child scope
    Then it contains only optional nickname, age band and language
    And it contains no child credential, exact date of birth, photo or voice

  Scenario: A sensitive Household action is shown
    Given role or ownership policy remains an Owner Decision
    When the prototype shows the action
    Then the Screen Requirement records the blocker
    And frontend visibility is not described as backend authorization

  @screen_F-008
  Scenario Outline: F-008 applicable states use the canonical Flutter renderer
    Given the F-008 Flutter fixture uses only deterministic synthetic data
    When F-008 renders <state> at <viewport>
    Then the visible result matches the state contract
    And visible and accessibility copy pass the user-facing language gate
    And the PNG dimensions equal <viewport>
    And the visual remains pending human approval

    Examples:
      | state               | viewport  |
      | DEFAULT             | 390x844   |
      | LOADING             | 360x800   |
      | SUCCESS             | 430x932   |
      | ERROR_RECOVERABLE   | 390x844   |
      | ERROR_BLOCKING      | 1024x1366 |
      | OFFLINE             | 360x800   |
      | PERMISSION_DENIED   | 390x844   |
      | SESSION_EXPIRED     | 390x844   |
      | REDUCED_MOTION      | 390x844   |
      | LARGE_TEXT          | 360x800   |

  @screen_F-008 @states_not_applicable
  Scenario Outline: F-008 non-applicable states fail closed
    When visual evidence is requested for F-008 <state>
    Then no prototype reference or PNG is recorded for the state
    And the manifest records a concrete not-applicable reason

    Examples:
      | state                    |
      | EMPTY                    |
      | PERMISSION_REQUIRED      |
      | READ_ONLY                |
      | CONFIRMATION             |
      | DESTRUCTIVE_CONFIRMATION |

  @screen_F-008 @state_DEFAULT
  Scenario: F-008 explains the atomic Household result before creation
    Given an authenticated adult opens F-008
    When the default creation form is shown
    Then the Household display name is optional
    And region and language remain local setup context rather than create-command fields
    And the screen states that the adult becomes the initial manager
    And no child profile or invitation is implied
    And opening the screen performs no write

  @screen_F-008 @accessibility
  Scenario: F-008 remains usable across supported window and accessibility sizes
    Given a supported phone, tablet or desktop-sized Flutter window
    When F-008 is rendered with large text, reduced motion or an open keyboard
    Then the full window has one continuous background
    And content reflows without clipping or a fixed phone canvas
    And the create action remains reachable
    And interactive controls are at least 48 by 48 logical pixels

  @screen_F-038
  Scenario Outline: F-038 applicable states use a dedicated deterministic renderer
    Given the F-038 static prototype uses only synthetic local data
    When F-038 renders <state> at <viewport>
    Then the dedicated visual review flag is ready
    And visible and accessibility copy pass the user-facing language gate
    And the PNG dimensions equal <viewport>
    And the visual remains pending human approval

    Examples:
      | state               | viewport |
      | DEFAULT             | 390x844  |
      | LOADING             | 360x800  |
      | SUCCESS             | 430x932  |
      | ERROR_RECOVERABLE   | 390x844  |
      | ERROR_BLOCKING      | 1024x1366 |
      | OFFLINE             | 360x800  |
      | PERMISSION_DENIED   | 390x844  |
      | SESSION_EXPIRED     | 390x844  |
      | CONFIRMATION        | 390x844  |
      | REDUCED_MOTION      | 390x844  |
      | LARGE_TEXT          | 360x800  |

  @screen_F-038 @states_not_applicable
  Scenario Outline: F-038 non-applicable states fail closed
    When visual evidence is requested for F-038 <state>
    Then no prototype reference or PNG is recorded for the state
    And the manifest records a concrete not-applicable reason

    Examples:
      | state                    |
      | EMPTY                    |
      | PERMISSION_REQUIRED      |
      | READ_ONLY                |
      | DESTRUCTIVE_CONFIRMATION |

  @screen_F-038 @accessibility
  Scenario: F-038 accessibility variants preserve meaning and actions
    Given reduced motion or large text is enabled
    When the corresponding F-038 visual is rendered
    Then recipient, access, expiry, trust message, and primary action remain available
    And decorative motion is not required to understand the invitation
    And interactive controls are at least 44 by 44 logical pixels

  @screen_F-010 @state_DEFAULT
  Scenario: F010 asks only for the minimum child profile data
    Given an authenticated household owner or co-admin opens F010
    When the default child profile form is shown
    Then nickname is optional
    And age band and language are required before the create action is enabled
    And no exact date of birth, child credential, photo, voice or free text is requested
    And the screen explains that the child does not receive a separate sign-in account

  @screen_F-010 @state_CONFIRMATION
  Scenario: F010 confirms the selected profile before creating it
    Given the adult selected a synthetic nickname, age band and language
    When the F010 confirmation state is shown
    Then the three selected values are visible for review
    And the screen states that nothing has been saved yet
    And the adult can create the profile or return to edit it

  @screen_F-010 @state_SUCCESS
  Scenario: F010 reports success only after the create command commits
    Given the Core API returned a committed child profile identifier
    When the F010 success state is shown
    Then the screen states that the profile was created
    And it does not claim that a child sign-in account was created
    And it offers a safe route back to the household surface

  @screen_F-010
  Scenario Outline: F010 explains failure and the true data effect
    Given the child profile command reached <condition>
    When F010 shows <state>
    Then the screen communicates <effect>
    And the adult has a safe next action

    Examples:
      | condition                    | state               | effect                                      |
      | missing age band or language | ERROR_RECOVERABLE   | the profile has not been created            |
      | critical write stopped       | ERROR_BLOCKING      | no new profile or partial change was saved  |
      | no network connection        | OFFLINE             | the selected information was not sent       |
      | insufficient household right | PERMISSION_DENIED   | existing household information is unchanged |
      | expired adult sign-in        | SESSION_EXPIRED     | the profile has not been created             |

  @screen_F-010 @state_REDUCED_MOTION @state_LARGE_TEXT
  Scenario: F010 keeps the same meaning with accessibility preferences
    Given reduced motion or large text is enabled
    When F010 is rendered at a supported viewport
    Then all required fields and actions remain understandable
    And no action is communicated by color or motion alone
