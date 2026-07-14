# Thẻ vật lý, ownership và chống leak

## Hai loại mã
1. **Public Card ID**: in trên thẻ để nhận diện Card Master/Edition. Bị chụp vẫn không mở paid content.
2. **Private Pack Activation Secret**: duy nhất theo PackInstance, ẩn dưới lớp cào/insert niêm phong, tối thiểu 128-bit, dùng một lần, server chỉ lưu HMAC/hash.

## Claim
Authenticated Owner + recent auth + rate limit + app/device integrity → verify secret, batch, recall → atomic claim → create OwnershipRight → grant Household Access → issue device/offline licenses.

## Transfer
Unclaimed pack có thể tặng. Claimed pack cần transfer request, recipient acceptance, cooling-off, audit và thu hồi grant/license cũ. Support override cần proof và dual approval.

## Identifier
Batch/serial có thể thiết kế theo hướng tương thích GS1 Digital Link khi cần mở rộng chuỗi cung ứng [S11], nhưng GS1 không bắt buộc cho MVP.
