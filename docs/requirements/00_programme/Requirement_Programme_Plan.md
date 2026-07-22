# Kế hoạch Chương trình Yêu cầu Chức năng

## Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Chương trình | Nền tảng Thẻ Tri thức Động Số–Vật lý |
| Loại tài liệu | BA / chương trình xây dựng yêu cầu chức năng |
| Trạng thái | `PROGRAMME_BASELINE_DRAFT` |
| Phạm vi | Lập kế hoạch chương trình, truy vết và tích hợp chuẩn UI/UX Active Playbook Calm Wonder |
| Cổng hiện tại | Cổng Quyết định của Product Owner / Rà soát Chương trình Yêu cầu / Rà soát trực quan bởi con người |
| Đường cơ sở sản phẩm | Final Production Pack |
| Đường cơ sở thiết kế | Active Playbook Calm Wonder — “Tin cậy trước, kỳ diệu sau” |
| Yêu cầu chi tiết theo module | Chỉ được tạo trong task module được duyệt; nếu có giao diện thì tự động bao gồm bộ deliverable màn hình liên quan |

## 1. Mục đích

Chương trình này quy định cách xây dựng yêu cầu chức năng chi tiết, có thể kiểm thử và truy vết cho toàn bộ nền tảng. Chương trình thiết lập danh mục capability, feature và Use Case; các file yêu cầu và Gherkin dự kiến; quan hệ phụ thuộc; mức bao phủ nguồn; khoảng trống Quyết định của Product Owner (Owner Decision); cùng các cổng rà soát.

Chương trình không phê duyệt hành vi sản phẩm, không thay thế Product Owner và không triển khai code production. Việc tích hợp chuẩn thiết kế ở đây chỉ đặt nghĩa vụ cho các task requirement tương lai; không tự triển khai hàng loạt màn hình, không tự phê duyệt visual và không biến prototype BA thành implementation production.

## 2. Thẩm quyền biên soạn và xử lý xung đột

Áp dụng thứ tự thẩm quyền theo từng loại thông tin:

1. `AGENTS.md` và `docs/requirements/AGENTS.md` quy định phạm vi biên soạn, các nguyên tắc không được đánh đổi và các file được phép sửa.
2. Final Production Pack quy định ý định sản phẩm hiện hành và đường cơ sở về mức sẵn sàng.
3. Một Owner Decision hoặc ADR chỉ có thẩm quyền khi trạng thái được ghi rõ là `APPROVED`.
4. Danh mục Business Rule, Role/Permission, đặc tả màn hình, State Transition và Error Catalogue có thẩm quyền đối với chiều chức năng tương ứng.
5. OpenAPI đã đánh phiên bản, JSON Schema và Event Catalogue có thẩm quyền đối với giao diện, trường dữ liệu và cơ chế chuyển giao sự kiện có thể đọc bằng máy, với điều kiện phải được đối soát với hành vi sản phẩm đã phê duyệt.
6. Data Dictionary quy định quyền sở hữu miền dữ liệu và các bất biến đã nêu.
7. Test và tài liệu truy vết là bằng chứng xác minh; dữ liệu fixture không tạo ra hành vi sản phẩm.
8. API Gap Matrix, migration, RLS, seed, sơ đồ và bản mô tả task Codex là đầu vào chẩn đoán hoặc triển khai. Các nguồn này không được dùng để tự đóng Quyết định của Product Owner.

### 2.1 Thứ tự source of truth cho màn hình và bằng chứng trực quan

Chuẩn thiết kế không được ghi đè business rule, permission, privacy, security hoặc Owner Decision. Với mỗi màn hình/trạng thái, áp dụng thứ tự sau:

1. Functional Requirement và Use Case đã được người có thẩm quyền duyệt.
2. Business Rule, Permission Matrix, State/Error Catalogue và Owner Decision đã được duyệt.
3. `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md`, design token canonical và brand asset đã được cung cấp.
4. Prototype/component chạy được, dùng fixture xác định và không dùng dữ liệu production.
5. Screenshot PNG được render xác định từ chính prototype/component đó.
6. Visual regression/golden baseline chỉ sau khi có phê duyệt trực quan của con người và bằng chứng người duyệt.

