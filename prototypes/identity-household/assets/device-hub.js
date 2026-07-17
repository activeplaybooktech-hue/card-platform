/* Dedicated deterministic BA renderer for F-041. No network or production data. */
(() => {
  const devices = {
    current: {
      kind: 'phone',
      name: 'Điện thoại của An',
      platform: 'Android',
      activity: 'Hôm nay, 08:42',
      area: 'Khu vực gần đúng: TP. Hồ Chí Minh',
      status: 'Thiết bị này',
      action: 'Đổi tên'
    },
    unknown: {
      kind: 'laptop',
      name: 'Máy tính Windows',
      platform: 'Windows',
      activity: 'Hôm qua, 21:15',
      area: 'Khu vực gần đúng: Hà Nội',
      status: 'Bạn chưa xác nhận',
      action: 'Xem'
    },
    tablet: {
      kind: 'tablet',
      name: 'Máy tính bảng gia đình',
      platform: 'Máy tính bảng',
      activity: '14/07/2026, 18:20',
      area: 'Khu vực gần đúng: Đà Nẵng',
      status: 'Đã lâu không dùng',
      action: 'Xem'
    }
  };

  const views = {
    DEFAULT: {
      tone: 'default', mode: 'list', symbol: '✓',
      overline: 'THIẾT BỊ ĐANG DÙNG TÀI KHOẢN',
      title: 'Bạn nhận ra các thiết bị này chứ?',
      copy: 'Xem lần hoạt động gần đây và khu vực gần đúng. Vị trí chính xác không được hiển thị.',
      primary: 'Xem thiết bị cần kiểm tra', secondary: 'Đăng xuất khỏi các thiết bị khác',
      notice: 'Danh sách được cập nhật lúc 08:42 hôm nay',
      noticeCopy: 'Chưa có thiết bị nào bị đăng xuất trên màn hình này.',
      heroLabel: 'Minh họa những thiết bị đang dùng tài khoản'
    },
    LOADING: {
      tone: 'loading', mode: 'loading', symbol: '', disabled: true,
      overline: 'ĐANG LẤY THÔNG TIN MỚI NHẤT',
      title: 'Đang kiểm tra các thiết bị',
      copy: 'Vui lòng chờ trong khi thông tin hoạt động gần đây được cập nhật.',
      primary: 'Đang cập nhật…', secondary: 'Quay lại',
      notice: 'Chưa thể thao tác trong lúc này',
      noticeCopy: 'Không có thay đổi nào được thực hiện khi đang chờ.',
      heroLabel: 'Đang chuẩn bị danh sách thiết bị'
    },
    EMPTY: {
      tone: 'empty', mode: 'current-only', symbol: '1',
      overline: 'CHỈ CÓ THIẾT BỊ NÀY',
      title: 'Không có thiết bị nào khác',
      copy: 'Tài khoản hiện chỉ được dùng trên thiết bị bạn đang cầm.',
      primary: 'Xem thiết bị này', secondary: 'Quay lại',
      notice: 'Không có thiết bị khác trong danh sách',
      noticeCopy: 'Quyền truy cập hiện tại không thay đổi.',
      heroLabel: 'Chỉ có thiết bị hiện tại đang dùng tài khoản'
    },
    SUCCESS: {
      tone: 'success', mode: 'current-only', symbol: '✓',
      overline: 'ĐÃ HOÀN TẤT',
      title: 'Các thiết bị khác đã được đăng xuất',
      copy: 'Thiết bị này vẫn hoạt động. Những thiết bị còn lại cần đăng nhập lại để tiếp tục.',
      primary: 'Xem thiết bị này', secondary: 'Quay lại cài đặt',
      notice: 'Thay đổi đã được ghi nhận',
      noticeCopy: 'Danh sách bên dưới chỉ còn thiết bị bạn đang dùng.',
      heroLabel: 'Thiết bị hiện tại vẫn đang dùng tài khoản'
    },
    ERROR_RECOVERABLE: {
      tone: 'warning', mode: 'last-known', symbol: '↻',
      overline: 'THÔNG TIN CÓ THỂ CHƯA MỚI',
      title: 'Chưa thể cập nhật danh sách',
      copy: 'Kết nối vừa bị gián đoạn. Bạn có thể xem bản đã lưu gần nhất hoặc thử lại.',
      primary: 'Thử lại', secondary: 'Quay lại',
      notice: 'Đang hiển thị bản lúc 08:42 hôm nay',
      noticeCopy: 'Lần thử vừa rồi chưa đăng xuất hoặc đổi tên thiết bị nào.',
      heroLabel: 'Danh sách thiết bị đang chờ được cập nhật'
    },
    ERROR_BLOCKING: {
      tone: 'blocking', mode: 'blocked', symbol: '!',
      overline: 'ĐÃ DỪNG AN TOÀN',
      title: 'Tạm thời chưa thể mở danh sách',
      copy: 'Chúng tôi chưa thể xác nhận thông tin nên không hiển thị các thiết bị.',
      primary: 'Quay lại', secondary: 'Nhận trợ giúp',
      notice: 'Không có thay đổi nào được thực hiện',
      noticeCopy: 'Bạn có thể quay lại sau hoặc mở phần trợ giúp.',
      heroLabel: 'Danh sách thiết bị đang tạm dừng'
    },
    OFFLINE: {
      tone: 'offline', mode: 'last-known', symbol: '↯',
      overline: 'KHÔNG CÓ KẾT NỐI MẠNG',
      title: 'Đang xem thông tin đã lưu gần nhất',
      copy: 'Hãy kết nối lại trước khi đổi tên hoặc đăng xuất một thiết bị.',
      primary: 'Thử kết nối lại', secondary: 'Quay lại',
      notice: 'Chưa thể gửi thay đổi',
      noticeCopy: 'Thông tin bên dưới có thể chưa phản ánh hoạt động mới.',
      heroLabel: 'Danh sách thiết bị chưa kết nối mạng'
    },
    PERMISSION_DENIED: {
      tone: 'denied', mode: 'blocked', symbol: '!',
      overline: 'THÔNG TIN ĐƯỢC BẢO VỆ',
      title: 'Bạn chưa thể xem các thiết bị',
      copy: 'Tài khoản đang dùng chưa được phép xem hoặc quản lý thông tin này.',
      primary: 'Quay lại', secondary: 'Nhận trợ giúp',
      notice: 'Không có thông tin thiết bị nào được hiển thị',
      noticeCopy: 'Không có quyền hoặc dữ liệu nào được thay đổi.',
      heroLabel: 'Thông tin thiết bị đang được bảo vệ'
    },
    SESSION_EXPIRED: {
      tone: 'expired', mode: 'blocked', symbol: '◷',
      overline: 'CẦN ĐĂNG NHẬP LẠI',
      title: 'Lần đăng nhập đã hết hạn',
      copy: 'Đăng nhập lại để bảo vệ tài khoản và tiếp tục xem các thiết bị.',
      primary: 'Đăng nhập lại', secondary: 'Quay lại',
      notice: 'Danh sách đã được ẩn',
      noticeCopy: 'Không có thay đổi nào được ghi nhận trước khi bạn đăng nhập lại.',
      heroLabel: 'Danh sách thiết bị đang được bảo vệ'
    },
    READ_ONLY: {
      tone: 'readonly', mode: 'readonly', symbol: 'i',
      overline: 'CHỈ XEM THÔNG TIN',
      title: 'Bạn có thể xem nhưng chưa thể thay đổi',
      copy: 'Tên thiết bị, lần hoạt động gần đây và khu vực gần đúng vẫn được hiển thị.',
      primary: 'Quay lại', secondary: 'Nhận trợ giúp',
      notice: 'Các thao tác thay đổi đang được ẩn',
      noticeCopy: 'Không có thiết bị nào bị đổi tên hoặc đăng xuất.',
      heroLabel: 'Danh sách thiết bị ở chế độ chỉ xem'
    },
    CONFIRMATION: {
      tone: 'confirmation', mode: 'confirm', symbol: '?',
      overline: 'KIỂM TRA THIẾT BỊ CHƯA NHẬN RA',
      title: 'Bạn không nhận ra máy tính này?',
      copy: 'Hãy xem lại lần hoạt động và khu vực gần đúng trước khi quyết định bước tiếp theo.',
      primary: 'Kiểm tra thiết bị này', secondary: 'Quay lại danh sách',
      notice: 'Chưa có thay đổi nào được thực hiện',
      noticeCopy: 'Mở chi tiết không tự đăng xuất thiết bị.',
      heroLabel: 'Một máy tính đang được chọn để kiểm tra'
    },
    DESTRUCTIVE_CONFIRMATION: {
      tone: 'destructive', mode: 'destructive', symbol: '!',
      overline: 'KIỂM TRA TRƯỚC KHI ĐĂNG XUẤT',
      title: 'Đăng xuất khỏi các thiết bị khác?',
      copy: 'Thiết bị này vẫn hoạt động. Hai thiết bị còn lại sẽ cần đăng nhập lại.',
      primary: 'Đăng xuất thiết bị khác', secondary: 'Hủy',
      notice: 'Chỉ tiếp tục nếu bạn nhận ra tác động',
      noticeCopy: 'Thao tác chỉ hoàn tất sau khi hệ thống xác nhận thành công.',
      heroLabel: 'Hai thiết bị khác sắp được đăng xuất'
    },
    REDUCED_MOTION: {
      tone: 'reduced', mode: 'list', symbol: '✓',
      overline: 'THIẾT BỊ ĐANG DÙNG TÀI KHOẢN',
      title: 'Bạn nhận ra các thiết bị này chứ?',
      copy: 'Các chuyển động không cần thiết đã được giảm; thông tin và hành động vẫn giữ nguyên.',
      primary: 'Xem thiết bị cần kiểm tra', secondary: 'Đăng xuất khỏi các thiết bị khác',
      notice: 'Đã giảm chuyển động',
      noticeCopy: 'Danh sách được cập nhật lúc 08:42 hôm nay.',
      heroLabel: 'Những thiết bị đang dùng tài khoản'
    },
    LARGE_TEXT: {
      tone: 'large', mode: 'list', symbol: '✓',
      overline: 'THIẾT BỊ ĐANG DÙNG TÀI KHOẢN',
      title: 'Bạn nhận ra các thiết bị này chứ?',
      copy: 'Cuộn để xem tên, lần hoạt động gần đây và khu vực gần đúng của từng thiết bị.',
      primary: 'Xem thiết bị cần kiểm tra', secondary: 'Đăng xuất khỏi các thiết bị khác',
      notice: 'Chữ lớn đang được bật',
      noticeCopy: 'Nội dung có thể cuộn và không làm mất hành động.',
      heroLabel: 'Những thiết bị đang dùng tài khoản'
    }
  };

  const deviceIcon = kind => `<span class="device-hub-icon ${kind}" aria-hidden="true"><i></i><b></b></span>`;
  const deviceRow = (device, options = {}) => `<article class="device-hub-row ${options.emphasis ? 'is-emphasis' : ''}">
      ${deviceIcon(device.kind)}
      <span class="device-hub-row-copy">
        <strong>${device.name}</strong>
        <small>${device.platform} · ${device.activity}</small>
        <small>${device.area}</small>
      </span>
      <span class="device-hub-row-side">
        <small class="${options.emphasis ? 'needs-check' : ''}"><i aria-hidden="true"></i>${device.status}</small>
        ${options.readonly ? '' : `<a href="#" aria-label="${device.action} ${device.name}">${device.action}</a>`}
      </span>
    </article>`;

  const list = mode => {
    const readonly = mode === 'last-known' || mode === 'readonly';
    const items = mode === 'current-only'
      ? deviceRow(devices.current, {readonly})
      : [
          deviceRow(devices.current, {readonly}),
          deviceRow(devices.unknown, {readonly, emphasis: true}),
          deviceRow(devices.tablet, {readonly})
        ].join('');
    return `<section class="device-hub-list ${readonly ? 'is-readonly' : ''}" aria-label="Danh sách thiết bị đang dùng tài khoản">
      <div class="device-hub-list-heading"><strong>${mode === 'current-only' ? 'Thiết bị hiện tại' : 'Thiết bị gần đây'}</strong><small>${mode === 'current-only' ? '1 thiết bị' : '3 thiết bị'}</small></div>
      ${items}
    </section>`;
  };

  const loading = `<section class="device-hub-list device-hub-loading" aria-label="Đang lấy danh sách thiết bị">
    ${[1, 2, 3].map(() => `<div class="device-hub-skeleton"><span></span><p><i></i><b></b><em></em></p><small></small></div>`).join('')}
  </section>`;

  const blocked = view => `<section class="device-hub-result ${view.tone}" aria-live="polite">
    <span aria-hidden="true">${view.symbol}</span>
    <span><strong>${view.notice}</strong><small>${view.noticeCopy}</small></span>
  </section>`;

  const confirmation = view => {
    const selected = view.mode === 'confirm' ? devices.unknown : devices.current;
    return `<section class="device-hub-confirm-card ${view.tone}" aria-label="Thông tin cần kiểm tra trước khi tiếp tục">
      ${deviceIcon(selected.kind)}
      <span class="device-hub-confirm-copy">
        <strong>${selected.name}</strong>
        <small>${view.mode === 'confirm' ? selected.activity : 'Thiết bị này vẫn tiếp tục hoạt động'}</small>
        <small>${view.mode === 'confirm' ? selected.area : 'Hai thiết bị khác cần đăng nhập lại'}</small>
      </span>
      <span class="device-hub-confirm-symbol" aria-hidden="true">${view.symbol}</span>
    </section>`;
  };

  window.renderF041 = (state, item) => {
    const view = views[state];
    if (!view || !item) return typeof renderNotReady === 'function' ? renderNotReady() : '';
    document.documentElement.dataset.visualReviewReady = 'true';
    const stateClass = `device-hub-state-${state.toLowerCase().replaceAll('_', '-')}`;
    let content;
    if (view.mode === 'loading') content = loading;
    else if (view.mode === 'blocked') content = blocked(view);
    else if (view.mode === 'confirm' || view.mode === 'destructive') content = confirmation(view);
    else content = list(view.mode);

    return `<article class="device-hub-screen ${stateClass}">
      <div class="device-hub-glow device-hub-glow-teal" aria-hidden="true"></div>
      <div class="device-hub-glow device-hub-glow-blue" aria-hidden="true"></div>
      <header class="device-hub-header">
        <a class="device-hub-back" href="#" aria-label="Quay lại phần cài đặt">←</a>
        <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
        <a class="device-hub-help" href="#">Trợ giúp</a>
      </header>
      <section class="device-hub-stage" aria-label="${view.heroLabel}">
        <span class="device-hub-orbit device-hub-orbit-outer" aria-hidden="true"></span>
        <span class="device-hub-orbit device-hub-orbit-inner" aria-hidden="true"></span>
        <span class="device-hub-link device-hub-link-left" aria-hidden="true"></span>
        <span class="device-hub-link device-hub-link-right" aria-hidden="true"></span>
        <span class="device-hub-hero-device hero-phone" aria-hidden="true"><i></i><b></b></span>
        <span class="device-hub-hero-device hero-laptop" aria-hidden="true"><i></i><b></b></span>
        <span class="device-hub-hero-device hero-tablet" aria-hidden="true"><i></i><b></b></span>
        <span class="device-hub-stage-symbol ${view.tone} ${state === 'LOADING' ? 'is-loading' : ''}" aria-hidden="true">${view.symbol}</span>
      </section>
      <section class="device-hub-copy">
        <p class="device-hub-overline">${view.overline}</p>
        <h1>${view.title}</h1>
        <p>${view.copy}</p>
      </section>
      ${content}
      ${view.mode === 'blocked' ? '' : `<section class="device-hub-notice ${view.tone}" aria-live="polite">
        <span aria-hidden="true">${view.symbol || '•'}</span>
        <span><strong>${view.notice}</strong><small>${view.noticeCopy}</small></span>
      </section>`}
      <div class="device-hub-actions">
        <button class="device-hub-primary ${view.tone === 'destructive' ? 'is-destructive' : ''} ${view.disabled ? 'is-busy' : ''}" type="button" ${view.disabled ? 'disabled aria-disabled="true"' : ''}>${view.primary}<span aria-hidden="true">${view.disabled ? '' : '→'}</span></button>
        <a class="device-hub-secondary" href="#">${view.secondary}</a>
      </div>
      ${['blocked', 'destructive', 'loading'].includes(view.mode) ? '' : '<p class="device-hub-footnote">Khu vực gần đúng có thể chưa phản ánh vị trí hiện tại.</p>'}
    </article>`;
  };
})();
