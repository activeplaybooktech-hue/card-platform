# Kế hoạch Chương trình Yêu cầu Chức năng

## Kiểm soát tài liệu

| Trường | Giá trị |
|---|---|
| Chương trình | Nền tảng Thẻ Tri thức Động Số–Vật lý |
| Loại tài liệu | BA / chương trình xây dựng yêu cầu chức năng |
| Trạng thái | `PROGRAMME_BASELINE_DRAFT` |
| Phạm vi | Chỉ lập kế hoạch chương trình và truy vết |
| Cổng hiện tại | Cổng Quyết định của Product Owner / Rà soát Chương trình Yêu cầu |
| Đường cơ sở sản phẩm | Final Production Pack |
| Yêu cầu chi tiết theo module | Không được tạo trong giai đoạn này |

## 1. Mục đích

Chương trình này quy định cách xây dựng yêu cầu chức năng chi tiết, có thể kiểm thử và truy vết cho toàn bộ nền tảng. Chương trình thiết lập danh mục capability, feature và Use Case; các file yêu cầu và Gherkin dự kiến; quan hệ phụ thuộc; mức bao phủ nguồn; khoảng trống Quyết định của Product Owner (Owner Decision); cùng các cổng rà soát.

Chương trình không phê duyệt hành vi sản phẩm, không thay thế Product Owner, không triển khai code production và không tạo yêu cầu chi tiết theo module.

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

Nếu các nguồn có thẩm quyền mâu thuẫn và chưa có quyết định đã phê duyệt để xử lý, requirement phải ghi `[OWNER DECISION REQUIRED]`. Giả thuyết làm việc tạm thời phải ghi `[ASSUMPTION]` và không được trình bày như hành vi đã phê duyệt.

## 3. Phạm vi được phép

Công việc của chương trình chỉ được tạo hoặc cập nhật trong:

- `docs/requirements/**`
- `docs/decisions/**`
- `docs/traceability/**`
- `docs/reviews/**`
- `tests/acceptance/**`

Giai đoạn này chỉ tạo mười artifact chương trình đã được duyệt. Không tạo file yêu cầu chi tiết hoặc file Gherkin thực thi; đường dẫn dự kiến của các file đó được ghi trong Use Case Index.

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

## 4. Hành động bị cấm

- Không sửa ứng dụng, service, worker, contract, migration, RLS hoặc hạ tầng production.
- Không lựa chọn provider, giới hạn, chính sách, người rà soát hoặc quy tắc thương mại thay Product Owner.
- Không thay đổi quyết định đã được đánh dấu `APPROVED`.
- Không hard-code ví dụ nội dung, chủ đề, động vật, hành động, renderer hoặc provider vào hành vi nền tảng.
- Không tạo xác thực cho trẻ, AI sinh nội dung trong runtime, autoplay, điểm số/xếp hạng/chẩn đoán trẻ hoặc trạng thái trả lời sai.
- Không để định danh thẻ công khai cấp quyền sở hữu.
- Không để AI Agent phê duyệt, publish, cấp entitlement, hoàn tiền, thay đổi chính sách/ngân sách hoặc phát hành work order sản xuất hàng loạt.
- Không làm suy yếu authorization ở backend, RLS, chữ ký, checksum, audit hoặc cổng phê duyệt.
- Không xem việc hoàn thành code là phê duyệt ra mắt thương mại.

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
| W2 | Catalogue, Đơn hàng, Thanh toán và Nội dung Offline | Đã ánh xạ quyết định về thanh toán/hoàn tiền/provider và pack contract |
| W3 | Scan, Linker và Play Session | Đã đối soát quy tắc released graph, trạng thái handoff và hành vi offline |
| W4 | Operator Card Factory và Media Factory | Đã ánh xạ role người rà soát, chính sách provider, ngân sách và cổng phê duyệt |
| W5 | Physical Factory và Digital–Physical Twin | Đã ánh xạ quyết định về đặc tả vật lý, nhà cung cấp/QC, edition và compatibility |
| W6 | Release, Incident, Recall, Support và Privacy | Đã ánh xạ dual control, recall, SLA, bồi hoàn, retention và cổng pháp lý |
| W7 | Security, Observability và Platform Operations | Đã ánh xạ chính sách truy cập, break-glass, danh sách cho phép truy cập trực tiếp, telemetry và phạm vi phục hồi |
| W8 | Acceptance tích hợp và truy vết | Không còn orphan chưa được báo cáo; hành trình xuyên miền và negative path đã được bao phủ |

Các phụ thuộc có thể cho phép biên soạn song song trong cùng một đợt, nhưng không tài liệu nào được ngầm giả định một quyết định chưa xử lý ở đợt khác.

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

## 10. Mô hình bao phủ

Đánh giá mức bao phủ theo các chuỗi sau:

`Nguồn -> Capability -> Feature -> Use Case -> File requirement -> File Gherkin -> Task Codex`

và:

`Use Case -> Actor -> Permission -> Màn hình/Trạng thái -> Business Rule -> API/Schema -> Event -> Dữ liệu -> Error -> Test -> Owner Decision`.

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

## 15. Definition of Done của chương trình

- Có đúng mười artifact chương trình đã được duyệt.
- Các bản đồ Capability, Feature và Use Case hợp lệ về cấu trúc và có tham chiếu nội bộ nhất quán.
- Đã bao phủ đủ mười hai miền bắt buộc.
- Owner Decision và truy vết ban đầu đã được ánh xạ mà không thay đổi nguồn production.
- Đã hoàn tất tự rà soát và các phát hiện chưa xử lý vẫn được ghi rõ.
- Không tạo requirement chi tiết theo module, Gherkin thực thi, code production, contract, migration hoặc thay đổi RLS.

## 16. Điều kiện dừng

Chương trình dừng sau khi hoàn tất các artifact đã được duyệt và tự rà soát. Việc biên soạn requirement chi tiết theo module cần một task tiếp theo được phê duyệt rõ ràng.