Ảnh UI tạo sinh độc lập không phải source of truth. Nếu được task cho phép dùng làm ý tưởng, ảnh đó phải nằm ngoài acceptance evidence, mang trạng thái `CONCEPT_ONLY` và không được dùng để nghiệm thu implementation.

Nếu các nguồn có thẩm quyền mâu thuẫn và chưa có quyết định đã phê duyệt để xử lý, requirement phải ghi `[OWNER DECISION REQUIRED]`. Giả thuyết làm việc tạm thời phải ghi `[ASSUMPTION]` và không được trình bày như hành vi đã phê duyệt.

## 3. Phạm vi được phép

Công việc của chương trình chỉ được tạo hoặc cập nhật trong:

- `docs/requirements/**`
- `docs/decisions/**`
- `docs/traceability/**`
- `docs/reviews/**`
- `tests/acceptance/**`

Phạm vi tích hợp UI/UX đã được duyệt cho task hiện tại còn bao gồm:

- `docs/design/**`;
- `design/brand/**` và `design/tokens/**`;
- `templates/**`;
- `.agents/skills/active-playbook-screen-design/**`;
- root `AGENTS.md` trong đúng block marker và root `Codex_UI_UX_Master_Prompt.md`.

Trong task requirement module tương lai có UI, artefact của màn hình được tạo/cập nhật tại `docs/design/**`, `docs/traceability/**` và `tests/acceptance/**`. Brand, token, Skill và template là nguồn chỉ đọc, trừ khi task phê duyệt riêng việc bảo trì chuẩn. Không ngoại lệ nào ở đây cho phép sửa code, component, contract, migration, RLS hoặc hạ tầng production.

Đường cơ sở programme vẫn gồm mười artefact đã được duyệt. Phạm vi tích hợp hiện tại bổ sung design standard, template, backlog và traceability trực quan mà không thay Capability Map, Feature Map hoặc Use Case Index. Không tạo requirement module chi tiết, file Gherkin thực thi hay hàng loạt prototype/screenshot trong bước tích hợp chuẩn này.

### 3.1 Mười artefact đầu ra

| STT | Đường dẫn | Mục đích |
|---:|---|---|
| 1 | `docs/requirements/00_programme/Requirement_Programme_Plan.md` | Quy định phạm vi, phương pháp, governance, gate và stop condition |
| 2 | `docs/requirements/00_programme/Capability_Map.csv` | Ánh xạ 20 capability tới feature, Use Case và module |
| 3 | `docs/requirements/00_programme/Feature_Map.csv` | Danh mục feature nguồn và feature suy dẫn ở cấp chương trình |
| 4 | `docs/requirements/00_programme/Use_Case_Index.csv` | Inventory Use Case và các file requirement/Gherkin/task dự kiến |
| 5 | `docs/requirements/00_programme/Requirement_Dependency_Map.md` | Quan hệ phụ thuộc, decision gate và trình tự biên soạn |
| 6 | `docs/requirements/00_programme/Requirement_Coverage_Matrix.csv` | Kiểm tra coverage theo miền, capability, feature, Use Case, journey, module, role và catalogue nguồn |
| 7 | `docs/requirements/00_programme/Functional_Requirement_Template.md` | Mẫu bắt buộc cho requirement chi tiết ở task tương lai |
| 8 | `docs/decisions/Owner_Decision_Gaps.csv` | Giữ 70 Owner Decision nguồn và các decision gap mới mà không tự chốt |
| 9 | `docs/traceability/Initial_Traceability_Matrix.csv` | Seed traceability từ nguồn tới Use Case, contract, test và artefact dự kiến |
| 10 | `docs/reviews/Requirement_Programme_Review.md` | Self-review sáu chiều và phán quyết có điều kiện |

### 3.2 Artefact UI/UX đồng hành

- `docs/design/ACTIVE_PLAYBOOK_CALM_WONDER_DESIGN_STANDARD.md`: chuẩn tâm lý–thị giác chính thức.
- `docs/design/SCREEN_DESIGN_DELIVERABLE_CONTRACT.md`: hợp đồng đầu ra của từng màn hình.
- `docs/design/SCREEN_REQUIREMENT_TEMPLATE.md`: mẫu chi tiết ở cấp màn hình.
- `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv`: backlog visual, trạng thái render, blocker và người rà soát.
- `docs/traceability/Screen_Visual_Traceability.csv`: truy vết chi tiết từ Use Case đến bằng chứng trực quan.
- `.agents/skills/active-playbook-screen-design/`: quy trình bắt buộc khi task tạo hoặc sửa màn hình/trạng thái.
- `design/brand/` và `design/tokens/`: asset và token canonical; không phải nguồn quyết định hành vi nghiệp vụ.

