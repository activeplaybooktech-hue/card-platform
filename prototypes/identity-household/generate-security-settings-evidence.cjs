const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..', '..');
const states = [
  'DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE',
  'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_REQUIRED', 'PERMISSION_DENIED',
  'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION',
  'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'
];
const viewports = ['360x800', '390x844', '430x932', '1024x1366'];
const prototypeBase = 'prototypes/identity-household/index.html';
const reviewFile = 'docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW.md';
const task = 'CODEX-030;CODEX-100 [CẦN ĐỀ BÀI TRIỂN KHAI UI]';

const commonState = {
  DEFAULT: ['Mở màn hình với dữ liệu đã được phép đọc.', 'Hiển thị nội dung chính và một hành động nổi bật.', 'Thực hiện hành động chính hoặc quay lại.'],
  LOADING: ['Đang lấy dữ liệu mới nhất.', 'Giữ cấu trúc ổn định, không lộ dữ liệu cũ.', 'Chờ hoặc quay lại an toàn.'],
  EMPTY: ['Không có dữ liệu phù hợp để hiển thị.', 'Giải thích rõ chưa có gì và không tạo cảm giác lỗi.', 'Quay lại hoặc bắt đầu khi phù hợp.'],
  SUCCESS: ['Máy chủ đã xác nhận thao tác hoàn tất.', 'Nói rõ điều đã đổi và điều vẫn được giữ nguyên.', 'Kết thúc hoặc trở về bề mặt liên quan.'],
  ERROR_RECOVERABLE: ['Kết nối hoặc thao tác tạm thời bị gián đoạn.', 'Nói rõ chưa có thay đổi và cho phép thử lại.', 'Thử lại hoặc quay lại.'],
  ERROR_BLOCKING: ['Không đủ điều kiện để tiếp tục an toàn.', 'Ẩn dữ liệu không cần thiết và không khẳng định đã thay đổi.', 'Quay lại hoặc tìm trợ giúp.'],
  OFFLINE: ['Thiết bị mất kết nối mạng.', 'Nói rõ yêu cầu chưa được gửi hoặc dữ liệu có thể chưa mới.', 'Kết nối lại hoặc quay lại.'],
  PERMISSION_REQUIRED: ['Thiết bị cần người dùng xác nhận quyền liên quan.', 'Giải thích tác động giới hạn và quyền từ chối.', 'Tiếp tục trên thiết bị hoặc để sau.'],
  PERMISSION_DENIED: ['Quyền bị từ chối bởi thiết bị hoặc máy chủ.', 'Không lộ dữ liệu bị bảo vệ; nói rõ không có thay đổi.', 'Quay lại, thử lại khi phù hợp hoặc tìm trợ giúp.'],
  SESSION_EXPIRED: ['Phiên xác thực không còn hiệu lực.', 'Nói rõ thao tác trước chưa được ghi nhận.', 'Đăng nhập lại hoặc quay lại.'],
  READ_ONLY: ['Người dùng chỉ được phép xem.', 'Vô hiệu hóa thay đổi và giữ thông tin giải thích.', 'Quay lại hoặc tìm hiểu thêm.'],
  CONFIRMATION: ['Người dùng chọn hành động cần kiểm tra tác động.', 'Tóm tắt điều sẽ đổi và điều không đổi.', 'Xác nhận hoặc hủy.'],
  DESTRUCTIVE_CONFIRMATION: ['Người dùng chuẩn bị thực hiện thay đổi nhạy cảm.', 'Nêu đích, hậu quả và lối thoát an toàn.', 'Xác nhận rõ ràng hoặc hủy.'],
  REDUCED_MOTION: ['Thiết bị yêu cầu giảm chuyển động.', 'Giữ nguyên nội dung, thứ bậc và thao tác; loại chuyển động không cần thiết.', 'Thao tác như trạng thái mặc định.'],
  LARGE_TEXT: ['Cỡ chữ hệ thống tăng.', 'Nội dung reflow theo một cột và vẫn cuộn được.', 'Mọi hành động vẫn tiếp cận được bằng cuộn dọc.']
};

