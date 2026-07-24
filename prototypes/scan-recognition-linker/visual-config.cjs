const canonicalStates = [
  'DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE',
  'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_REQUIRED', 'PERMISSION_DENIED',
  'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION',
  'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'
];

const familyViewports = ['360x800', '390x844', '430x932', '1024x1366'];
const operatorViewports = ['1280x800', '1440x1024'];

const screens = {
  'F-028': {
    name: 'Quét thẻ',
    module: 'MOD-SCAN',
    actor: 'Caregiver được xác thực trong ngữ cảnh chơi được phép',
    plane: 'CHILD_PLAY',
    layer: 'WONDER',
    featureIds: ['SCAN-001'],
    useCaseIds: ['UC-SCAN-001.01', 'UC-SCAN-001.02', 'UC-SCAN-001.03', 'UC-SCAN-001.05'],
    businessRules: ['BR-SCAN-001', 'BR-SCAN-002', 'BR-SCAN-003', 'BR-SCAN-004', 'BR-SCAN-005', 'BR-ENT-001', 'BR-ENT-008'],
    requirement: 'docs/requirements/05_scan_recognition_linker/screens/F-028.md',
    acceptance: 'tests/acceptance/scan_recognition_linker/visual_batches.feature',
    viewports: familyViewports,
    applicable: ['DEFAULT', 'LOADING', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_REQUIRED', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'REDUCED_MOTION', 'LARGE_TEXT'],
    blocked: [],
    batches: ['A', 'C'],
    logoVariant: 'MARK',
    brandAssets: ['design/brand/active-playbook-mark.png'],
    ownerDecisions: ['OD-020', 'OD-021', 'OD-022', 'OD-023', 'OD-024', 'ODG-OFF-001', 'ODG-OFF-002'],
    blockers: ['Camera mode, code profile, numeric card limit and role-specific controls remain excluded from the rendered copy.'],
    variants: {
      SUCCESS: ['CARD_CONFIRMED', 'DUPLICATE_IGNORED'],
      ERROR_RECOVERABLE: ['NOT_RECOGNIZED', 'CAMERA_UNAVAILABLE', 'MAPPING_UNAVAILABLE'],
      ERROR_BLOCKING: ['EDITION_RECALLED', 'EDITION_RETIRED', 'VERSION_MISMATCH', 'MAPPING_INTEGRITY_FAILED'],
      OFFLINE: ['VERIFIED_LOCAL', 'LOCAL_DATA_MISSING']
    },
    emotional: {
      desired_emotional_state: 'Bình tĩnh, chủ động và có một chút tò mò khi thẻ được nhận diện.',
      primary_perceived_risk: 'Người dùng có thể lo máy ảnh lưu hình hoặc quét thẻ tự mở quyền sử dụng.',
      trust_evidence: 'Copy nêu rõ xử lý tạm thời, manual path và quyền sử dụng không tự thay đổi.',
      cognitive_load_budget: 'Ba nhóm: hướng dẫn, khung quét, thẻ đã chọn; một hành động chính.',
      autonomy: 'Có thể dừng, chuyển sang chọn thủ công hoặc đóng.',
      competence: 'Phản hồi cụ thể cho nhận diện, lỗi, recall và permission.',
      relatedness: 'Ngôn ngữ hỗ trợ, không đổ lỗi hoặc dùng trạng thái sai.',
      delight_moment: 'Xác nhận thẻ nhẹ nhàng, không chặn thao tác và có reduced-motion.',
      ethical_conversion: 'Không commerce, urgency, upsell hoặc paywall.',
      child_safety: 'Không lưu frame mặc định, không autoplay, score, shame hoặc child commerce.',
      exit_feeling: 'Người dùng biết thẻ nào được chọn và điều gì chưa thay đổi.'
    }
  },
  'F-029': {
    name: 'Chọn thẻ theo cách khác',
    module: 'MOD-SCAN',
    actor: 'Caregiver được xác thực trong ngữ cảnh chơi được phép',
    plane: 'CHILD_PLAY',
    layer: 'WONDER',
    featureIds: ['SCAN-001'],
    useCaseIds: ['UC-SCAN-001.02', 'UC-SCAN-001.03', 'UC-SCAN-001.04', 'UC-SCAN-001.05'],
    businessRules: ['BR-SCAN-002', 'BR-SCAN-003', 'BR-SCAN-004', 'BR-SCAN-005', 'BR-SCAN-006', 'BR-ENT-001', 'BR-ENT-008'],
    requirement: 'docs/requirements/05_scan_recognition_linker/screens/F-029.md',
    acceptance: 'tests/acceptance/scan_recognition_linker/visual_batches.feature',
    viewports: familyViewports,
    applicable: ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT'],
    blocked: [],
    batches: ['A', 'B', 'C'],
    logoVariant: 'MARK',
    brandAssets: ['design/brand/active-playbook-mark.png'],
    ownerDecisions: ['OD-021', 'OD-022', 'OD-023', 'OD-024', 'ODG-LINK-003', 'ODG-OFF-001', 'ODG-OFF-002'],
    blockers: ['READ_ONLY uses only a coarse unavailable outcome and does not expose entitlement sequencing, commerce or a child paywall.'],
    variants: {
      ERROR_BLOCKING: ['EDITION_RECALLED', 'EDITION_RETIRED']
    },
    emotional: {
      desired_emotional_state: 'Được hỗ trợ, không bị phụ thuộc vào máy ảnh và dễ kiểm soát danh sách.',
      primary_perceived_risk: 'Người dùng có thể hiểu chọn thẻ là sở hữu hoặc thấy một paywall trong bề mặt chơi.',
      trust_evidence: 'Chỉ hiển thị thẻ đã được kiểm tra; copy nói danh sách và quyền chưa thay đổi.',
      cognitive_load_budget: 'Ba nhóm: tìm kiếm, danh sách, thẻ đã chọn.',
      autonomy: 'Có thể tìm, chọn, bỏ chọn, quay lại máy ảnh hoặc đóng.',
      competence: 'Empty/error chỉ rõ cách sửa mà không dùng ngôn ngữ phán xét.',
      relatedness: 'Phản hồi mời người lớn và trẻ tiếp tục cùng nhau.',
      delight_moment: 'Thẻ được thêm bằng xác nhận tĩnh, không hiệu ứng vô hạn.',
      ethical_conversion: 'Không commerce, urgency, upsell hoặc paywall.',
      child_safety: 'Không quảng cáo, autoplay, score, ranking hoặc wrong-answer.',
      exit_feeling: 'Người dùng biết danh sách hiện tại và có thể chủ động tiếp tục.'
    }
  },
  'F-030': {
    name: 'Kết quả kết hợp thẻ',
    module: 'MOD-LINKER at MOD-SESSION boundary',
    actor: 'Caregiver và trẻ cùng xem trong ngữ cảnh được phép',
    plane: 'CHILD_PLAY',
    layer: 'WONDER',
    featureIds: ['LINK-001'],
    useCaseIds: ['UC-LINK-001.01', 'UC-LINK-001.02', 'UC-LINK-001.03', 'UC-LINK-001.04', 'UC-LINK-001.05'],
    businessRules: ['BR-LINK-001', 'BR-LINK-002', 'BR-LINK-004', 'BR-LINK-005', 'BR-LINK-006', 'BR-LINK-007', 'BR-LINK-008', 'BR-LINK-013', 'BR-LINK-018'],
    requirement: 'docs/requirements/05_scan_recognition_linker/screens/F-030.md',
    acceptance: 'tests/acceptance/scan_recognition_linker/visual_batches.feature',
    viewports: familyViewports,
    applicable: ['DEFAULT', 'LOADING', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT'],
    blocked: [],
    batches: ['B', 'C'],
    logoVariant: 'MARK',
    brandAssets: ['design/brand/active-playbook-mark.png'],
    ownerDecisions: ['OD-023', 'OD-024', 'OD-025', 'ODG-LINK-001', 'ODG-LINK-003', 'ODG-LINK-005', 'ODG-OFF-001', 'ODG-OFF-002'],
    blockers: ['CONFIRMATION is NOT_APPLICABLE until a durable RealityMode confirmation policy is approved; no control or screenshot is inferred.', 'READ_ONLY presents only coarse play availability and never exposes entitlement sequencing or paywall language.'],
    variants: {
      SUCCESS: ['FACTUAL', 'CONTEXTUAL', 'IMAGINARY'],
      ERROR_RECOVERABLE: ['UNRESOLVED', 'CONTENT_NOT_AVAILABLE'],
      ERROR_BLOCKING: ['SAFETY_BLOCKED', 'VERSION_MISMATCH', 'PROVENANCE_INCOMPLETE'],
      OFFLINE: ['OFFLINE_DATA_MISSING', 'OFFLINE_RECALL_BLOCKED'],
      REDUCED_MOTION: ['FACTUAL', 'CONTEXTUAL', 'IMAGINARY'],
      LARGE_TEXT: ['FACTUAL', 'CONTEXTUAL', 'IMAGINARY']
    },
    emotional: {
      desired_emotional_state: 'Bình tĩnh, tò mò và hiểu rõ điều có thật, có điều kiện hoặc tưởng tượng.',
      primary_perceived_risk: 'Người dùng có thể nhầm tưởng tượng là thật, hiểu kết quả như điểm số hoặc nghĩ nội dung tự phát.',
      trust_evidence: 'Reality wording rõ, safety block không có nút tiếp tục và mọi start đều là hành động chủ động.',
      cognitive_load_budget: 'Ba nhóm: thẻ, lời giải thích, hành động tiếp theo.',
      autonomy: 'Có thể tiếp tục khi outcome cho phép, đổi thẻ hoặc dừng; imaginary result không có play action khi confirmation policy chưa được duyệt.',
      competence: 'Kết quả giải thích điều hệ thống biết mà không chấm đúng sai.',
      relatedness: 'Copy khuyến khích khám phá cùng nhau.',
      delight_moment: 'Card Portal chỉ là chuyển tiếp tiết chế và bị loại trong reduced-motion.',
      ethical_conversion: 'Không commerce, urgency, upsell hoặc child paywall.',
      child_safety: 'Không wrong-answer, score, runtime AI, autoplay hoặc safety override.',
      exit_feeling: 'Người dùng biết kết quả, giới hạn và quyền dừng lại.'
    }
  },
  'O-008': {
    name: 'Biên tập quan hệ và quy tắc kết hợp',
    module: 'MOD-KNOW with MOD-RELEASE and MOD-SAFETY boundaries',
    actor: 'Authorized assigned workforce operator; AI Agent cannot approve or publish',
    plane: 'OPERATOR',
    layer: 'TRUST',
    featureIds: ['LINK-001'],
    useCaseIds: ['UC-LINK-001.01', 'UC-LINK-001.02', 'UC-LINK-001.04', 'UC-LINK-001.06'],
    businessRules: ['BR-LINK-001', 'BR-LINK-003', 'BR-LINK-011', 'BR-LINK-020', 'BR-LINK-021', 'BR-LINK-022', 'BR-LINK-023', 'BR-LINK-025', 'BR-LINK-026', 'BR-LINK-027', 'BR-LINK-028'],
    requirement: 'docs/requirements/05_scan_recognition_linker/screens/O-008.md',
    acceptance: 'tests/acceptance/scan_recognition_linker/visual_batches.feature',
    viewports: operatorViewports,
    applicable: ['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'],
    blocked: [],
    batches: ['D'],
    logoVariant: 'HORIZONTAL_LOCKUP',
    brandAssets: ['design/brand/active-playbook-lockup-horizontal.png'],
    ownerDecisions: ['OD-023', 'OD-024', 'OD-025', 'OD-061', 'ODG-LINK-001', 'ODG-LINK-004', 'ODG-LINK-005', 'ODG-OPS-LINK-001', 'ODG-OPS-LINK-002', 'ODG-OPS-LINK-003', 'ODG-OPS-LINK-004'],
    blockers: ['Final golden governance, queue policy, permission split, recall-impact completeness and human visual reviewer remain pending.'],
    emotional: {
      desired_emotional_state: 'Chính xác, kiểm soát được và hiểu rõ bước nào chỉ là bản nháp hoặc bằng chứng.',
      primary_perceived_risk: 'Operator có thể nhầm kiểm tra đạt với phê duyệt hoặc vô tình thay đổi bản đang dùng hay recall.',
      trust_evidence: 'Bản nháp/bản đang dùng tách rõ, read-only comparison và recall handoff minh bạch.',
      cognitive_load_budget: 'Bốn nhóm: relation, evidence, validation, governed next step.',
      autonomy: 'Có thể lưu, so sánh, chạy kiểm tra, quay lại hoặc gửi review theo quyền.',
      competence: 'Field-level messages và diff cụ thể, không lỗi chung chung.',
      relatedness: 'Handoff chỉ rõ nhóm chuyên môn tiếp theo mà không impersonate reviewer.',
      delight_moment: 'Không cần Wonder trang trí; phản hồi xác định và dễ đọc là phần thưởng.',
      ethical_conversion: 'Không commerce, urgency, gamification hoặc dark pattern.',
      child_safety: 'Không production child data, Agent approval, autoplay hoặc child surface.',
      exit_feeling: 'Operator biết điều gì đã lưu, điều gì chưa được duyệt và bản đang dùng không đổi.'
    }
  }
};

function stateStatus(screen, state) {
  if (!screen.applicable.includes(state)) return 'NOT_APPLICABLE';
  if (screen.blocked.includes(state)) return 'RENDER_BLOCKED';
  return 'REVIEW_PENDING';
}

function variantsFor(screen, state) {
  return screen.variants?.[state] || [null];
}

function versionForVariant(variant, index) {
  return variant ? index + 1 : 1;
}

module.exports = {canonicalStates, familyViewports, operatorViewports, screens, stateStatus, variantsFor, versionForVariant};