Khi một Functional Requirement có bất kỳ màn hình hoặc trạng thái người dùng/người vận hành nào, task requirement phải tự động đọc và áp dụng các artefact trên. Không cần người giao task nhắc lại nghĩa vụ UI/UX; tuy nhiên plan-only gate và cổng phê duyệt trực quan bởi con người vẫn bắt buộc.

### 3.3 Wave visual hiện tại — Identity & Household

- `SCREEN_VISUAL_DELIVERY_BACKLOG.csv` có 22 màn hình hoặc screen candidate thuộc Identity & Household cùng các dependency Security/Privacy trực tiếp.
- Ba candidate chưa có Screen ID canonical được giữ bằng placeholder có hậu tố `ID-REQUIRED`; không cấp ID mới để bỏ qua `ODG-009`.
- `Screen_Visual_Traceability.csv` có 330 dòng, tương ứng 22 màn hình × 15 state; mỗi state đã được đánh dấu `APPLICABLE` hoặc `NOT APPLICABLE` ở cấp lập kế hoạch.
- Chưa có prototype, PNG, screen-manifest instance hoặc human visual approval. Trạng thái chỉ là `PLANNED`, `BLOCKED` hoặc `NOT_APPLICABLE` ở cấp delivery; không có visual `APPROVED`.
- Các module ngoài wave này phải ghi `NOT_ASSESSED_CURRENT_WAVE` trong coverage/traceability cho đến khi task requirement của module lập screen inventory; không được suy diễn là không có UI.

## 4. Hành động bị cấm

- Không sửa ứng dụng, service, worker, contract, migration, RLS hoặc hạ tầng production.
- Không lựa chọn provider, giới hạn, chính sách, người rà soát hoặc quy tắc thương mại thay Product Owner.
- Không thay đổi quyết định đã được đánh dấu `APPROVED`.
- Không hard-code ví dụ nội dung, chủ đề, động vật, hành động, renderer hoặc provider vào hành vi nền tảng.
- Không tạo xác thực cho trẻ, AI sinh nội dung trong runtime, autoplay, điểm số/xếp hạng/chẩn đoán trẻ hoặc trạng thái trả lời sai.
- Không để định danh thẻ công khai cấp quyền sở hữu.
- Không để AI Agent phê duyệt, publish, cấp entitlement, áp dụng biện pháp khắc phục tài chính bắt buộc, thay đổi chính sách/ngân sách hoặc phát hành work order sản xuất hàng loạt.
- Không làm suy yếu authorization ở backend, RLS, chữ ký, checksum, audit hoặc cổng phê duyệt.
- Không xem việc hoàn thành code là phê duyệt ra mắt thương mại.
- Không dùng ảnh UI tạo sinh độc lập, mockup “đẹp” hoặc screenshot thủ công không truy được về source chạy được làm bằng chứng nghiệm thu.
- Không tự vẽ lại, typeset, đổi màu, bóp méo, xoay, cắt, thêm hiệu ứng hoặc tách logo Active Playbook. Nếu cần SVG, nền trong hoặc bản đảo màu thì ghi `[OWNER DECISION REQUIRED]`.
- Không tự tạo giá, review, trust badge, scarcity, privacy claim, nội dung sản phẩm hoặc dữ liệu người dùng để làm prototype.
- Không tự đánh dấu visual là `APPROVED`, không tự tạo danh tính người duyệt và không tạo golden baseline trước human visual review.

## 5. Hệ phân loại của chương trình

### 5.1 Chính sách định danh