const configs = {
  'F-042': {
    name: 'Chi tiết thiết bị phiên và thu hồi', module: 'MOD-IAM;MOD-AUDIT',
    actor: 'ADULT_AUTHENTICATED',
    features: ['FAM-003', 'SEC-001'], useCases: ['UC-FAM-003', 'UC-SEC-001'],
    rules: ['BR-IAM-003', 'BR-SEC-001', 'BR-SEC-003'],
    capability: 'CAP-04;CAP-17', priority: 'UNASSIGNED',
    owner: ['OD-002', 'OD-003', 'OD-016', 'OD-065', 'ODG-007', 'ODG-009'],
    notApplicable: ['EMPTY', 'PERMISSION_REQUIRED'],
    goal: 'Đủ thông tin để ngừng quyền truy cập an toàn mà không hoảng sợ.',
    risk: 'Ngừng nhầm thiết bị, hiểu sai tác động ngoại tuyến hoặc tưởng dữ liệu đã bị xóa.',
    evidence: 'Thiết bị đích, tác động, điều không bị xóa, bước xác nhận cuối và kết quả được trình bày tách bạch.',
    primary: 'Ngừng quyền truy cập',
    entries: 'Từ danh sách thiết bị F-041 sau khi chọn một thiết bị đã được phép xem.',
    exits: 'Về F-041; quay lại không tạo thay đổi; hết phiên dẫn tới đăng nhập lại.',
    data: 'Tên hiển thị tổng hợp, lần hoạt động, phiên bản ứng dụng, trạng thái truy cập; ghi lệnh thu hồi khi được xác nhận.',
    errors: 'AUTH_RECENT_LOGIN_REQUIRED; SERVICE_PERMISSION_DENIED; AUDIT_WRITE_FAILED; lỗi kết nối.',
    acceptance: 'tests/acceptance/identity_household/ui/UC-FAM-003_device_visual.feature',
    blockers: ['OD-016 vẫn chặn chi tiết offline grace.', 'HUMAN_VISUAL_REVIEW_PENDING']
  },
  'F-043': {
    name: 'Quản lý Passkey MFA và yếu tố khôi phục', module: 'MOD-IAM;MOD-AUDIT',
    actor: 'ADULT_AUTHENTICATED',
    features: ['FAM-001', 'SEC-001'], useCases: ['UC-FAM-001', 'UC-SEC-001'],
    rules: ['BR-IAM-001', 'BR-IAM-003', 'BR-SEC-001', 'BR-SEC-003'],
    capability: 'CAP-01;CAP-17', priority: 'P0',
    owner: ['OD-001', 'OD-002', 'OD-065', 'ODG-009'], notApplicable: [],
    goal: 'Tự chủ trong bảo vệ tài khoản và hiểu các cách đăng nhập dự phòng.',
    risk: 'Gỡ cách đăng nhập cuối, làm lộ mã dự phòng hoặc thêm khóa trên thiết bị không mong muốn.',
    evidence: 'Liệt kê cách đang dùng, giải thích Passkey bằng tiếng Việt, không hiển thị bí mật và có xác nhận trước thay đổi.',
    primary: 'Thêm khóa truy cập',
    entries: 'Từ phần bảo vệ tài khoản của người lớn đã xác thực.',
    exits: 'Về tài khoản; hủy không thêm/gỡ cách đăng nhập; hết phiên yêu cầu đăng nhập lại.',
    data: 'Loại cách đăng nhập, trạng thái sẵn sàng và nhãn thiết bị; không đọc/ghi secret trên bề mặt này.',
    errors: 'AUTH_RECENT_LOGIN_REQUIRED; SERVICE_PERMISSION_DENIED; DEVICE_CONFIRMATION_DENIED; lỗi kết nối.',
    acceptance: 'tests/acceptance/identity_household/ui/UC-FAM-001_identity_visual.feature',
    blockers: ['HUMAN_VISUAL_REVIEW_PENDING']
  },
  'F-044': {
    name: 'Cảnh báo bảo mật', module: 'MOD-IAM;MOD-AUDIT', actor: 'R-OWNER',
    features: ['FAM-003', 'SEC-001'], useCases: ['UC-FAM-003', 'UC-SEC-001'],
    rules: ['BR-SEC-001', 'BR-SEC-003'], capability: 'CAP-04;CAP-17', priority: 'UNASSIGNED',
    owner: ['OD-002', 'OD-065', 'OD-068', 'OD-069', 'ODG-007', 'ODG-009'],
    notApplicable: ['PERMISSION_REQUIRED', 'DESTRUCTIVE_CONFIRMATION'],
    goal: 'Được thông báo có trọng tâm mà không bị gây hoảng sợ.',
    risk: 'Cảnh báo giả, mức độ nghiêm trọng không có căn cứ hoặc hành động tiếp theo không rõ.',
    evidence: 'Thời gian, thiết bị, giới hạn thông tin vị trí, trạng thái đã xem và tác động của thao tác được nói rõ.',
    primary: 'Xem thiết bị',
    entries: 'Từ khu vực hoạt động cần xem hoặc thông báo đã được xác thực.',
    exits: 'Về danh sách hoạt động hoặc mở F-042; đánh dấu đã xem không đổi quyền thiết bị.',
    data: 'Thiết bị tổng hợp, thời gian, cờ đã xem; không hiển thị vị trí chính xác, mã hoặc bí mật.',
    errors: 'SERVICE_PERMISSION_DENIED; ALERT_NOT_FOUND; AUDIT_WRITE_FAILED; lỗi kết nối.',
    acceptance: 'tests/acceptance/identity_household/ui/UC-FAM-003_device_visual.feature',
    blockers: ['OD-068 và OD-069 chưa chốt taxonomy, kênh và lấy mẫu cảnh báo.', 'Business Rule cảnh báo chưa đầy đủ.', 'HUMAN_VISUAL_REVIEW_PENDING']
  },
  'F-051': {
    name: 'Cài đặt accessibility thông báo và data saver', module: 'MOD-IAM',
    actor: 'ADULT_AUTHENTICATED',
    features: ['FAM-001'], useCases: ['UC-FAM-001'], rules: ['BR-IAM-001', 'BR-IAM-003'],
    capability: 'CAP-01', priority: 'P0', owner: ['OD-043', 'OD-070', 'ODG-009'],
    notApplicable: ['EMPTY', 'DESTRUCTIVE_CONFIRMATION'],
    goal: 'Cảm thấy ứng dụng thích nghi với nhu cầu cá nhân và vẫn dễ hiểu.',
    risk: 'Cài đặt không có hiệu lực, quyền thông báo bị gộp với lựa chọn khác hoặc mất lựa chọn trợ năng.',
    evidence: 'Mỗi lựa chọn có phạm vi/tác động rõ; quyền thông báo tách riêng; lỗi nói rõ lựa chọn cũ vẫn còn.',
    primary: 'Lưu thay đổi',
    entries: 'Từ phần cài đặt ứng dụng của người lớn đã xác thực.',
    exits: 'Về tài khoản; quay lại trước khi lưu không đổi lựa chọn; hết phiên yêu cầu đăng nhập lại.',
    data: 'Cỡ chữ, giảm chuyển động, phụ đề, ngôn ngữ, tiết kiệm dữ liệu và trạng thái quyền thông báo.',
    errors: 'SERVICE_PERMISSION_DENIED; DEVICE_PERMISSION_DENIED; SETTINGS_SAVE_FAILED; lỗi kết nối.',
    acceptance: 'tests/acceptance/identity_household/ui/UC-FAM-001_identity_visual.feature',
    blockers: ['OD-043 và OD-070 chưa chốt retention, consent analytics và phạm vi đồng bộ cài đặt.', 'HUMAN_VISUAL_REVIEW_PENDING']
  }
};

