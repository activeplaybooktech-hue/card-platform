@ui @identity_household @draft
Feature: Device and session visual states

  Scenario: Người lớn nhận biết thiết bị hiện tại mà không thấy vị trí chính xác
    Given F-041 có danh sách thiết bị tổng hợp đã được backend cho phép đọc
    When DEFAULT được hiển thị
    Then thiết bị hiện tại được đánh dấu bằng text
    And mỗi thiết bị chỉ hiển thị lần hoạt động và khu vực gần đúng
    And IP vị trí chính xác raw risk và ID nội bộ không xuất hiện

  Scenario: Revocation is shown while offline
    Given a device or session revocation screen
    When the OFFLINE state is displayed
    Then the copy does not claim the revoke command completed
    And the user receives a safe retry or exit path

  Scenario: Revocation success is only shown after a committed response
    Given an adult confirmed signing out other devices
    When SUCCESS is displayed
    Then the current device is still described as active
    And other devices are described as requiring a new sign-in
    And the visual does not expose an authorization version or audit identifier

  Scenario: Permission denial hides device data
    Given the backend denies the actor or resource
    When PERMISSION_DENIED is displayed
    Then device names activity and coarse area are hidden
    And the user can go back or request help

  Scenario: Destructive confirmation explains the target and safe exit
    Given other devices are selected for sign-out
    When DESTRUCTIVE_CONFIRMATION is displayed
    Then the visual says the current device remains active
    And the user can cancel before a command is sent

  Scenario: Accessibility variants preserve device meaning and action
    Given F-041 has a deterministic device list
    When REDUCED_MOTION or LARGE_TEXT is displayed
    Then device meaning and the primary action remain available
    And no content relies on color alone

  Scenario: User-facing language gate blocks internal vocabulary
    Given a F-041 review candidate
    When visible and accessibility copy is scanned
    Then code operational state role and trace identifiers are absent from the UI
    And each feedback message explains what happened what to do and what changed

  Scenario: FAM-003 follows the approved P0 baseline
    Given ODG-007 and ODG-015 are resolved for baseline 1.1
    When device and session screens are documented
    Then their requirement priority is P0
    And human visual approval remains PENDING until a human review occurs

  # SECURITY_SETTINGS_F042_F044_BEGIN
Scenario: F-042 explains revoke impact before and after confirmation
    Given deterministic device detail data for F-042
    When confirmation destructive confirmation or success is rendered
    Then the target device and sign-in impact are explicit
    And other devices and account data are described as not deleted
    And offline does not claim the command completed

  Scenario: F-044 marks an alert seen without changing device access
    Given deterministic activity data for F-044
    When confirmation or success is rendered
    Then the visual says only the display status changes
    And device access is described as unchanged
    And no unsupported severity or precise location is shown
  # SECURITY_SETTINGS_F042_F044_END