- Giữ nguyên `CAP-01` đến `CAP-20` từ Final Production Pack.
- Giữ nguyên các ID Feature và Use Case hiện có.
- Chỉ thêm ID mới khi capability hoặc mục tiêu actor có căn cứ từ nguồn nhưng chưa được thể hiện bởi ID hiện có.
- ID phải độc lập với chủ đề và tuyệt đối không mã hóa một ví dụ tham chiếu cụ thể.
- Một Use Case có một Capability ID chính. Trường Feature ID giữ đầy đủ các feature mà nguồn hiện hành đã ánh xạ; ID đầu tiên là feature chính, các feature còn lại là ánh xạ chéo và không được tự đổi tên hoặc loại bỏ.
- Đường dẫn yêu cầu và Gherkin dự kiến không có nghĩa là các artifact chi tiết đã được phê duyệt hoặc đã được tạo.

### 5.2 Bộ trạng thái của chương trình

| Trạng thái | Ý nghĩa |
|---|---|
| `SOURCE_REVIEW` | Use Case hiện có trong Final Pack đang ở trạng thái cần rà soát |
| `PLANNED` | Ứng viên có căn cứ từ nguồn, sẵn sàng để biên soạn yêu cầu chi tiết sau khi đáp ứng các phụ thuộc |
| `PLANNED_WITH_OWNER_DECISIONS` | Phạm vi đã rõ nhưng hành vi còn chịu ảnh hưởng của một hoặc nhiều Owner Decision đang mở |
| `SOURCE_GAP` | Nguồn, actor, module owner, contract hoặc chính sách chưa đầy đủ hoặc chưa nhất quán |
| `P2_BACKLOG` | Được nguồn xác định rõ là P2/backlog |
| `BLOCKED` | Không thể biên soạn chi tiết cho đến khi xử lý cổng được nêu |

Đây là các trạng thái quy trình tài liệu, không phải trạng thái vòng đời sản phẩm.

### 5.3 Chính sách mức ưu tiên

- Chỉ giữ `P0`, `P1`, `P2` hoặc `BACKLOG` khi mức ưu tiên đó được nêu trong nguồn có thẩm quyền.
- Dùng `UNASSIGNED` khi chưa có mức ưu tiên được phê duyệt.
- Không suy diễn để nâng một ứng viên mới lên P0.

## 6. Phương pháp phát hiện Use Case

Use Case được phát hiện bằng phân tích hai chiều.

Nguồn phân tích từ trên xuống:

- hai mươi capability của nền tảng;
- hành trình đầu cuối của khách hàng và người vận hành;
- năm khối vận hành và mười lăm module contract;
- mười hai miền chức năng bắt buộc;
- Use Case Index P0 hiện có.

Nguồn phân tích từ dưới lên:

- business rule và permission;
- màn hình, hành động và trạng thái UI;
- state machine, lỗi và hành vi khôi phục;
- thao tác OpenAPI, schema, event contract và quyền sở hữu dữ liệu;
- quy trình support, privacy, security, incident và sản xuất vật lý;
- test, tài liệu truy vết và Owner Decision.

Một ứng viên là Use Case riêng khi có mục tiêu actor độc lập, ranh giới authorization, ranh giới transaction/state machine, durable workflow, ranh giới phê duyệt/rollback hoặc kết quả có thể khôi phục độc lập. Màn hình, endpoint và event chỉ là ánh xạ, trừ khi chúng thể hiện một ranh giới như trên.

Luồng thay thế và luồng ngoại lệ được giữ trong Use Case cha, trừ khi chúng tạo ra mục tiêu actor khác hoặc kết quả nghiệp vụ độc lập.

## 7. Bao phủ miền bắt buộc

Use Case Index phải bao phủ ít nhất:

1. Định danh và Hộ gia đình
2. Quyền sở hữu và Entitlement
3. Catalogue, Đơn hàng và Thanh toán
4. Nội dung Offline
5. Scan và Linker
6. Play Session
7. Operator Card Factory
8. Media Factory
9. Physical Factory và Digital–Physical Twin
10. Release, Rollback, Incident và Recall
11. Support và Privacy
12. Security, Observability và Platform Operations

School/Partner và Research/Validation vẫn phải được thể hiện vì đây là các capability rõ ràng của nền tảng, nhưng không được tự đặt ra phạm vi chi tiết hoặc mức ưu tiên cho chúng.

## 8. Trình tự biên soạn dự kiến