function write(relative, text) {
  const filename = path.join(root, relative);
  fs.mkdirSync(path.dirname(filename), {recursive: true});
  fs.writeFileSync(filename, text.replace(/\r\n/g, '\n'), 'utf8');
}

function prototypeRef(screen, state, width = '<WIDTH>') {
  return `${prototypeBase}?screen=${screen}&state=${state}&captureWidth=${width}`;
}

function renderFiles(screen, state) {
  return viewports.map(viewport => `design/screens/identity-household/${screen}/${screen}__${state}__${viewport}__v1.png`);
}

function reasonFor(state, applicable) {
  if (!applicable) return `Không có ngữ nghĩa độc lập cho ${state} theo Screen/State Catalogue hiện tại.`;
  return commonState[state][1];
}

function manifest(screen, config) {
  const stateMap = {};
  for (const state of states) {
    const applicable = !config.notApplicable.includes(state);
    stateMap[state] = {
      applicability: applicable ? 'APPLICABLE' : 'NOT APPLICABLE',
      reason: reasonFor(state, applicable),
      delivery_status: applicable ? 'REVIEW_PENDING' : 'NOT_APPLICABLE',
      viewports: applicable ? viewports : [],
      prototype_refs: applicable ? [prototypeRef(screen, state)] : [],
      render_files: applicable ? renderFiles(screen, state) : [],
      acceptance_test_refs: [config.acceptance],
      codex_task_refs: [task]
    };
  }
  const traceability = states.map(state => {
    const applicable = !config.notApplicable.includes(state);
    return {
      use_case_id: config.useCases.join(';'), business_rule_id: config.rules.join(';'), screen_id: screen,
      state_id: state,
      prototype_source: applicable ? prototypeRef(screen, state) : '[NOT APPLICABLE]',
      screenshot: applicable ? renderFiles(screen, state).join(';') : '[NOT APPLICABLE]',
      acceptance_test: config.acceptance, codex_task: task,
      status: applicable ? 'READY_FOR_REVIEW' : 'NOT_APPLICABLE'
    };
  });
  const review = (reason) => ({applicability: 'APPLICABLE', reason, status: 'PENDING', reviewer: null, reviewed_at: null, evidence: [reviewFile]});
  return {
    screen_id: screen, screen_id_authority: 'PROVISIONAL_PENDING_ODG_009', name: config.name,
    module: config.module, actor: config.actor, feature_ids: config.features, use_case_ids: config.useCases,
    business_rule_ids: config.rules, plane: 'PARENT', layer: 'TRUST',
    source: {requirement_file: `docs/requirements/01_identity_household/screens/${screen}.md`, prototype_source: `${prototypeBase}?screen=${screen}&state=<STATE_ID>&captureWidth=<WIDTH>`, render_method: 'STATIC_HTML_CHROME_HEADLESS'},
    token_version: '1.0.0', brand_assets: ['design/brand/active-playbook-mark.png'], logo_variant: 'MARK', states: stateMap,
    emotional_trust_design: {
      desired_emotional_state: config.goal, primary_perceived_risk: config.risk, trust_evidence: config.evidence,
      cognitive_load_budget: 'Tối đa ba nhóm thông tin, một hành động chính và tối đa hai lối đi phụ.',
      autonomy: 'Người dùng có thể quay lại, hủy hoặc để sau trước khi gửi thay đổi.',
      competence: 'Phản hồi nói rõ điều đã xảy ra, bước tiếp theo và điều chưa bị thay đổi.',
      relatedness: 'Ngôn ngữ tiếng Việt bình tĩnh, không đổ lỗi và không tạo khẩn cấp giả.',
      delight_moment: 'Wonder được tiết chế; điểm nhấn hình học chỉ hỗ trợ định hướng trên Trust Layer.',
      ethical_conversion: 'Không upsell, scarcity, urgency, quảng cáo hoặc dark pattern.',
      child_safety: 'Không child auth, dữ liệu trẻ, commerce hướng tới trẻ, score, ranking hoặc nội dung tự phát.',
      exit_feeling: 'Biết trạng thái hiện tại, tác động thật và có lối thoát an toàn.'
    },
    traceability,
    review_evidence: {
      accessibility: review('Cần human review sau các kiểm tra cấu trúc, copy gate và render tự động.'),
      trust: review('Identity/Household là Trust Layer và cần human review về bằng chứng/tác động.'),
      child_safety: review('Cần xác nhận màn không đưa dữ liệu trẻ hoặc commerce vào bề mặt người lớn.'),
      ethical_conversion: review('Cần xác nhận không có dark pattern, urgency hoặc lựa chọn bị ép buộc.')
    },
    human_visual_approval: {approval_authority: 'HUMAN_ONLY', status: 'PENDING', reviewer: null, reviewed_at: null, evidence: [], approved_baseline_files: []},
    owner_decisions: config.owner, blockers: config.blockers, status: 'PENDING_HUMAN_REVIEW'
  };
}

function stateTable(screen, config) {
  return states.map(state => {
    const applicable = !config.notApplicable.includes(state);
    if (!applicable) return `| ${state} | NOT APPLICABLE | ${reasonFor(state, false)} | — | — | — | Không đọc/ghi | — | — |`;
    const [trigger, feedback, action] = commonState[state];
    const files = renderFiles(screen, state).map(file => `[${file.match(/__(\d+x\d+)__/)[1]}](../../../../${file})`).join(' · ');
    return `| ${state} | APPLICABLE | ${reasonFor(state, true)} | ${trigger} | ${feedback} | ${action} | Quay lại/hủy an toàn | Chỉ ghi sau xác nhận và phản hồi hợp lệ | [Source](../../../../${prototypeRef(screen, state, '<WIDTH>')}) | ${files} |`;
  }).join('\n');
}

