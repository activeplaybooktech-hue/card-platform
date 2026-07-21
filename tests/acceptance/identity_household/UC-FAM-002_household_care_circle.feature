@UC-FAM-002 @CAP-03 @FAM-002 @P0 @identity-household
Feature: Tạo Household, ChildProfile tối thiểu và quản lý vòng chăm sóc
  Adult quản trị Household bằng account riêng, trong khi ChildProfile là hồ sơ phụ thuộc không đăng nhập.
  Mọi quyền được Core API thực thi theo membership, role, state và ChildProfile scope.
  Các scenario @owner-decision chỉ xác minh gate vẫn đóng, không phê duyệt một default sản phẩm.

  Background:
    Given Core API thực thi authorization ở backend và RLS chỉ là defense-in-depth
    And mỗi adult fixture có một Auth Account riêng và không dùng shared credential
    And ChildProfile fixture không phải Auth User hoặc security principal
    And mọi command có Idempotency-Key và X-Correlation-Id hợp lệ trừ khi scenario nói khác
    And audit append-only và transactional outbox đang khả dụng trừ khi scenario nói khác
    And không decision nào trong OD-002, OD-003, OD-004, OD-005, OD-006, OD-014 hoặc OD-042 được coi là APPROVED
    And ODG-014, ODG-015 và ODG-020 vẫn là governance gap trừ scenario future-contract nói rõ điều kiện hậu phê duyệt

  Rule: Tạo Household và membership khởi tạo phải atomic

    @FAM002-AC-001 @happy-path @transaction
    Scenario: Adult tạo Household thành công đúng một lần
      Given một adult account đã xác thực đủ điều kiện theo policy có phiên bản để tạo Household
      And payload tạo Household thỏa contract đã được phê duyệt tại thời điểm kiểm thử
      When adult gửi command tạo Household
      Then Core API tạo một Household và một membership khởi tạo cho chính adult trong cùng transaction
      And response trả opaque Household ID và aggregate version
      And audit cùng outbox được commit với cùng correlation ID
      And không có membership, ChildProfile hoặc quyền nào cho trẻ được tạo tự động

    @IDEM-001 @idempotency
    Scenario: Retry tạo Household với cùng key và cùng payload trả kết quả trước
      Given command tạo Household đã commit với một Idempotency-Key
      When cùng adult retry cùng key và cùng canonical payload sau timeout
      Then Core API trả cùng Household ID và result đã commit
      And không tạo Household hoặc initial membership thứ hai
      And audit phân biệt original command và idempotent replay

    @IDEM-002 @negative
    Scenario: Cùng key tạo Household nhưng payload khác bị conflict
      Given một Idempotency-Key đã gắn với payload tạo Household đã commit
      When cùng adult gửi payload khác với key đó
      Then Core API từ chối bằng idempotency conflict
      And không thay đổi Household đã tạo
      And response không chứa dữ liệu của Household ngoài quyền actor

    @REC-001 @rollback @negative
    Scenario: Tạo Household rollback khi initial membership hoặc audit thất bại
      Given transaction tạo Household không thể ghi initial membership hoặc audit bắt buộc
      When adult gửi command tạo Household
      Then không có Household mồ côi được commit
      And không có outbox event thành công được dispatch
      And retry cùng Idempotency-Key có thể thực hiện lại an toàn sau recovery

    @FAM002-GAP-001 @contract-gap @negative
    Scenario: Conflict display_name giữa OpenAPI và screen không bị tự giải quyết
      Given OpenAPI hiện yêu cầu display_name nhưng screen catalogue mô tả field này là tùy chọn
      When client gửi command không có display_name trước khi contract conflict được phê duyệt
      Then production enablement bị chặn bởi contract gap
      And hệ thống không tự chèn default display name
      And không Household nào được commit

  Rule: Invite chỉ dành cho adult account riêng và chỉ dùng một lần

    @FAM002-AC-002 @happy-path @invite
    Scenario: Owner gửi lời mời có role và ChildProfile scope rõ ràng
      Given Owner có active membership trong Household A và recent-auth đáp ứng policy hiện hành
      And các ChildProfile được chọn đều active và thuộc Household A
      When Owner gửi lời mời cho một adult recipient với role và explicit scope
      Then Core API lưu invite digest, recipient binding, policy version và server-derived expiry
      And invite ở trạng thái issued nhưng chưa tạo active membership hoặc access
      And recipient nhận được nội dung tối thiểu để xem inviter, role, scope và expiry trước quyết định
      And notification, audit và telemetry không chứa raw token, nickname hoặc ownership secret

    @FAM002-AC-003 @happy-path @invite
    Scenario: Đúng adult recipient chấp nhận lời mời
      Given một invite của Household A còn hiệu lực, chưa dùng, chưa revoke và bound tới adult B
      And adult B đăng nhập bằng account riêng khớp recipient binding
      When adult B chấp nhận invite
      Then Core API consume invite và tạo active membership cùng explicit ChildProfile scope atomically
      And adult B thấy effective role và scope sau commit
      And invite không thể được dùng để tạo membership lần nữa

    @FAM002-AC-004 @alternative @invite @owner-decision @ODG-020 @future-contract
    Scenario: Adult recipient từ chối lời mời sau khi lifecycle được phê duyệt
      Given ODG-020 đã được giải quyết trong một future contract bằng policy có thẩm quyền
      And một invite còn hiệu lực và bound tới adult B
      When adult B chọn decline
      Then invite chuyển sang terminal state do approved policy định nghĩa atomically
      And không membership hoặc access grant nào được tạo
      And UI cung cấp đường thoát về home hoặc account

    @FAM002-AC-005 @happy-path @member-list
    Scenario: Owner hoặc Co-admin xem member và pending invite đúng Household
      Given actor là Owner hoặc Co-admin active của Household A
      And Household A có active member, removed member và pending invite
      When actor mở danh sách thành viên
      Then Core API trả projection theo role với status và effective scope được phép
      And không trả member, invite hoặc ChildProfile của Household khác
      And raw invite token và security credential không có trong response

    @FAM002-AC-006 @security
    Scenario: Lời mời không biến thành shared adult account
      Given Owner mời adult B vào Household A
      When adult B chấp nhận bằng Auth Account riêng
      Then membership tham chiếu adult B chứ không dùng session hoặc credential của Owner
      And mọi hành động sau đó được audit dưới identity của adult B

    @FAM002-AC-007 @negative @recovery
    Scenario: Invite hết hạn theo server policy không thể accept
      Given invite đã tới server-derived expires_at theo policy version đã lưu
      When đúng recipient gửi accept
      Then Core API không tạo membership và trả trạng thái invite không còn hiệu lực
      And UI hướng dẫn recipient yêu cầu invite mới
      And invite cũ vẫn auditable và không được kéo dài bằng client clock

    @FAM002-AC-008 @negative @recovery @owner-decision @ODG-020 @future-contract
    Scenario: Invite bị thu hồi theo approved lifecycle không thể accept
      Given ODG-020 đã được giải quyết trong một future contract bằng policy có thẩm quyền
      And Owner hoặc Co-admin có quyền đã revoke một invite chưa dùng theo policy đó
      When recipient mở link cũ và gửi accept
      Then Core API không tạo membership hoặc scope
      And response không lộ dữ liệu Household ngoài thông tin tối thiểu
      And UI hướng dẫn xin invite mới nếu phù hợp

    @FAM002-AC-009 @negative @replay
    Scenario: Invite đã accept bị replay không tạo quyền lần hai
      Given invite đã được consume để tạo membership cho adult B
      When token hoặc accept command bị replay
      Then Core API trả terminal/idempotent result phù hợp mà không tạo membership hay scope thứ hai
      And một security/audit signal ghi nhận replay không chứa raw token

    @FAM002-AC-010 @negative-security
    Scenario: Account khác recipient không thể accept invite
      Given invite của Household A bound tới adult B
      And adult C đăng nhập bằng account riêng khác adult B
      When adult C gửi accept với invite reference đó
      Then Core API từ chối ở backend và không consume invite
      And response generic không xác nhận adult B hoặc Household A tồn tại
      And denial được audit với correlation ID

    @FAM002-AC-011 @negative-security @anti-enumeration
    Scenario: Invite unknown hoặc sai chữ ký có phản hồi không dò được account
      Given attacker có một token unknown hoặc sai chữ ký
      When attacker gửi accept nhiều lần trong giới hạn kiểm thử
      Then Core API không đọc trả member list, recipient identifier hoặc Household metadata
      And lỗi có ý định thông điệp generic như invite không khả dụng
      And rate-limit và risk telemetry áp dụng mà không dùng IP hoặc GPS làm bằng chứng duy nhất

    @FAM002-AC-012 @recovery @provider-failure @owner-decision @ODG-020
    Scenario: Notification provider timeout không tạo invite hoặc membership trùng
      Given invite đã commit nhưng notification provider timeout
      When delivery worker retry cùng event ID
      Then không membership hoặc access nào được tạo chỉ từ delivery attempt
      And resend hoặc tạo token mới bị chặn cho tới khi ODG-020 có approved policy
      And inviter thấy trạng thái delivery không thành công và recovery decision-gated thay vì success giả

    @FAM002-AC-015 @invite @revocation @owner-decision @ODG-020
    Scenario: Thu hồi invite chưa dùng bị chặn khi lifecycle còn là gap
      Given actor có invite_members permission và recent-auth đáp ứng policy
      And invite đang issued trong cùng Household và chưa được consume
      When actor revoke invite với expected version hiện tại
      Then backend chặn production mutation vì ODG-020 vẫn là GAP
      And invite state, membership và access giữ nguyên
      And audit tham chiếu ODG-020 mà không coi semantics revoke là APPROVED

    @IDEM-003 @idempotency @invite
    Scenario: Retry accept cùng key trả cùng membership
      Given accept invite đã commit cho adult B với một Idempotency-Key
      When adult B retry cùng key và cùng payload
      Then Core API trả cùng membership ID và effective scope
      And không phát domain side effect lần hai

    @IDEM-004 @idempotency @invite @owner-decision @ODG-020 @future-contract
    Scenario: Cùng accept key nhưng action hoặc payload khác bị conflict
      Given ODG-020 đã được giải quyết nếu action decline hoặc revoke được dùng
      And một Idempotency-Key đã dùng để accept invite
      When actor dùng key đó để decline, revoke hoặc đổi payload
      Then Core API từ chối idempotency conflict
      And terminal invite state không bị đảo ngược

  Rule: Role, revoke và self-leave tuân backend policy và không làm thay ownership

    @FAM002-AC-013 @happy-path @role
    Scenario: Owner đổi role của member không phải Owner với expected version mới nhất
      Given action matrix trong policy fixture yêu cầu recent-auth cho role change
      And Owner có recent-auth hợp lệ và target là active non-Owner member trong Household A
      And role đích được canonical permission policy cho phép
      When Owner gửi role change với expected membership version hiện tại
      Then Core API commit role và aggregate version mới cùng audit/outbox
      And mọi request tiếp theo của member dùng effective role mới
      And OwnershipRight không bị chuyển hoặc xóa

    @FAM002-AC-016 @happy-path @revocation
    Scenario: Owner thu hồi Caregiver có hiệu lực ở server sau commit
      Given Caregiver B đang active trong Household A và có scoped access
      And action matrix trong policy fixture yêu cầu recent-auth cho member revocation
      And Owner đã hoàn tất recent-auth hợp lệ
      When Owner revoke membership của B
      Then membership, scope và revocation version được commit atomically
      And mọi online request hoặc refresh tiếp theo của B vào Household A bị từ chối
      And revocation event được retry tới session, offline và entitlement consumers
      And OwnershipRight của bất kỳ adult nào không bị sửa

    @FAM002-AC-017 @self-leave @owner-decision @ODG-014
    Scenario: Caregiver self-leave bị chặn khi governance policy còn là gap
      Given Caregiver B có active membership trong Household A
      When B gửi self-leave bằng chính account của B
      Then backend chặn production mutation vì ODG-014 vẫn là GAP
      And membership, ChildProfile scope, session và offline state không bị tự thay đổi
      And audit tham chiếu ODG-014 mà không tự chọn notice, side effect hoặc rejoin behavior

    @IDEM-005 @idempotency @revocation
    Scenario: Retry admin revoke terminal không hồi sinh membership
      Given membership đã ở terminal removed
      When cùng admin revoke command được retry với cùng key và payload
      Then Core API trả terminal result đã commit
      And không tạo duplicate revocation side effect

  Rule: ChildProfile tối thiểu không có login và chỉ được truy cập theo scope

    @FAM002-AC-019 @happy-path @child-profile
    Scenario: Owner hoặc Co-admin tạo ChildProfile tối thiểu
      Given actor là Owner hoặc Co-admin active của Household A
      And payload có age_band, language_mode hợp lệ và nickname tùy chọn
      When actor gửi create ChildProfile
      Then Core API tạo một profile active trong Household A với opaque ID
      And profile không có auth user ID, credential, login route hoặc security role
      And audit/outbox không chứa nickname hoặc raw child payload

    @FAM002-AC-020 @happy-path @child-profile
    Scenario: Owner hoặc Co-admin sửa ChildProfile active
      Given actor có manage_child_profiles trong Household A
      And ChildProfile đang active với expected version hiện tại
      When actor đổi một field tối thiểu được phép
      Then Core API commit version mới và audit before-after field categories
      And lịch sử không bị update đè hoặc gắn chẩn đoán cho trẻ

    @FAM002-AC-021 @validation @negative
    Scenario Outline: Thiếu field tối thiểu không lưu partial ChildProfile
      Given actor có quyền tạo ChildProfile trong Household A
      And payload thiếu hoặc có <field> không hợp lệ
      When actor gửi create ChildProfile
      Then Core API trả CHILD_PROFILE_MINIMUM_DATA hoặc validation error đã version hóa
      And không ChildProfile partial nào được commit
      And UI đưa focus tới field cần sửa

      Examples:
        | field         |
        | age_band      |
        | language_mode |

    @FAM002-AC-022 @privacy @negative-security
    Scenario Outline: Payload chứa dữ liệu trẻ bị cấm bị từ chối toàn bộ
      Given actor có quyền tạo hoặc sửa ChildProfile
      And payload chứa <prohibited_field>
      When command tới Core API
      Then Core API từ chối toàn payload trước persistence
      And database, audit, log, outbox và telemetry không lưu giá trị bị cấm

      Examples:
        | prohibited_field       |
        | exact_date_of_birth    |
        | child_photo_or_video   |
        | child_voice_or_biometric |
        | diagnosis_or_school    |
        | precise_location       |
        | free_text_child_profile |

    @FAM002-AC-024 @security @child-non-auth
    Scenario: Không thể tạo credential hoặc session cho ChildProfile
      Given một ChildProfile active tồn tại trong Household A
      When client hoặc service cố dùng ChildProfile ID làm login subject hoặc entitlement principal
      Then backend từ chối yêu cầu
      And không auth user, token, session hoặc ownership record được tạo cho trẻ
      And security denial được audit

    @FAM002-AC-025 @happy-path @child-scope
    Scenario: Owner cấp một tập ChildProfile rõ ràng cho Caregiver
      Given Caregiver B active trong Household A
      And ChildProfile X và Y active trong Household A
      When Owner lưu scope chỉ gồm ChildProfile X với expected version hiện tại
      Then B có thể đọc và dùng X trong permission downstream được cấp
      And B không thể đọc hoặc dùng Y
      And response trả effective scope chứ không dựa UI hiding

    @FAM002-AC-026 @happy-path @child-scope @revocation
    Scenario: Owner thu hồi một ChildProfile khỏi scope nhưng giữ membership
      Given Caregiver B có scope tới ChildProfile X và Y
      When Owner lưu scope mới chỉ còn Y
      Then backend từ chối mọi request mới của B tới X
      And membership của B và access tới Y vẫn active
      And scope change được audit và phát outbox một lần

    @FAM002-AC-027 @privacy @least-privilege
    Scenario: Mời Caregiver không tự động chia sẻ mọi ChildProfile
      Given Household A có nhiều ChildProfile active
      When Owner gửi hoặc adult accept invite không có một explicit all-child grant đã được policy phê duyệt
      Then backend không suy ra scope tới tất cả ChildProfile
      And UI yêu cầu scope rõ hoặc biểu diễn scope rỗng theo contract đã duyệt

    @FAM002-GAP-002 @contract-gap @validation
    Scenario: language_mode requiredness conflict không bị client tự mặc định
      Given business rule yêu cầu language_mode nhưng OpenAPI hiện không đánh dấu required
      When payload thiếu language_mode trước khi contract được sửa và phê duyệt
      Then production contract gate từ chối tự suy diễn default
      And không ChildProfile được commit với hành vi không truy vết

  Rule: Backend authorization và cô lập Household áp dụng cho mọi đường gọi

    @SEC-001 @TEST-FAM-001 @negative-security @isolation
    Scenario Outline: Adult của Household B không thể đọc hoặc sửa Household A
      Given adult B chỉ có active membership trong Household B
      When B gọi <action> với Household A hoặc resource thuộc Household A
      Then Core API trả FAMILY_ACCESS_DENIED hoặc generic not-found theo security contract
      And không field của Household A, member, invite hoặc ChildProfile bị lộ
      And denial có correlation ID trong audit

      Examples:
        | action                    |
        | list members              |
        | invite member             |
        | change role               |
        | revoke member             |
        | read ChildProfile         |
        | change ChildProfile scope |
        | archive ChildProfile      |

    @SEC-002 @negative-security @role
    Scenario Outline: Caregiver không thể thực hiện hành động quản trị dù client hiện control
      Given Caregiver B active trong Household A
      When B gọi trực tiếp backend để <admin_action>
      Then backend từ chối bằng FAMILY_ACCESS_DENIED
      And không domain row, audit success hoặc outbox success nào được tạo

      Examples:
        | admin_action          |
        | send invite           |
        | change member role    |
        | revoke another member |
        | create ChildProfile   |
        | edit ChildProfile     |
        | change child scope    |

    @SEC-003 @negative-security @role
    Scenario: Co-admin LIMITED không được hiểu thành quyền Owner
      Given Co-admin B active trong Household A
      And canonical policy chưa phê duyệt hành động Owner-only đang được yêu cầu
      When B cố nâng mình hoặc người khác thành Owner hay thay đổi Owner
      Then backend deny hoặc decision-gate command
      And UI visibility không ảnh hưởng quyết định backend
      And audit tham chiếu permission gap và OD-005

    @SEC-004 @privacy @projection
    Scenario: Member list dùng field-level projection theo role
      Given Caregiver B được phép xem self membership trong Household A
      When B yêu cầu member list hoặc Household detail
      Then response chỉ chứa projection được role policy cho phép
      And không chứa contact, invite recipient, ChildProfile scope hoặc security metadata không cần thiết của người khác

    @SEC-005 @negative-security @child-scope
    Scenario: Caregiver không thể đoán ChildProfile ID ngoài scope
      Given Caregiver B chỉ có scope tới ChildProfile X
      And ChildProfile Y thuộc cùng Household nhưng ngoài scope
      When B gửi opaque ID của Y tới query hoặc downstream command
      Then backend từ chối mà không xác nhận profile Y tồn tại
      And RLS defense-in-depth cũng không cho đọc Y

    @SEC-006 @negative-security @child-scope
    Scenario Outline: Scope mutation không chấp nhận profile không hợp lệ
      Given Owner đang sửa scope của Caregiver B trong Household A
      And request chứa <invalid_profile>
      When Owner lưu scope
      Then toàn scope command bị từ chối và effective scope cũ giữ nguyên
      And không cross-Household relation nào được commit

      Examples:
        | invalid_profile                   |
        | ChildProfile của Household B      |
        | ChildProfile đã archive           |
        | ChildProfile không tồn tại        |
        | duplicate ChildProfile identifier |

    @SEC-007 @negative-security @recent-auth
    Scenario: Session hợp lệ nhưng không recent không thể thực hiện action nhạy cảm
      Given actor có role phù hợp nhưng recent-auth không đáp ứng action policy
      When actor gửi invite, role change, revoke, scope change hoặc archive command chịu step-up
      Then Core API trả AUTH_RECENT_LOGIN_REQUIRED trước mutation
      And successful step-up phải bind actor, action, Household, resource và nonce mới
      And replay challenge cũ không cho phép command

    @SEC-008 @negative-security @confused-deputy
    Scenario: Client claim giả mạo role hoặc Household không thay backend authorization
      Given Caregiver sửa client payload hoặc token-local state để tự nhận là Owner
      When request tới Core API
      Then Core API tính quyền từ authoritative membership state
      And từ chối action Owner-only
      And không tin family_id, role hoặc recent-auth flag do client tự khai

    @SEC-009 @negative-security @service-identity @ai-governance
    Scenario Outline: Service hoặc AI identity không thể quản trị Household bằng shared admin key
      Given <identity> không phải authorized adult actor của Household A
      When identity gọi invite, role, revoke, profile hoặc scope mutation
      Then least-privilege backend policy từ chối
      And không approval, publish, ownership hoặc Household mutation nào được cấp

      Examples:
        | identity                     |
        | AI Agent service             |
        | notification delivery service |
        | unrelated worker service     |
        | client-held service-role key |

    @SEC-010 @negative-security @child-non-auth
    Scenario: Token giả mang ChildProfile subject không được coi là adult member
      Given attacker trình token có subject bằng một ChildProfile ID
      When token được dùng gọi Household API
      Then authentication hoặc authorization fail closed
      And response không lộ Household của ChildProfile

    @SEC-011 @negative-security @support
    Scenario: Support không trực tiếp đổi Owner hoặc membership ngoài workflow
      Given Support actor đang xử lý case liên quan Household A
      When Support gọi trực tiếp role, revoke hoặc Owner transition command của UC này
      Then backend từ chối
      And succession hoặc override chỉ có thể đi qua workflow riêng đã được PO phê duyệt

    @SEC-012 @negative-security @ownership
    Scenario: Public Card ID không cấp membership hoặc Owner authority
      Given adult có một public QR hoặc Data Matrix ID của sản phẩm
      When adult dùng ID đó làm bằng chứng để accept invite, đổi Owner hoặc đọc Household
      Then backend không cấp membership, ownership hoặc access
      And không Household data bị lộ

  Rule: Concurrency dùng conditional transition và optimistic version

    @CON-001 @concurrency @owner-decision
    Scenario: Hai create Household đồng thời tuân policy thay vì hard-code số lượng
      Given approved server policy tại thời điểm test cho phép actor tạo thêm N Household
      When N cộng một create command hợp lệ chạy đồng thời với các key khác nhau
      Then không quá N command commit
      And loser nhận conflict hoặc limit theo cùng policy version
      And không transaction nào tạo Household mồ côi

    @CON-002 @concurrency @quota
    Scenario: Invite hoặc accept đồng thời tại quota boundary chỉ cho số winner hợp lệ
      Given Household còn một slot theo approved caregiver policy
      When hai invite accept hợp lệ cạnh tranh cho slot cuối
      Then chỉ một membership mới commit
      And command thua nhận FAMILY_MEMBER_LIMIT và có recovery
      And quota không được tính từ cache UI

    @CON-003 @concurrency @invite @owner-decision @ODG-020 @future-contract
    Scenario: Accept cạnh tranh với revoke hoặc expire chỉ có một terminal state
      Given ODG-020 đã được giải quyết trong một future contract cho revoke/race semantics
      And invite đang issued gần expiry và có revoke command đồng thời
      When accept, revoke hoặc expire cạnh tranh trên cùng invite version
      Then conditional transition chỉ commit một terminal state
      And membership chỉ tồn tại nếu accept là winner hợp lệ trước server expiry
      And loser nhận current safe state mà không lộ PII

    @CON-004 @concurrency @replay
    Scenario: Hai accept đồng thời tạo tối đa một membership
      Given một one-time invite hợp lệ cho adult B
      When hai accept command đồng thời dùng token đó
      Then một consume transition thắng
      And chỉ một effective membership và scope tồn tại
      And command còn lại là replay/idempotent/conflict, không phải success side effect mới

    @CON-005 @concurrency @role @revocation
    Scenario: Role change cạnh tranh với revoke không hồi sinh member
      Given membership B active ở version V
      When role change và revoke cùng gửi expected version V
      Then chỉ một command commit tại V cộng một
      And nếu revoke thắng thì role retry không chuyển membership về active
      And client phải reload current version trước hành động tiếp theo

    @CON-006 @concurrency @child-scope @archive @owner-decision @ODG-015 @future-contract
    Scenario: Scope update cạnh tranh với ChildProfile archive không tạo dangling grant
      Given ODG-015 đã được giải quyết trong một future contract cho archive và scope side effects
      And ChildProfile X active và đang được thêm vào scope ở version hiện tại
      When scope update và archive cạnh tranh
      Then transaction guards không để effective scope tham chiếu profile archived
      And loser nhận conflict và recovery reload
      And audit thể hiện winner và version order

    @CON-007 @concurrency @child-profile @archive @owner-decision @ODG-015 @future-contract
    Scenario: Hai sửa hoặc archive ChildProfile không last-write-wins
      Given ODG-015 đã được giải quyết trong một future contract nếu một command là archive
      And ChildProfile X active ở version V
      When hai command khác payload cùng gửi expected version V
      Then một command commit và command kia nhận version conflict
      And response conflict trả current version tối thiểu không chứa raw child data

    @CON-008 @concurrency @self-leave @revocation @owner-decision @ODG-014 @future-contract
    Scenario: Self-leave cạnh tranh admin revoke tạo một terminal membership
      Given ODG-014 đã được giải quyết trong một future contract cho self-leave và side effects
      And Caregiver B active ở version V
      When B self-leave đồng thời Owner revoke B
      Then một removal transition commit
      And side effect revocation downstream chỉ được áp dụng một lần theo event ID
      And audit vẫn ghi cả attempt và terminal winner

  Rule: Owner Decision còn mở phải chặn default production

    @FAM002-ODGATE-001 @owner-decision @recent-auth
    Scenario: Exact recent-auth TTL không được lấy từ đề xuất làm default
      Given OD-002 vẫn OPEN
      When requirement hoặc client cần exact TTL cho invite, role, revoke, leave hoặc archive
      Then TTL phải được đọc từ policy đã được PO và Security phê duyệt
      And không hard-code các số trong Owner Decision Gap
      And action không có approved policy phải fail closed

    @FAM002-ODGATE-002 @owner-decision @quota
    Scenario: Quota Caregiver và pending invite không được tự chốt
      Given OD-004 vẫn OPEN
      When Household chạm một ngưỡng chỉ tồn tại trong baseline đề xuất
      Then production logic không coi ngưỡng đó là approved quota
      And invite/accept feature gate chờ policy có phiên bản
      And không Owner Decision nào đổi sang APPROVED qua test này

    @FAM002-ODGATE-003 @owner-decision @owner-transition @ODG-014
    Scenario: Owner muốn rời hoặc tạo thêm Owner bị chặn
      Given OD-005 vẫn OPEN và actor hiện là Owner
      When actor self-leave, tự hạ role hoặc nâng member khác thành Owner
      Then Core API không commit Owner hoặc Household transition
      And Household không rơi vào trạng thái không có accountable adult do hệ thống tự suy diễn
      And audit tham chiếu OD-005 và cung cấp recovery không giả định successor

    @FAM002-ODGATE-004 @owner-decision @succession
    Scenario: Mất account Owner không cho Support tự chọn successor
      Given OD-006 vẫn OPEN và Owner không truy cập được account
      When Co-admin hoặc Support yêu cầu chuyển Owner
      Then UC này không thay Owner, ownership, session hoặc offline license
      And request được handoff tới recovery/succession workflow sau khi policy được phê duyệt
      And public Card ID hoặc một contact method không đủ làm bằng chứng

    @FAM002-ODGATE-005 @owner-decision @archive @privacy @ownership @ODG-015
    Scenario: Archive hoặc account deletion impact không được tự quyết
      Given ChildProfile archive semantics, OD-014, OD-042 hoặc ODG-003 chưa được giải quyết
      When command có thể xóa history, scope, Household hoặc OwnershipRight
      Then Core API không hard-delete hoặc transfer dữ liệu/quyền theo default tự đặt
      And chỉ archive marker hoặc transition đã được policy phê duyệt mới có thể commit
      And legal hold, entitlement và deletion được handoff tới Use Case owner tương ứng

    @FAM002-AC-018 @owner-decision @owner-leave @ODG-014
    Scenario: UI Owner leave có recovery nhưng không giả success
      Given Owner mở action rời Household khi OD-005 và OD-006 chưa chốt
      When Owner xác nhận muốn rời
      Then UI hiển thị trạng thái decision-gated và đường recovery/support phù hợp
      And không ẩn lỗi, tự chọn Co-admin hay xóa Household
      And backend state giữ nguyên

    @FAM002-AC-023 @owner-decision @child-profile @archive @ODG-015
    Scenario: Archive ChildProfile chỉ bật sau khi semantics được duyệt
      Given Owner hoặc Co-admin có permission nhưng archive policy chưa được PO và Privacy duyệt
      When actor gửi archive ChildProfile
      Then backend chặn production mutation và ghi ODG-015 decision-gate audit
      And không hard-delete profile, history hoặc scope
      And UI giải thích rằng dữ liệu chưa thay đổi

    @FAM002-ODGATE-006 @owner-decision @child-profile @restore @ODG-015
    Scenario: Restore ChildProfile phải fail closed khi lifecycle chưa được duyệt
      Given ChildProfile đang có archive marker và ODG-015 vẫn là GAP
      When Owner hoặc Co-admin gửi restore command trước contract lifecycle có thẩm quyền
      Then backend trả TBD_CHILD_PROFILE_RESTORE_BLOCKED và giữ profile ở trạng thái ARCHIVED
      And không membership scope, child history hoặc downstream access nào được tự khôi phục
      And audit ghi decision gate mà không chứa child content

  Rule: Failure, retry và degraded mode phải có recovery an toàn

    @REC-002 @offline @recovery
    Scenario Outline: Offline không queue optimistic mutation quản trị
      Given Family App không có kết nối tới authoritative Core API
      When authorized adult cố <command>
      Then UI vô hiệu hoặc fail command với recovery thử lại khi online
      And client không tự cấp role, membership, ChildProfile hoặc scope local
      And cached view nếu có không được coi là authorization authority

      Examples:
        | command             |
        | create Household    |
        | send invite         |
        | accept invite       |
        | change role         |
        | revoke member       |
        | edit ChildProfile   |
        | change child scope  |

    @REC-003 @timeout @idempotency
    Scenario: Timeout sau commit được recovery bằng cùng key
      Given Core API đã commit một command nhưng response bị mất
      When client retry cùng Idempotency-Key, canonical payload và actor
      Then client nhận durable result trước đó
      And không duplicate audit success, outbox side effect hoặc aggregate row

    @REC-004 @audit @rollback @negative
    Scenario Outline: Audit hoặc outbox bắt buộc không khả dụng làm mutation fail closed
      Given <dependency> không thể ghi trong transaction
      When adult gửi một privileged Household mutation
      Then domain mutation rollback
      And response có recovery retry cùng key
      And operator alert không chứa invite token hoặc child PII

      Examples:
        | dependency          |
        | append-only audit   |
        | transactional outbox |

    @REC-005 @revocation @degraded
    Scenario: Consumer revocation lỗi không mở lại membership
      Given membership revoke đã commit và một downstream consumer đang unavailable
      When outbox delivery thất bại tạm thời
      Then authoritative server membership vẫn removed
      And outbox retry cùng event ID cho tới success hoặc alert threshold
      And Core API không rollback để cấp lại online access

    @REC-006 @validation @recovery
    Scenario: Version conflict trả recovery không ghi đè thay đổi mới
      Given client giữ stale version của member, scope hoặc ChildProfile
      When client gửi update
      Then Core API trả conflict cùng current opaque version
      And UI cho reload, so sánh field category và resubmit có chủ ý
      And payload stale không được auto-merge vào role hoặc scope

  Rule: Audit, telemetry, privacy và accessibility cung cấp bằng chứng kiểm thử

    @AUD-001 @audit @evidence
    Scenario Outline: Mọi privileged mutation có audit và outbox tương ứng
      Given authorized adult hoàn tất <mutation>
      When transaction commit
      Then audit chứa actor/service identity, action, opaque target, before-after version, policy version, outcome và correlation ID
      And outbox event có event ID và aggregate ordering key
      And audit không thể bị app hoặc AI Agent sửa hay xóa

      Examples:
        | mutation                  |
        | create Household          |
        | issue invite              |
        | accept invite             |
        | change member role        |
        | revoke or leave membership |
        | create or edit ChildProfile |
        | change ChildProfile scope |

    @AUD-002 @audit @negative-security
    Scenario: Authorization denial và replay có audit tối thiểu không lộ dữ liệu
      Given actor gửi cross-Household, wrong-role hoặc replay request
      When backend từ chối
      Then audit ghi actor, action category, target hash, reason category và correlation ID
      And audit không chứa raw token, full recipient contact, nickname hoặc target payload

    @OBS-001 @observability @correlation
    Scenario: Correlation context nối request, transaction và event
      Given một Household command hợp lệ
      When command đi qua Core API, audit, outbox và consumer
      Then cùng correlation/causation chain có thể truy vết end-to-end
      And thiếu X-Correlation-Id ở command bị fail closed theo contract đã sửa

    @OBS-002 @privacy @telemetry
    Scenario: Telemetry không chứa child PII, invite secret hoặc advertising profile
      Given Household, invite và ChildProfile actions đã phát sinh telemetry
      When privacy test quét log, trace, metric label và analytics payload
      Then không có nickname, exact age/date, raw ChildProfile payload, email, phone, invite token hoặc ownership secret
      And không signal nào tạo child score, ranking, diagnosis hoặc behavioral advertising profile

    @PRIV-001 @privacy @data-minimization
    Scenario: Recipient chỉ thấy dữ liệu cần thiết trước accept
      Given adult B mở invite hợp lệ nhưng chưa là member
      When invite detail được render
      Then B chỉ thấy inviter label tối thiểu, proposed role/scope và expiry cần cho quyết định
      And B không thấy member list, child nickname/history, entitlement secret hoặc security metadata

    @PRIV-002 @privacy @no-advertising
    Scenario: ChildProfile và session data không được xuất sang quảng cáo
      Given ChildProfile và Household data tồn tại
      When data egress và analytics destinations được kiểm tra
      Then không destination quảng cáo hoặc data-sale nào nhận child_profile hoặc session data
      And mọi optional analytics tuân consent/retention policy đã được duyệt

    @A11Y-001 @accessibility @wcag
    Scenario Outline: Household management có screen-reader và keyboard parity
      Given adult dùng <assistive_mode>
      When adult tạo Household, xem invite, đổi scope hoặc xử lý validation error
      Then role, scope, expiry, status và destructive consequence có accessible name/state
      And focus tới error summary hoặc field lỗi rồi quay lại control gây lỗi
      And kết quả backend không khác người dùng pointer/touch

      Examples:
        | assistive_mode          |
        | screen reader           |
        | keyboard or switch      |
        | voice control           |

    @A11Y-002 @accessibility @wcag
    Scenario: Large text và reduced motion không che action hoặc recovery
      Given adult bật large text và reduced motion
      When màn hình member, invite, ChildProfile hoặc scope ở loading, conflict, error hoặc success
      Then nội dung reflow không che role/scope/confirm/retry controls
      And trạng thái không chỉ được truyền bằng màu hoặc animation
      And touch targets chính đáp ứng baseline 48dp

    @SAFE-001 @child-safety @no-runtime-ai @no-autoplay
    Scenario: Household action không gọi AI runtime hoặc tự vào Play Mode
      Given adult hoàn tất invite, role, scope hoặc ChildProfile action
      When UI chuyển màn sau success
      Then không generative provider nào được gọi
      And không episode nào autoplay hoặc bỏ qua caregiver action
      And nếu downstream bắt đầu nội dung động thì SCREEN_HANDOFF vẫn là state bắt buộc của Use Case Play tương ứng