| Đợt | Miền | Điều kiện hoàn tất trước khi biên soạn chi tiết |
|---|---|---|
| W0 | Chương trình và Owner Decision | Hệ phân loại đã được xác minh; khoảng trống nguồn và điểm chặn quyết định đã hiển thị rõ |
| W1 | Định danh, Hộ gia đình, Quyền sở hữu và Entitlement | Đã xử lý ánh xạ actor/role, mô hình sở hữu và giới hạn thiết bị, hoặc đã gắn nhãn rõ |
| W2 | Catalogue, Đơn hàng, Thanh toán và Nội dung Offline | Đã ánh xạ quyết định về thanh toán, no-voluntary-refund, mandatory remedy, chargeback, provider và pack contract |
| W3 | Scan, Linker và Play Session | Đã đối soát quy tắc released graph, trạng thái handoff và hành vi offline |
| W4 | Operator Card Factory và Media Factory | Đã ánh xạ role người rà soát, chính sách provider, ngân sách và cổng phê duyệt |
| W5 | Physical Factory và Digital–Physical Twin | Đã ánh xạ quyết định về đặc tả vật lý, nhà cung cấp/QC, edition và compatibility |
| W6 | Release, Incident, Recall, Support và Privacy | Đã ánh xạ dual control, recall, SLA, bồi hoàn, retention và cổng pháp lý |
| W7 | Security, Observability và Platform Operations | Đã ánh xạ chính sách truy cập, break-glass, danh sách cho phép truy cập trực tiếp, telemetry và phạm vi phục hồi |
| W8 | Acceptance tích hợp và truy vết | Không còn orphan chưa được báo cáo; hành trình xuyên miền và negative path đã được bao phủ |

Các phụ thuộc có thể cho phép biên soạn song song trong cùng một đợt, nhưng không tài liệu nào được ngầm giả định một quyết định chưa xử lý ở đợt khác.

### 8.1 Hai lớp giao diện bắt buộc

Mọi màn hình phải khai báo lớp/plane và áp dụng đúng ngôn ngữ Calm Wonder:

- **Trust Layer**: phụ huynh, tài khoản, Household, thanh toán, ownership, thiết bị, privacy và Operator Console. Giao diện sạch, rõ, chính xác, minh bạch, tiết chế màu; hiển thị đúng status, consequence, recovery và auditability; không dark pattern, khẩn cấp giả, mascot thừa hoặc tuyên bố tin cậy không có căn cứ. Giá, chu kỳ, gia hạn, hủy và xử lý dữ liệu chỉ được hiển thị theo hành vi đã duyệt.
- **Wonder Layer**: Child Play, Scan, Card Portal, Learning Stage, Object Alive và Journey Constellation. Trẻ có lựa chọn phù hợp, một hành động chính, phản hồi hỗ trợ năng lực và điểm dừng tự nhiên; không quảng cáo, paywall trong Play Mode, streak gây áp lực, leaderboard, autoplay, infinite feed hoặc phản hồi gây xấu hổ. `SCREEN_HANDOFF` luôn bắt buộc.

Tỷ trọng cảm xúc định hướng là 70% bình tĩnh, 20% rõ ràng, 8% tò mò và 2% kỳ diệu. Đây là tiêu chí thiết kế phải được kiểm chứng với người dùng mục tiêu, không phải công thức tự động chứng minh hiệu quả.

## 9. Cấu trúc bắt buộc của file requirement chi tiết

Mỗi requirement Use Case trong tương lai phải dùng `Functional_Requirement_Template.md` và bao gồm:

- metadata và trạng thái nguồn;
- actor, trigger, precondition và postcondition;
- luồng chính, luồng thay thế và luồng ngoại lệ;
- business rule, permission, validation và trạng thái UI;
- thay đổi dữ liệu, ranh giới transaction, idempotency và concurrency;
- ánh xạ API, event và error;
- audit, telemetry và NFR;
- Gherkin acceptance và truy vết đầu cuối;
- Owner Decision, assumption, Definition of Ready và Definition of Done.

Nếu Use Case có UI, mỗi màn hình phải có đủ 20 nội dung sau:

1. Screen ID.
2. Mục đích màn hình.
3. Actor.
4. Điểm vào.
5. Điểm thoát.
6. Primary CTA.
7. Hành động phụ.
8. Authorization tại backend.
9. Dữ liệu đọc/ghi.
10. Business Rule.
11. Ánh xạ lỗi.
12. Telemetry.
13. Quy tắc responsive.
14. Component inventory.
15. State Matrix.
16. `EMOTIONAL AND TRUST DESIGN`.
17. Visual Design Evidence.
18. Acceptance accessibility.
19. Phê duyệt trực quan bởi con người.
20. Traceability.