function visualRows(screen, config) {
  const rows = [];
  for (const state of states) {
    if (config.notApplicable.includes(state)) continue;
    for (const viewport of viewports) {
      const file = `design/screens/identity-household/${screen}/${screen}__${state}__${viewport}__v1.png`;
      rows.push(`| ${screen}/${state} | ${viewport} | [Requirement](./${screen}.md) | [Prototype](../../../../${prototypeRef(screen, state, viewport.split('x')[0])}) | STATIC_HTML_CHROME_HEADLESS | [PNG](../../../../${file}) | 1.0.0 | active-playbook-mark.png | [Manifest](../../../../design/screens/identity-household/${screen}/screen-manifest.json) | PENDING_HUMAN_REVIEW |`);
    }
  }
  return rows.join('\n');
}

function previews(screen, config) {
  return states.filter(state => !config.notApplicable.includes(state)).map(state =>
    `### ${state}\n\n![${screen} ${state} 390×844](../../../../design/screens/identity-household/${screen}/${screen}__${state}__390x844__v1.png)`
  ).join('\n\n');
}

function traceRows(screen, config) {
  return states.map(state => {
    const applicable = !config.notApplicable.includes(state);
    return `| ${config.useCases.join(';')} | ${config.rules.join(';')} | ${screen} | ${state} | ${applicable ? prototypeRef(screen, state) : '[NOT APPLICABLE]'} | ${applicable ? renderFiles(screen, state).join(';') : '[NOT APPLICABLE]'} | ${config.acceptance} | ${task} | ${applicable ? 'READY_FOR_REVIEW; human approval pending' : 'NOT_APPLICABLE'} |`;
  }).join('\n');
}

