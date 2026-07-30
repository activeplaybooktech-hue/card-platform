import { AppError } from "@active-playbook/errors";

export class IdentityHttpError extends AppError {
  public constructor(
    code: string,
    message: string,
    public readonly statusCode: number,
    retryable = false,
    details: Readonly<Record<string, unknown>> = {}
  ) {
    super(code, message, retryable, details);
  }
}

const definitions = {
  AUTH_INVALID_CREDENTIALS: [401, "Thông tin đăng nhập chưa đúng. Hãy thử lại.", true],
  AUTH_OTP_EXPIRED: [410, "Mã xác minh đã hết hạn. Hãy yêu cầu mã mới.", true],
  AUTH_OTP_REPLAYED: [409, "Mã xác minh này không còn dùng được. Hãy yêu cầu mã mới.", false],
  AUTH_RECENT_LOGIN_REQUIRED: [403, "Vui lòng xác thực lại để tiếp tục.", true],
  AUTH_ACCOUNT_SUSPENDED: [403, "Tài khoản đang được bảo vệ. Vui lòng liên hệ hỗ trợ.", false],
  AUTH_ACCOUNT_CONFLICT: [
    409,
    "Chưa thể hoàn tất vì thông tin tài khoản đang được kiểm tra.",
    false
  ],
  AUTH_RECOVERY_CONFLICT: [
    409,
    "Tài khoản vừa thay đổi. Hãy bắt đầu lại bước lấy lại quyền truy cập.",
    true
  ],
  FAMILY_ACCESS_DENIED: [
    403,
    "Bạn không có quyền truy cập gia đình này. Thông tin hiện có chưa bị thay đổi.",
    false
  ],
  FAMILY_LAST_OWNER_REQUIRED: [
    409,
    "Gia đình cần luôn có một chủ tài khoản. Thông tin hiện có chưa bị thay đổi.",
    false
  ],
  FAMILY_MEMBER_LIMIT: [
    409,
    "Tài khoản đã đạt giới hạn gia đình được tham gia. Hãy xem lại các gia đình hiện có.",
    false
  ],
  FAMILY_INVITE_EXPIRED: [
    410,
    "Lời mời đã hết hạn. Gia đình và quyền truy cập hiện có chưa bị thay đổi.",
    false
  ],
  FAMILY_INVITE_REVOKED: [
    410,
    "Lời mời đã được thu hồi. Gia đình và quyền truy cập hiện có chưa bị thay đổi.",
    false
  ],
  FAMILY_INVITE_ALREADY_USED: [
    409,
    "Lời mời này đã được xử lý. Hãy tải lại để xem trạng thái mới nhất.",
    false
  ],
  FAMILY_CHILD_SCOPE_INVALID: [
    422,
    "Phạm vi trẻ được chọn không còn hợp lệ. Hãy tải lại và chọn lại.",
    true
  ],
  CHILD_PROFILE_MINIMUM_DATA: [
    422,
    "Hãy chọn nhóm tuổi và ngôn ngữ để tiếp tục. Chưa có hồ sơ nào được lưu.",
    true
  ],
  IDEMPOTENCY_KEY_REUSED: [409, "Yêu cầu đã thay đổi. Hãy thử lại từ đầu.", false],
  STALE_RESOURCE_VERSION: [
    409,
    "Thông tin vừa được thay đổi. Hãy tải lại trước khi tiếp tục.",
    true
  ],
  SESSION_REVOKED: [401, "Phiên đăng nhập đã kết thúc. Vui lòng đăng nhập lại.", false],
  DEVICE_ALREADY_REVOKED: [409, "Thiết bị này đã không còn quyền truy cập.", false],
  SESSION_ALREADY_REVOKED: [409, "Phiên đăng nhập này đã kết thúc.", false],
  SECURITY_ALERT_ALREADY_ACKNOWLEDGED: [409, "Cảnh báo này đã được xác nhận trước đó.", false],
  RESOURCE_NOT_FOUND: [404, "Không tìm thấy thông tin được yêu cầu.", false],
  SHARED_DEVICE_STATE_CONFLICT: [
    409,
    "Chế độ dùng chung vừa thay đổi. Hãy tải lại trước khi tiếp tục.",
    true
  ],
  SHARED_DEVICE_MODE_DISABLED: [409, "Chế độ dùng chung hiện đã tắt.", false],
  SHARED_DEVICE_MODE_POLICY_DENIED: [403, "Thiết bị này chưa thể dùng chế độ dùng chung.", false],
  SHARED_DEVICE_NO_ELIGIBLE_ADULT: [409, "Chưa có người lớn đủ điều kiện để tiếp tục.", true],
  DEVICE_LIMIT_REACHED: [
    409,
    "Đã đạt số thiết bị được tin cậy. Hãy thu hồi một thiết bị cũ trước.",
    false
  ],
  RATE_LIMITED: [429, "Bạn thao tác quá nhanh. Vui lòng thử lại sau.", true],
  AUDIT_WRITE_FAILED: [503, "Hệ thống tạm thời chưa thể thực hiện thao tác này.", true],
  SERVICE_PERMISSION_DENIED: [403, "Bạn không có quyền thực hiện thao tác này.", false],
  TRACE_CONTEXT_MISSING: [400, "Yêu cầu chưa đầy đủ. Vui lòng thử lại.", true]
} as const;

export type IdentityErrorCode = keyof typeof definitions;

export const identityError = (
  code: IdentityErrorCode,
  details: Readonly<Record<string, unknown>> = {}
): IdentityHttpError => {
  // The key is constrained to the closed IdentityErrorCode union above.
  // eslint-disable-next-line security/detect-object-injection
  const [statusCode, message, retryable] = definitions[code];
  return new IdentityHttpError(code, message, statusCode, retryable, details);
};
