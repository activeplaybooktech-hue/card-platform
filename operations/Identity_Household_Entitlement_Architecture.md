# Identity, Household, Device và Entitlement

## Nguyên tắc
- Một người lớn = một account riêng; không chia sẻ credential. Các mô hình Family Sharing phổ biến cũng tách account cá nhân khỏi quyền chia sẻ [S1-S3].
- Trẻ không đăng nhập; ChildProfile không phải security principal.
- Purchaser Account giữ OwnershipRight; Household nhận AccessGrant; member nhận quyền qua HouseholdMembership.
- Passkey ưu tiên, OTP/social fallback; session/device quản trị theo NIST/OWASP và Supabase [S4-S7].
- App integrity dùng như risk signal qua App Attest/Play Integrity [S9-S10].

## Baseline đề xuất để review
- 1 Owner, 1 Co-admin, tối đa 4 Caregiver.
- Tối đa 3 trusted devices/account, 10/household.
- Tối đa 2 phiên chơi đồng thời trong consumer plan.
- Owner offline license 30 ngày; Caregiver 14 ngày.
- Các giới hạn là policy server-side và phải được pilot, không hard-code.

## Không dùng IP/GPS làm khóa cứng
Gia đình có thể di chuyển, dùng mạng di động hoặc ông bà chăm trẻ. Hệ thống dùng invite, separate accounts, trusted devices, concurrent leases, risk scoring và step-up; không coi một địa chỉ IP là bằng chứng duy nhất.