function requirement(screen, config) {
  const count = (states.length - config.notApplicable.length) * viewports.length;
  const na = config.notApplicable.length ? config.notApplicable.join(', ') : 'Không có';
  return `# ${screen} — ${config.name}

> Status: \`PENDING_HUMAN_REVIEW\`
> Human visual approval: \`PENDING\`
> Screen ID authority: \`PROVISIONAL_PENDING_ODG_009\`

## 1. SCREEN ID VÀ METADATA

- Screen ID / name: \`${screen}\` / ${config.name}
- Feature / Use Case: \`${config.features.join(';')}\` / \`${config.useCases.join(';')}\`
- Module / Plane / Layer: \`${config.module}\` / \`PARENT\` / \`TRUST\`
- Actor: ${config.actor}
- Requirement owner / Human visual reviewer: \`UNASSIGNED\` / \`UNASSIGNED\`
- Token / brand: \`1.0.0\` / \`design/brand/active-playbook-mark.png\`
- Manifest: \`design/screens/identity-household/${screen}/screen-manifest.json\`
- Owner Decisions: ${config.owner.join('; ')}
- Blockers: ${config.blockers.join(' ')}

## 2. SCREEN PURPOSE

- Mục tiêu nghiệp vụ: ${config.goal}
- Mục tiêu người dùng: hiểu trạng thái, tác động và bước tiếp theo mà không bị thúc ép.
- Ngoài phạm vi: nhà cung cấp, thời hạn, taxonomy, quyền hoặc hành vi còn thuộc Owner Decision.
- Kết quả đo được: ${states.length - config.notApplicable.length} trạng thái áp dụng có prototype và 4 viewport; tổng ${count} PNG chờ human review.

## 3. ACTOR

- Actor chính: ${config.actor}.
- Trạng thái xác thực: người lớn đã xác thực; hành động nhạy cảm có thể cần xác thực gần đây theo quyết định còn mở.
- Household/resource scope: chỉ tài nguyên được Core API cho phép; UI không tự cấp quyền.
- Actor không được phép: deny-by-default, không lộ dữ liệu được bảo vệ và không tạo side effect.

## 4. ENTRY POINT

| Entry point | Trigger | Điều kiện | Source | Route |
|---|---|---|---|---|
| Điều hướng trong ứng dụng | Người lớn chọn chức năng | Phiên và quyền đọc hợp lệ | ${config.entries} | \`${prototypeRef(screen, 'DEFAULT', '<WIDTH>')}\` |
| Khôi phục trạng thái | Quay lại sau gián đoạn | Dữ liệu tham chiếu còn hợp lệ | Trạng thái lỗi/xác nhận | Cùng route với state xác định |

## 5. EXIT POINT

- Success/cancel/safe stop: ${config.exits}
- Blocking error: quay lại bề mặt trước hoặc tìm trợ giúp; không ngụ ý thao tác đã hoàn tất.
- Dữ liệu phải bảo toàn: mọi giá trị đã lưu trước đó và tài nguyên không thuộc thao tác.

## 6. PRIMARY CTA

- Label tiếng Việt: “${config.primary}” ở DEFAULT; label thay đổi theo phản hồi từng state.
- Điều kiện: chỉ enable khi dữ liệu cần thiết, kết nối và quyền hợp lệ.
- Command/navigation: prototype không gọi dịch vụ; production phải qua Core API.
- Idempotency/correlation: mọi POST command phải có idempotency key và correlation ID.
- Phản hồi: chỉ hiển thị SUCCESS sau phản hồi committed; lỗi nói rõ điều chưa thay đổi.

### User-facing language gate

- Audience: người lớn dùng tiếng Việt phổ thông.
- Passkey chỉ xuất hiện ở ${screen === 'F-043' ? 'F-043 và được giải thích ngay là “khóa truy cập” do thiết bị xác minh' : 'tài liệu kỹ thuật, không phải copy của màn này'}.
- Visible text và accessibility text: \`PASSED_AUTOMATED\` trên mọi state áp dụng.
- Không có state ID, role code, API, telemetry, payload, session, recovery, policy, scope hoặc Owner Decision marker trên UI.
- Human copy/visual review: \`PENDING\`.

## 7. SECONDARY ACTIONS

| Action | Điều kiện | Kết quả | Có thể quay lại? |
|---|---|---|---|
| Quay lại / Hủy / Để sau | Trước xác nhận | Không tạo thay đổi | Có |
| Trợ giúp / Tìm hiểu thêm | Khi cần giải thích | Điều hướng tới nội dung hỗ trợ đã duyệt | Có |

## 8. BACKEND AUTHORIZATION

- Enforcement: Core API; không dùng ẩn/disable control thay authorization.
- Permission canonical: tra cứu \`operations/Identity_Household_Command_Permission_Matrix.csv\` cho command Identity/Household 1.1; command ngoài phạm vi chưa có mapping phải deny-by-default.
- Resource/ownership: xác minh actor và tài nguyên trước khi trả dữ liệu hoặc chấp nhận command.
- Recent auth: áp dụng nếu contract đã duyệt yêu cầu; prototype không tự đặt thời hạn.
- Audit: hành động nhạy cảm phải ghi audit/outbox cùng transaction; lỗi audit không được giả SUCCESS.

## 9. DATA READ/WRITE

| Data/entity | READ/WRITE | Fields tối thiểu | Source | Transaction | Offline/cache | Privacy |
|---|---|---|---|---|---|---|
| Dữ liệu màn | READ | ${config.data} | Core API khi implementation được duyệt | Read-only | Fixture xác định; không production data | Không log secret, PII thừa hoặc dữ liệu trẻ |
| Thay đổi người dùng | WRITE khi áp dụng | Chỉ lựa chọn/đích đã xác nhận | POST command qua Core API | Command + audit + outbox | Không tuyên bố hoàn tất khi offline | Retention theo Owner Decision/contract |

## 10. BUSINESS RULES

| Business Rule ID | Cách thể hiện | State | Owner Decision |
|---|---|---|---|
| ${config.rules.join('; ')} | Phản hồi trung thực, deny-by-default, không lộ bí mật, không tạo side effect từ UI | Tất cả | ${config.owner.join('; ')} |

## 11. ERROR MAPPING

| Error | State | Microcopy pattern | Recovery | Audit |
|---|---|---|---|---|
| ${config.errors} | ERROR_RECOVERABLE / ERROR_BLOCKING / PERMISSION_DENIED / SESSION_EXPIRED | Nêu điều xảy ra, việc cần làm và điều chưa thay đổi | Thử lại, đăng nhập lại, quay lại hoặc trợ giúp | Chỉ allowlist reason/correlation; không secret |
| Mất mạng | OFFLINE | Không khẳng định yêu cầu đã gửi hoặc đã hoàn tất | Kết nối lại hoặc quay lại | Không tạo success event |

## 12. TELEMETRY

| Event | Trigger | Thuộc tính cho phép | Dữ liệu cấm | Correlation |
|---|---|---|---|---|
| screen_view / outcome | Mở màn hoặc nhận kết quả | screen key, state, outcome, allowlisted reason | Secret, mã dự phòng, raw device identifier, dữ liệu trẻ, PII thừa | Bắt buộc cho command |

- Analytics consent/opt-in: \`[OWNER DECISION REQUIRED]\`; không suy diễn từ cài đặt thông báo.

## 13. RESPONSIVE RULES

- Viewports: \`360×800\`, \`390×844\`, \`430×932\`, \`1024×1366\`.
- Mobile margin 20 px; tablet giữ cột nội dung có max-width; cuộn dọc tự nhiên.
- Safe area, bàn phím và orientation không làm mất hành động.
- LARGE_TEXT reflow một cột, không cắt text; REDUCED_MOTION loại chuyển động không cần thiết.
- Touch target tối thiểu 44×44 px, primary 48 px trở lên.

## 14. COMPONENT INVENTORY

| Component | Vai trò | Source | Accessibility | Auth/data |
|---|---|---|---|---|
| Trust header | Quay lại, brand, trợ giúp | tokens 1.0.0 + canonical mark | Tên liên kết rõ, mục tiêu 44 px | Không |
| Intro + restrained visual | Mục đích và định hướng | security-settings.css/js | SVG trang trí aria-hidden | Dữ liệu tĩnh |
| Status banner | Kết quả và recovery | state fixture | role=status; không chỉ dùng màu | Outcome đã xác nhận |
| Content card | Chi tiết tối thiểu | deterministic fixture | heading/list/dl hoặc control semantic | Chỉ dữ liệu được phép đọc |
| Action group | Một CTA chính, tối đa hai phụ | token button | focus visible, disabled rõ | Command qua Core API |

### Brand application

- Dùng canonical mark nguyên bản trên nền sáng; không recolor, crop, rotate hoặc thêm shadow.
- 70% calm, 20% clarity, 8% curiosity, 2% restrained wonder; không cần logo inverse/SVG mới.

## 15. STATE MATRIX

| State ID | Applicability | Lý do | Trigger | Nội dung/feedback | Primary action | Recovery/exit | Auth/data effect | Prototype | Screenshot |
|---|---|---|---|---|---|---|---|---|---|
${stateTable(screen, config)}

## EMOTIONAL AND TRUST DESIGN

### Desired emotional state

${config.goal}

### Primary perceived risk

${config.risk}

### Trust evidence

${config.evidence}

### Cognitive-load budget

Tối đa ba nhóm thông tin, một hành động chính và hai lựa chọn phụ. Hành động quan trọng nhất đứng sau phần giải thích tác động.

### Autonomy

Luôn có lối quay lại, hủy hoặc để sau trước khi gửi thay đổi. Không urgency hoặc lựa chọn được chọn sẵn để ép người dùng.

### Competence

Mỗi phản hồi nói rõ điều đã xảy ra, bước cần làm và điều vẫn được giữ nguyên.

### Relatedness

Ngôn ngữ bình tĩnh, trực tiếp, không đổ lỗi hoặc gây xấu hổ.

### Delight moment

Điểm nhấn hình học rất nhẹ chỉ hỗ trợ nhận diện; không cạnh tranh với bằng chứng tin cậy.

### Ethical conversion

Không mua hàng, upsell, scarcity, urgency giả, review giả hoặc dark pattern.

### Child safety

Không dùng child auth, dữ liệu hồ sơ trẻ, quảng cáo, paywall, autoplay, infinite feed, score, ranking hoặc phản hồi gây xấu hổ. SCREEN_HANDOFF không áp dụng vì đây không phải Child Play.

### Exit feeling

Người dùng biết trạng thái hiện tại, tác động thật và bước tiếp theo an toàn.

## 17. VISUAL DESIGN EVIDENCE

- Deterministic fixture; không production data hoặc ảnh UI tạo sinh.
- Renderer: \`prototypes/identity-household/render-security-settings-cdp.cjs\`.
- Coverage: ${states.length - config.notApplicable.length} state áp dụng × 4 viewport = ${count} PNG; NOT APPLICABLE: ${na}.
- Visual status: \`PENDING_HUMAN_REVIEW\`; chưa có baseline được duyệt.

| Screen/State | Viewport | Requirement | Prototype source | Render method | PNG render | Token | Logo | Manifest | Visual status |
|---|---|---|---|---|---|---|---|---|---|
${visualRows(screen, config)}

### State previews — 390×844

${previews(screen, config)}

## 18. ACCESSIBILITY ACCEPTANCE

- [x] Token contrast chính được kiểm tra tự động; không dùng màu làm tín hiệu duy nhất.
- [x] Focus-visible, semantic heading/list/control và tên truy cập có trong source.
- [x] Touch target tối thiểu 44×44 px trong CSS.
- [x] LARGE_TEXT và REDUCED_MOTION có render riêng ở bốn viewport.
- [x] Error/offline/permission nói rõ tác động và recovery.
- [x] Runtime language gate quét visible text, aria-label, alt, title và placeholder.
- [ ] Human keyboard/switch/screen-reader review hoàn tất.
- [ ] Human visual review xác nhận không cắt/che ở toàn bộ PNG.

## 19. HUMAN VISUAL APPROVAL

- Approval authority: \`HUMAN_ONLY\`
- Status: \`PENDING\`
- Human reviewer: \`UNASSIGNED\`
- Reviewed at / evidence / approved baseline: chưa có.
- Codex không tự chuyển trạng thái sang \`APPROVED\`.

## 20. TRACEABILITY

| Use Case | Business Rule | Screen | State | Prototype | Screenshot | Acceptance Test | Codex task | Status/blocker |
|---|---|---|---|---|---|---|---|---|
${traceRows(screen, config)}

### Screen-level acceptance

\`\`\`gherkin
Scenario: ${screen} cung cấp phản hồi tin cậy cho mọi trạng thái áp dụng
  Given người lớn đã xác thực và dữ liệu tổng hợp phù hợp
  When một trạng thái áp dụng của ${screen} được render
  Then giao diện nói rõ điều đã xảy ra và bước tiếp theo
  And giao diện nói rõ điều chưa bị thay đổi
  And dữ liệu bị cấm cùng thuật ngữ vận hành không xuất hiện
  And human visual approval vẫn PENDING cho tới khi người thật review
\`\`\`

### Definition of Ready

- [x] Screen/state, prototype, fixture, viewport và review plan đã được duyệt để triển khai design evidence.
- [x] Đủ 15 state với applicability/lý do; không suy diễn quyết định sản phẩm còn mở.
- [ ] Permission/error/Owner Decision canonical hoàn tất.
- [ ] Human reviewer được phân công.

### Definition of Done

- [x] Requirement, deterministic prototype, 15-state manifest, render và traceability đã tạo.
- [x] Mọi state áp dụng có 4 PNG và acceptance reference.
- [x] User-facing language gate tự động đạt.
- [ ] Accessibility/trust/child-safety/ethical-conversion human review hoàn tất.
- [ ] Human reviewer phê duyệt visual baseline.
- [ ] Production component được task riêng cho phép và triển khai.
`;
}