Mỗi màn hình phải có Functional Screen Requirement, prototype/component chạy được, `screen-manifest.json`, PNG render từ source cho mọi state áp dụng, ảnh nhúng trong requirement, review accessibility/trust/child-safety/ethical-conversion và bằng chứng human visual approval. Trong BA phase ưu tiên static HTML dùng token thật và fixture tổng hợp; chỉ render bằng Playwright nếu công cụ đã có. Nếu thiếu công cụ, ghi blocker và không tự cài package.

Mọi màn hình phải đánh giá đủ 15 state và ghi đúng `APPLICABLE` hoặc `NOT APPLICABLE` kèm lý do:

`DEFAULT`, `LOADING`, `EMPTY`, `SUCCESS`, `ERROR_RECOVERABLE`, `ERROR_BLOCKING`, `OFFLINE`, `PERMISSION_REQUIRED`, `PERMISSION_DENIED`, `SESSION_EXPIRED`, `READ_ONLY`, `CONFIRMATION`, `DESTRUCTIVE_CONFIRMATION`, `REDUCED_MOTION`, `LARGE_TEXT`.

Workflow nền không có UI không cần ảnh màn hình nhưng phải có sequence/state/data-flow hoặc operational diagram phù hợp; không được dùng lý do “không có UI” để bỏ qua traceability.

## 10. Mô hình bao phủ

Đánh giá mức bao phủ theo các chuỗi sau:

`Nguồn -> Capability -> Feature -> Use Case -> File requirement -> File Gherkin -> Task Codex`

và:

`Use Case -> Actor -> Permission -> Màn hình/Trạng thái -> Business Rule -> API/Schema -> Event -> Dữ liệu -> Error -> Test -> Owner Decision`.

Đối với Use Case có UI, phải có thêm chuỗi bằng chứng chi tiết:

`Use Case -> Business Rule -> Screen -> State -> Prototype/component -> Screenshot PNG -> Acceptance Test -> Codex implementation task -> Human visual approval`.

Screenshot không có source chạy được, state không có trạng thái áp dụng, hoặc approval không có người duyệt đều được coi là trace gap.

Một hạng mục không được coi là đã bao phủ chỉ vì được nhắc đến. Hạng mục đó phải có ID ổn định hoặc bản ghi khoảng trống rõ ràng, đồng thời có mục tiêu xác minh dự kiến.

## 11. Cổng chất lượng chương trình

### Cổng RP-0: tính toàn vẹn của danh mục

- Có đủ hai mươi capability.
- Mỗi capability có ít nhất một feature hoặc một khoảng trống feature được ghi rõ.
- Mỗi feature có ít nhất một Use Case hoặc một khoảng trống Use Case được ghi rõ.
- Không âm thầm đổi tên các định danh hiện có.

### Cổng RP-1: bao phủ chức năng

- Có đủ mười hai miền bắt buộc.
- Mọi hành trình nguồn đã được ánh xạ hoặc được báo cáo là chưa bao phủ.
- Các vấn đề về negative path, offline, retry, concurrency, authorization, rollback và recall đã được thể hiện.

### Cổng RP-2: quyền sở hữu và authorization

- Mỗi Use Case có actor chính và module owner, hoặc có khoảng trống rõ ràng.
- Mỗi hành động của actor ánh xạ tới permission hoặc khoảng trống actor/permission.
- AI và service identity không được thừa hưởng quyền phê duyệt của con người.

### Cổng RP-3: quyết định và truy vết

- Mọi Owner Decision hiện có được ánh xạ mà không thay đổi trạng thái.
- Xung đột mới chưa xử lý phải là bản ghi khoảng trống, không phải Owner Decision tự tạo.
- Đường dẫn cho requirement, acceptance và implementation đã được dự kiến.

### Cổng RP-4: mức sẵn sàng biên soạn chi tiết

- Programme Review ghi nhận mọi orphan và xung đột nguồn.
- Không có file bị cấm nào bị thay đổi.
- Đã yêu cầu Product Owner rà soát các điểm chặn chưa xử lý của chương trình.

