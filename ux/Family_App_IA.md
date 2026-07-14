# Family App Information Architecture

## Navigation chuẩn
- Hôm nay
- Quét & Chơi (primary action)
- Thư viện
- Gia đình
- Tài khoản

Shop/Catalogue truy cập từ Hôm nay và Thư viện; Play Mode là full-screen và không hiển thị billing/settings. Parent Mode bảo vệ bằng parent gate/re-auth.

## UX baseline
- Guest có thể xem sản phẩm trước login.
- Mỗi adult dùng account riêng; invite hiển thị rõ role, child và pack scope.
- Mọi entitlement có badge `Sở hữu`, `Được chia sẻ`, `Thuê bao`, `Dùng thử`.
- Màn hình activation giải thích public code khác private code.
- Security Center cho xem/revoke devices/sessions.
- WCAG 2.2 AA và hướng dẫn mobile; touch target tham chiếu 48dp [S13-S15].

Chi tiết 52 màn hình Family App nằm trong `Screen_Spec_Catalogue.csv`.