function parseCsv(text) {
  const rows = []; let row = []; let field = ''; let quoted = false;
  for (let i = 0; i < text.length; i += 1) {
    const char = text[i];
    if (quoted) {
      if (char === '"' && text[i + 1] === '"') { field += '"'; i += 1; }
      else if (char === '"') quoted = false;
      else field += char;
    } else if (char === '"') quoted = true;
    else if (char === ',') { row.push(field); field = ''; }
    else if (char === '\n') { row.push(field.replace(/\r$/, '')); rows.push(row); row = []; field = ''; }
    else field += char;
  }
  if (field || row.length) { row.push(field); rows.push(row); }
  if (rows[0]?.[0]) rows[0][0] = rows[0][0].replace(/^\uFEFF/, '');
  return rows;
}

function csv(rows) {
  return `${rows.map(row => row.map(value => `"${String(value ?? '').replaceAll('"', '""')}"`).join(',')).join('\n')}\n`;
}

function updateCsv(relative, updater) {
  const filename = path.join(root, relative);
  const rows = parseCsv(fs.readFileSync(filename, 'utf8'));
  const headers = rows[0];
  for (let i = 1; i < rows.length; i += 1) updater(Object.fromEntries(headers.map((header, index) => [header, rows[i][index]])), rows[i], headers);
  write(relative, csv(rows));
}

function setCell(row, headers, key, value) { row[headers.indexOf(key)] = value; }

for (const [screen, config] of Object.entries(configs)) {
  write(`design/screens/identity-household/${screen}/screen-manifest.json`, `${JSON.stringify(manifest(screen, config), null, 2)}\n`);
  write(`docs/requirements/01_identity_household/screens/${screen}.md`, requirement(screen, config));
}