### Cổng RP-5: mức sẵn sàng của screen deliverable

- Screen Requirement có đủ 20 nội dung và đủ 15 state được đánh dấu áp dụng/không áp dụng.
- Plane được xác định là Trust Layer hoặc Wonder Layer; trường hợp khác phải có giải trình.
- Prototype/component, manifest, render và acceptance có đường dẫn truy vết; thiếu tooling phải được ghi blocker.
- Accessibility, trust, child-safety và ethical-conversion có tiêu chí kiểm thử.
- Visual chỉ có thể chuyển `APPROVED` khi có bằng chứng human reviewer; AI Agent không có quyền tự approve.
- Baseline/golden chỉ được lập sau human approval và phải truy được về đúng source/version/token/asset.

## 12. Xử lý Owner Decision

- `OD-001` đến `OD-070` giữ nguyên trạng thái `OPEN` cho đến khi Product Owner thay đổi sổ đăng ký có thẩm quyền.
- Chương trình ghi nhận capability, feature và Use Case bị ảnh hưởng.
- Khoảng trống quyết định mới phát hiện chỉ nhận định danh khoảng trống `ODG-*` trong `Owner_Decision_Gaps.csv`. Khoảng trống đó không nhận định danh `OD-*` chính thức.
- Một dòng khoảng trống có thể chặn việc biên soạn chi tiết, implementation, vertical slice hoặc launch; dòng đó không phê duyệt một giá trị mặc định.

## 13. Yêu cầu tự rà soát

Trước khi hoàn tất giai đoạn chương trình này, `Requirement_Programme_Review.md` phải báo cáo:

1. capability chưa có feature;
2. feature chưa có Use Case;
3. actor chưa có ánh xạ permission;
4. module hoặc trách nhiệm xuyên suốt chưa có owner;
5. hành trình chưa được Use Case bao phủ;
6. Owner Decision chưa được ánh xạ.

Tài liệu cũng phải báo cáo ID trùng lặp, tham chiếu hỏng, vòng lặp phụ thuộc, ánh xạ task chưa đầy đủ, xung đột nguồn, thiên lệch theo ví dụ cụ thể và mọi file nằm ngoài danh sách cho phép.

## 14. Definition of Ready của chương trình

- Đã đọc Final Production Pack.
- Kế hoạch chương trình đã được Product Owner phê duyệt để tạo mười artifact.
- Phạm vi và danh sách file được phép đã rõ ràng.
- Khoảng trống nguồn đã được nhận diện và sẽ không bị âm thầm tự xử lý.
- Chuẩn thiết kế, Screen Design Deliverable Contract, template, token, brand asset, backlog và trace model trực quan đã được tích hợp hoặc blocker được ghi rõ.
- Đã thiết lập quy tắc tự động: Functional Requirement có UI phải bao gồm screen deliverable liên quan.

## 15. Definition of Done của chương trình

- Có đúng mười artifact chương trình đã được duyệt.
- Các bản đồ Capability, Feature và Use Case hợp lệ về cấu trúc và có tham chiếu nội bộ nhất quán.
- Đã bao phủ đủ mười hai miền bắt buộc.
- Owner Decision và truy vết ban đầu đã được ánh xạ mà không thay đổi nguồn production.
- Đã hoàn tất tự rà soát và các phát hiện chưa xử lý vẫn được ghi rõ.
- Không tạo requirement chi tiết theo module, Gherkin thực thi, code production, contract, migration hoặc thay đổi RLS.
- Các template và gate đã bắt buộc đủ 20 nội dung màn hình, đủ 15 state, `## EMOTIONAL AND TRUST DESIGN`, prototype/manifest/render/evidence/accessibility và human visual approval.
- Không visual nào được AI Agent tự đánh dấu `APPROVED`; không screenshot hoặc golden baseline giả được tạo để đóng coverage.

## 16. Điều kiện dừng

Chương trình dừng sau khi hoàn tất các artefact programme và tích hợp chuẩn UI/UX đã được duyệt, rồi tự rà soát. Việc biên soạn requirement chi tiết theo module cần task tiếp theo được phê duyệt rõ ràng; khi task đó có UI, bộ deliverable màn hình là một phần tự động của phạm vi requirement nhưng vẫn phải qua plan-only gate và human visual approval.