updateCsv('docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv', (record, row, headers) => {
  const config = configs[record.screen_id]; if (!config) return;
  setCell(row, headers, 'prototype_source', `${prototypeBase}?screen=${record.screen_id}&state=<STATE_ID>&captureWidth=<WIDTH>`);
  setCell(row, headers, 'render_method', 'STATIC_HTML_CHROME_HEADLESS');
  setCell(row, headers, 'render_files', `${(states.length - config.notApplicable.length) * 4} PNG: design/screens/identity-household/${record.screen_id}/`);
  setCell(row, headers, 'visual_status', 'PENDING_HUMAN_REVIEW');
  setCell(row, headers, 'blocker', config.blockers.join('; '));
  setCell(row, headers, 'human_reviewer', 'UNASSIGNED');
});

updateCsv('docs/traceability/Screen_Visual_Traceability.csv', (record, row, headers) => {
  const config = configs[record.screen_id]; if (!config) return;
  const applicable = !config.notApplicable.includes(record.state_id);
  setCell(row, headers, 'state_rationale', reasonFor(record.state_id, applicable));
  setCell(row, headers, 'prototype_source', applicable ? prototypeRef(record.screen_id, record.state_id) : '[NOT APPLICABLE]');
  setCell(row, headers, 'render_method', applicable ? 'STATIC_HTML_CHROME_HEADLESS' : 'NOT_APPLICABLE');
  setCell(row, headers, 'screenshot_file', applicable ? renderFiles(record.screen_id, record.state_id).join(';') : '[NOT APPLICABLE]');
  setCell(row, headers, 'acceptance_test', applicable ? `Gherkin visual semantics for ${record.screen_id}/${record.state_id}` : `Gherkin review xác nhận lý do NOT APPLICABLE cho ${record.screen_id}/${record.state_id}`);
  setCell(row, headers, 'gherkin_file', config.acceptance);
  setCell(row, headers, 'visual_status', applicable ? 'READY_FOR_REVIEW' : 'NOT_APPLICABLE');
  setCell(row, headers, 'blocker', config.blockers.join('; '));
  setCell(row, headers, 'human_reviewer', 'UNASSIGNED');
  setCell(row, headers, 'source_reference', `docs/design/SCREEN_VISUAL_DELIVERY_BACKLOG.csv;design/screens/identity-household/${record.screen_id}/screen-manifest.json;docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW.md`);
});

updateCsv('docs/traceability/Initial_Traceability_Matrix.csv', (record, row, headers) => {
  const updates = {
    'TR-001': {
      bao_phu_trang_thai_visual: '10 screen candidates; 150 state rows tracked; F-042/F-043/F-044/F-051 có dedicated prototype, manifest và 216 PNG trong batch này.',
      trang_thai_visual: 'PARTIAL_EVIDENCE_READY_PENDING_HUMAN_REVIEW',
      nguoi_review_visual: 'PENDING_HUMAN_REVIEW',
      khoang_trong_visual: 'OD-001..003;OD-016;OD-043;OD-065;OD-068..070;ODG-007;ODG-009; actor/permission canonical và human visual review còn mở.'
    },
    'TR-022': {
      bao_phu_trang_thai_visual: 'F-042/F-043/F-044 có 41 state áp dụng và 164 PNG; các màn Operator/Security còn lại chưa thuộc batch này.',
      trang_thai_visual: 'PARTIAL_EVIDENCE_READY_PENDING_HUMAN_REVIEW',
      nguoi_review_visual: 'PENDING_HUMAN_REVIEW',
      khoang_trong_visual: 'UC-SEC-001 chi tiết, permission, Owner Decisions, các màn Operator và human visual review còn mở.'
    },
    'TR-025': {
      bao_phu_trang_thai_visual: '4 screen candidates; 60/60 state assessed; F-041 có 56 PNG và batch này bổ sung F-042 52, F-043 60, F-044 52 PNG.',
      trang_thai_visual: 'F041_F044_EVIDENCE_READY_PENDING_HUMAN_REVIEW',
      nguoi_review_visual: 'PENDING_HUMAN_REVIEW',
      khoang_trong_visual: 'OD-002;OD-003;OD-016;OD-065;OD-068;OD-069;ODG-007;ODG-009;ODG-013;ODG-015; UC-SEC-001 chi tiết và human visual review còn mở.'
    },
    'TR-028': {
      bao_phu_trang_thai_visual: 'F-044 có 13 state áp dụng và 52 PNG; các màn anti-abuse/operator còn lại chưa thuộc batch này.',
      trang_thai_visual: 'F044_EVIDENCE_READY_OTHERS_PENDING',
      nguoi_review_visual: 'PENDING_HUMAN_REVIEW',
      khoang_trong_visual: 'OD-068;OD-069;ODG-007;ODG-009; taxonomy/risk action, màn Operator và human visual review còn mở.'
    }
  };
  const update = updates[record.ma_trace]; if (!update) return;
  for (const [key, value] of Object.entries(update)) setCell(row, headers, key, value);
});

updateCsv('docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW_CHECKLIST.csv', (record, row, headers) => {
  const config = configs[record.screen_id]; if (!config) return;
  for (const key of ['screen_requirement', 'prototype', 'manifest']) setCell(row, headers, key, 'READY');
  for (const key of ['mobile_360x800', 'mobile_390x844', 'mobile_430x932', 'tablet_1024x1366']) setCell(row, headers, key, 'READY_FOR_REVIEW');
  for (const key of ['accessibility_review', 'trust_review', 'child_safety_review', 'ethical_conversion_review', 'human_visual_approval']) setCell(row, headers, key, 'PENDING');
  setCell(row, headers, 'blocker', config.blockers.join('; '));
});

{
  const relative = 'docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW_CHECKLIST.csv';
  const rows = parseCsv(fs.readFileSync(path.join(root, relative), 'utf8'));
  const headers = rows[0];
  const existing = new Set(rows.slice(1).map(row => row[headers.indexOf('screen_id')]));
  for (const [screen, config] of Object.entries(configs)) {
    if (existing.has(screen)) continue;
    const record = {
      screen_id: screen,
      scope: config.useCases.join(';'),
      screen_requirement: 'READY', prototype: 'READY', manifest: 'READY',
      mobile_360x800: 'READY_FOR_REVIEW', mobile_390x844: 'READY_FOR_REVIEW',
      mobile_430x932: 'READY_FOR_REVIEW', tablet_1024x1366: 'READY_FOR_REVIEW',
      accessibility_review: 'PENDING', trust_review: 'PENDING', child_safety_review: 'PENDING',
      ethical_conversion_review: 'PENDING', human_visual_approval: 'PENDING',
      blocker: config.blockers.join('; ')
    };
    rows.push(headers.map(header => record[header] || ''));
  }
  write(relative, csv(rows));
}

function replaceMarked(relative, start, end, content) {
  const filename = path.join(root, relative); let text = fs.readFileSync(filename, 'utf8');
  const block = `${start}\n${content.trim()}\n${end}`;
  const from = text.indexOf(start); const to = text.indexOf(end);
  if (from >= 0 && to > from) text = `${text.slice(0, from)}${block}${text.slice(to + end.length)}`;
  else text = `${text.trimEnd()}\n\n${block}\n`;
  write(relative, text);
}

const gallery = Object.entries(configs).map(([screen, config]) => {
  const applied = states.filter(state => !config.notApplicable.includes(state));
  const links = applied.map(state => `- **${state}:** ${viewports.map(v => `[${v}](../../../design/screens/identity-household/${screen}/${screen}__${state}__${v}__v1.png)`).join(' · ')}`).join('\n');
  return `## ${screen} — ${config.name}\n\n![${screen} DEFAULT 390×844](../../../design/screens/identity-household/${screen}/${screen}__DEFAULT__390x844__v1.png)\n\n- [Requirement](../../requirements/01_identity_household/screens/${screen}.md) · [Prototype](../../../${prototypeRef(screen, 'DEFAULT', 390)}) · [Manifest](../../../design/screens/identity-household/${screen}/screen-manifest.json)\n- Coverage: ${applied.length} state × 4 viewport = ${applied.length * 4} PNG; NOT APPLICABLE: ${config.notApplicable.join(', ') || 'không có'}.\n- Human visual approval: \`PENDING\`.\n\n${links}`;
}).join('\n\n');
replaceMarked('docs/design/galleries/IDENTITY_HOUSEHOLD_SCREEN_GALLERY.md', '<!-- SECURITY_SETTINGS_F042_F051_BEGIN -->', '<!-- SECURITY_SETTINGS_F042_F051_END -->', gallery);

const reviewSection = `## Review candidate — F-042 / F-043 / F-044 / F-051 — 54 state / 4 viewport / v1

- Evidence: 216 PNG từ dedicated deterministic prototype; F-042 52, F-043 60, F-044 52, F-051 52.
- Source: \`${prototypeBase}?screen=<SCREEN_ID>&state=<STATE_ID>&captureWidth=<WIDTH>\`.
- Render: Chrome Headless qua CDP, explicit viewport clip, kích thước PNG được assert.
- User-language gate: \`PASSED\` cho 54 state; quét visible/accessibility copy và fail closed khi có thuật ngữ nội bộ.
- Trust: một CTA chính, hậu quả và điều không đổi được nói rõ; không urgency, badge, claim hoặc upsell tự tạo.
- Accessibility source checks: focus-visible, semantic controls, 44 px targets, LARGE_TEXT và REDUCED_MOTION có render riêng.
- Child safety: không child credential, dữ liệu hồ sơ trẻ, commerce, score, ranking, autoplay hoặc nội dung tự phát.
- Open governance: ${[...new Set(Object.values(configs).flatMap(c => c.owner))].join('; ')}; UC-SEC-001 chi tiết chưa có trong repository.
- Human visual approval: \`PENDING\`; reviewer \`UNASSIGNED\`; chưa tạo visual baseline.`;
replaceMarked('docs/reviews/IDENTITY_HOUSEHOLD_VISUAL_REVIEW.md', '<!-- SECURITY_SETTINGS_F042_F051_BEGIN -->', '<!-- SECURITY_SETTINGS_F042_F051_END -->', reviewSection);

const identityScenarios = `  Scenario: F-043 keeps sign-in secrets hidden across states
    Given deterministic sign-in method data for F-043
    When any applicable F-043 state is rendered
    Then Passkey is explained as a device-verified sign-in method
    And no secret recovery value or internal identifier is visible
    And destructive confirmation keeps a safe cancel action

  Scenario: F-051 separates device permission from other preferences
    Given deterministic settings data for F-051
    When permission required or denied is rendered
    Then only device notifications are described as affected
    And text size captions motion and data saving remain independent
    And analytics consent is not inferred or preselected`;
replaceMarked('tests/acceptance/identity_household/ui/UC-FAM-001_identity_visual.feature', '  # SECURITY_SETTINGS_F043_F051_BEGIN', '  # SECURITY_SETTINGS_F043_F051_END', identityScenarios);

const deviceScenarios = `  Scenario: F-042 explains revoke impact before and after confirmation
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
    And no unsupported severity or precise location is shown`;
replaceMarked('tests/acceptance/identity_household/ui/UC-FAM-003_device_visual.feature', '  # SECURITY_SETTINGS_F042_F044_BEGIN', '  # SECURITY_SETTINGS_F042_F044_END', deviceScenarios);

process.stdout.write(JSON.stringify({screens: Object.keys(configs), manifests: 4, requirements: 4, applicableStates: 54, renders: 216}, null, 2));
