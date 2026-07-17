/* Deterministic Trust Layer prototypes for device, sign-in, alerts and settings. */
(() => {
  const visual = {
    device: `<svg viewBox="0 0 96 96" aria-hidden="true"><rect x="28" y="12" width="40" height="72" rx="12" fill="none" stroke="currentColor" stroke-width="5"/><path d="M41 22h14M43 73h10" stroke="currentColor" stroke-width="5" stroke-linecap="round"/><circle cx="70" cy="24" r="11" fill="#01aaa6" stroke="#fff" stroke-width="5"/><path d="m66 24 3 3 6-7" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
    key: `<svg viewBox="0 0 96 96" aria-hidden="true"><circle cx="36" cy="43" r="20" fill="none" stroke="currentColor" stroke-width="6"/><circle cx="36" cy="43" r="6" fill="#01aaa6"/><path d="m51 57 27 27m-9-9 8-8m-18-2 8-8" fill="none" stroke="currentColor" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
    alert: `<svg viewBox="0 0 96 96" aria-hidden="true"><path d="M24 65h48l-7-11V39c0-11-7-19-17-19s-17 8-17 19v15z" fill="none" stroke="currentColor" stroke-width="5" stroke-linejoin="round"/><path d="M40 74c2 6 14 6 16 0" fill="none" stroke="currentColor" stroke-width="5" stroke-linecap="round"/><circle cx="70" cy="25" r="11" fill="#018bfd" stroke="#fff" stroke-width="5"/><path d="M70 19v7m0 5h.01" stroke="#fff" stroke-width="3" stroke-linecap="round"/></svg>`,
    settings: `<svg viewBox="0 0 96 96" aria-hidden="true"><path d="M20 27h56M20 48h56M20 69h56" fill="none" stroke="currentColor" stroke-width="5" stroke-linecap="round"/><circle cx="35" cy="27" r="8" fill="#fff" stroke="#01aaa6" stroke-width="5"/><circle cx="61" cy="48" r="8" fill="#fff" stroke="#018bfd" stroke-width="5"/><circle cx="43" cy="69" r="8" fill="#fff" stroke="#896bfc" stroke-width="5"/></svg>`
  };

  const icon = (symbol, className = '') => `<span class="trust-inline-icon ${className}" aria-hidden="true">${symbol}</span>`;

  function screenHeader() {
    return `<header class="trust-header">
      <a class="trust-back" href="#" aria-label="Quay lại">←</a>
      <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
      <a class="trust-help" href="#">Trợ giúp</a>
    </header>`;
  }

  function statusBanner(view) {
    if (!view.bannerTitle) return '';
    const symbol = view.tone === 'success' ? '✓' : view.tone === 'warning' ? '↻' : view.tone === 'error' ? '!' : 'i';
    return `<section class="trust-banner ${view.tone || 'neutral'}" role="status">
      ${icon(symbol)}
      <span><strong>${view.bannerTitle}</strong><small>${view.bannerText}</small></span>
    </section>`;
  }

  function actions(view) {
    if (!view.primary && !view.secondary) return '';
    const disabled = view.disabled ? ' disabled aria-disabled="true"' : '';
    const primaryClass = view.danger ? 'danger' : 'primary';
    return `<div class="trust-actions">
      ${view.primary ? `<button class="trust-button ${primaryClass}" type="button"${disabled}>${view.primary}${view.disabled ? '' : '<span aria-hidden="true">→</span>'}</button>` : ''}
      ${view.secondary ? `<a class="trust-secondary" href="#">${view.secondary}</a>` : ''}
    </div>`;
  }

  function shell({screenClass, overline, view, illustration, content, footer}) {
    document.documentElement.dataset.visualReviewReady = 'true';
    setTimeout(() => window.scrollTo(0, 0), 0);
    return `<article class="trust-screen ${screenClass} trust-state-${state.toLowerCase().replaceAll('_', '-')}">
      <div class="trust-glow trust-glow-a" aria-hidden="true"></div>
      <div class="trust-glow trust-glow-b" aria-hidden="true"></div>
      ${screenHeader()}
      <section class="trust-intro">
        <div class="trust-intro-copy">
          <p class="trust-overline">${overline}</p>
          <h1>${view.title}</h1>
          <p>${view.lede}</p>
        </div>
        <div class="trust-illustration" aria-hidden="true">
          <span class="trust-orbit"></span>
          <span class="trust-visual">${illustration}</span>
          <span class="trust-spark one"></span>
          <span class="trust-spark two"></span>
        </div>
      </section>
      ${statusBanner(view)}
      <main class="trust-content">${content}</main>
      ${actions(view)}
      <p class="trust-footer">${footer}</p>
    </article>`;
  }

  function loadingCard(lines = 4) {
    return `<section class="trust-card trust-loading" aria-label="Đang tải thông tin">
      <span class="trust-skeleton heading"></span>
      ${Array.from({length: lines}, (_, index) => `<span class="trust-skeleton ${index % 2 ? 'short' : ''}"></span>`).join('')}
    </section>`;
  }

  function deviceCard({revoked = false, compact = false} = {}) {
    return `<section class="trust-card device-card ${compact ? 'compact' : ''}">
      <div class="device-heading">
        <span class="device-glyph" aria-hidden="true">${visual.device}</span>
        <span><small>ĐIỆN THOẠI NÀY</small><strong>Điện thoại của bạn</strong><em>${revoked ? 'Đã ngừng quyền truy cập' : 'Đang được phép truy cập'}</em></span>
        <span class="trust-pill ${revoked ? 'quiet' : ''}">${revoked ? 'Đã ngừng' : 'Hiện tại'}</span>
      </div>
      <dl class="trust-details">
        <div><dt>Hoạt động gần đây</dt><dd>Hôm nay, 09:42</dd></div>
        <div><dt>Ứng dụng</dt><dd>Phiên bản 1.8.0</dd></div>
        <div><dt>Vị trí</dt><dd>Không thu thập vị trí chính xác</dd></div>
      </dl>
    </section>`;
  }

  function deviceConfirmation(strong = false) {
    return `<section class="trust-card confirm-card ${strong ? 'is-strong' : ''}">
      ${icon(strong ? '!' : 'i')}
      <h2>${strong ? 'Ngừng quyền truy cập trên thiết bị này?' : 'Kiểm tra tác động trước khi tiếp tục'}</h2>
      <ul class="trust-check-list">
        <li>Thiết bị cần đăng nhập lại để tiếp tục.</li>
        <li>Thiết bị sẽ không nhận thêm quyền dùng nội dung.</li>
        <li>Nếu chưa kết nối mạng, thay đổi đến thiết bị khi thiết bị kết nối lại.</li>
      </ul>
      <p>Thiết bị khác và dữ liệu trong tài khoản của bạn không bị xóa.</p>
    </section>`;
  }

  window.renderF042 = function renderF042() {
    const config = {
      DEFAULT: {title: 'Chi tiết thiết bị', lede: 'Xem thông tin cần thiết trước khi thay đổi quyền truy cập.', primary: 'Ngừng quyền truy cập', secondary: 'Quay lại', danger: true},
      LOADING: {title: 'Đang kiểm tra thiết bị', lede: 'Chúng tôi đang tải thông tin mới nhất trước khi bạn tiếp tục.', primary: 'Đang kiểm tra…', secondary: 'Quay lại', disabled: true},
      SUCCESS: {title: 'Quyền truy cập đã ngừng', lede: 'Thiết bị này sẽ không nhận thêm quyền dùng nội dung.', bannerTitle: 'Đã hoàn tất', bannerText: 'Nếu thiết bị chưa kết nối mạng, thay đổi đến thiết bị khi thiết bị kết nối lại.', tone: 'success', primary: 'Xem các thiết bị', secondary: 'Về trang tài khoản'},
      ERROR_RECOVERABLE: {title: 'Chưa thể cập nhật thiết bị', lede: 'Kết nối vừa bị gián đoạn. Chưa có thay đổi nào được thực hiện.', bannerTitle: 'Bạn có thể thử lại', bannerText: 'Thông tin và quyền truy cập hiện tại vẫn được giữ nguyên.', tone: 'warning', primary: 'Thử lại', secondary: 'Quay lại'},
      ERROR_BLOCKING: {title: 'Chưa thể quản lý thiết bị này', lede: 'Thông tin hiện tại không đủ để tiếp tục an toàn.', bannerTitle: 'Không có thay đổi nào', bannerText: 'Bạn có thể quay lại danh sách thiết bị hoặc chọn trợ giúp.', tone: 'error', primary: 'Quay lại danh sách', secondary: 'Tìm trợ giúp'},
      OFFLINE: {title: 'Không có kết nối mạng', lede: 'Yêu cầu ngừng quyền truy cập chưa được gửi.', bannerTitle: 'Thiết bị vẫn giữ nguyên', bannerText: 'Kết nối lại trước khi thực hiện thay đổi.', tone: 'warning', primary: 'Thử kết nối lại', secondary: 'Quay lại'},
      PERMISSION_DENIED: {title: 'Bạn chưa thể mở thiết bị này', lede: 'Tài khoản của bạn chưa được phép xem hoặc thay đổi thông tin này.', bannerTitle: 'Quyền truy cập chưa thay đổi', bannerText: 'Quay lại hoặc chọn trợ giúp nếu bạn cho rằng có nhầm lẫn.', tone: 'error', primary: 'Quay lại', secondary: 'Tìm trợ giúp'},
      SESSION_EXPIRED: {title: 'Bạn cần đăng nhập lại', lede: 'Đăng nhập lại để tiếp tục quản lý thiết bị.', bannerTitle: 'Yêu cầu trước đó chưa được gửi', bannerText: 'Quyền truy cập của thiết bị vẫn giữ nguyên.', tone: 'warning', primary: 'Đăng nhập lại', secondary: 'Quay lại'},
      READ_ONLY: {title: 'Thông tin thiết bị', lede: 'Bạn có thể xem thông tin nhưng chưa thể thay đổi quyền truy cập.', bannerTitle: 'Chỉ xem', bannerText: 'Thiết bị và dữ liệu hiện có vẫn được giữ nguyên.', tone: 'neutral', primary: 'Quay lại danh sách', secondary: 'Tìm hiểu thêm'},
      CONFIRMATION: {title: 'Bạn muốn ngừng quyền truy cập?', lede: 'Xem kỹ điều sẽ xảy ra trước khi tiếp tục.', primary: 'Tiếp tục kiểm tra', secondary: 'Giữ nguyên thiết bị'},
      DESTRUCTIVE_CONFIRMATION: {title: 'Xác nhận lần cuối', lede: 'Thao tác này làm thiết bị mất quyền truy cập vào tài khoản.', primary: 'Ngừng quyền truy cập', secondary: 'Hủy', danger: true},
      REDUCED_MOTION: {title: 'Chi tiết thiết bị', lede: 'Thông tin và thao tác được giữ nguyên; chuyển động không cần thiết đã được giảm.', primary: 'Ngừng quyền truy cập', secondary: 'Quay lại', danger: true},
      LARGE_TEXT: {title: 'Chi tiết thiết bị', lede: 'Xem thông tin cần thiết trước khi thay đổi quyền truy cập.', primary: 'Ngừng quyền truy cập', secondary: 'Quay lại', danger: true}
    };
    const view = config[state] || config.DEFAULT;
    let content = state === 'LOADING' ? loadingCard(3) : deviceCard({revoked: state === 'SUCCESS', compact: state === 'LARGE_TEXT'});
    if (state === 'CONFIRMATION') content = deviceConfirmation(false);
    if (state === 'DESTRUCTIVE_CONFIRMATION') content = deviceConfirmation(true);
    if (state === 'PERMISSION_DENIED' || state === 'ERROR_BLOCKING') content = `<section class="trust-card empty-card">${icon('↙')}<h2>Quay lại an toàn</h2><p>Không có thông tin hoặc quyền nào được thay đổi.</p></section>`;
    return shell({screenClass: 'device-screen', overline: 'THIẾT BỊ CỦA BẠN', view, illustration: visual.device, content, footer: 'Bạn luôn có thể dừng và quay lại trước khi xác nhận.'});
  };

  function methodRow({kind, title, note, statusText, quiet = false}) {
    return `<div class="method-row">
      <span class="method-icon ${kind}" aria-hidden="true">${kind === 'key' ? visual.key : kind === 'mail' ? '@' : '•••'}</span>
      <span><strong>${title}</strong><small>${note}</small></span>
      <span class="trust-pill ${quiet ? 'quiet' : ''}">${statusText}</span>
    </div>`;
  }

  function methodsCard({empty = false, success = false} = {}) {
    if (empty) {
      return `<section class="trust-card empty-card">${icon('+')}<h2>Chưa có khóa truy cập</h2><p>Bạn vẫn có thể dùng email đã xác minh. Thêm khóa truy cập khi bạn sẵn sàng.</p></section>`;
    }
    return `<section class="trust-card methods-card">
      <div class="card-heading"><span><small>CÁC CÁCH ĐANG DÙNG</small><h2>${success ? 'Khóa truy cập đã được thêm' : 'Bạn có 3 cách để tiếp tục'}</h2></span><span class="trust-count">3</span></div>
      ${methodRow({kind: 'key', title: 'Khóa truy cập trên thiết bị này', note: 'Thiết bị xác minh bạn mà không cần nhập mật khẩu.', statusText: 'Đang dùng'})}
      ${methodRow({kind: 'mail', title: 'Email đã xác minh', note: 'Dùng khi bạn cần một cách khác để tiếp tục.', statusText: 'Sẵn sàng', quiet: true})}
      ${methodRow({kind: 'code', title: 'Mã dự phòng', note: 'Giá trị bí mật không được hiển thị trên màn hình này.', statusText: 'Đã tạo', quiet: true})}
    </section>`;
  }

  function methodConfirmation(remove = false) {
    return `<section class="trust-card confirm-card ${remove ? 'is-strong' : ''}">
      ${icon(remove ? '!' : '+')}
      <h2>${remove ? 'Gỡ khóa truy cập này?' : 'Thêm khóa truy cập trên thiết bị này?'}</h2>
      <p>${remove ? 'Cách đăng nhập bằng email và mã dự phòng vẫn được giữ nguyên.' : 'Thiết bị sẽ mở hướng dẫn riêng để bạn xác minh. Bạn có thể hủy trước khi hoàn tất.'}</p>
      <div class="impact-note"><strong>Chưa có thay đổi nào</strong><small>${remove ? 'Khóa truy cập chỉ bị gỡ sau khi bạn xác nhận.' : 'Khóa truy cập chỉ được thêm sau khi thiết bị xác nhận.'}</small></div>
    </section>`;
  }

  window.renderF043 = function renderF043() {
    const config = {
      DEFAULT: {title: 'Cách đăng nhập của bạn', lede: 'Quản lý các cách đăng nhập mà không hiển thị thông tin bí mật.', primary: 'Thêm khóa truy cập', secondary: 'Tìm hiểu về khóa truy cập'},
      LOADING: {title: 'Đang tải cách đăng nhập', lede: 'Vui lòng chờ trong khi chúng tôi kiểm tra thông tin mới nhất.', primary: 'Đang kiểm tra…', secondary: 'Quay lại', disabled: true},
      EMPTY: {title: 'Bắt đầu với khóa truy cập', lede: 'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn mà không cần nhập mật khẩu.', primary: 'Thêm khóa truy cập', secondary: 'Để sau'},
      SUCCESS: {title: 'Đã thêm khóa truy cập', lede: 'Bạn có thể dùng thiết bị này để xác minh từ lần sau.', bannerTitle: 'Đã hoàn tất', bannerText: 'Email và mã dự phòng của bạn vẫn được giữ nguyên.', tone: 'success', primary: 'Xong', secondary: 'Thêm cách khác'},
      ERROR_RECOVERABLE: {title: 'Chưa thể thêm khóa truy cập', lede: 'Bước vừa rồi bị gián đoạn. Chưa có thay đổi nào được thực hiện.', bannerTitle: 'Bạn có thể thử lại', bannerText: 'Các cách đăng nhập hiện tại vẫn dùng được.', tone: 'warning', primary: 'Thử lại', secondary: 'Dùng cách khác'},
      ERROR_BLOCKING: {title: 'Khóa truy cập chưa dùng được', lede: 'Thiết bị này hiện chưa thể tạo khóa truy cập mới.', bannerTitle: 'Các cách hiện tại vẫn giữ nguyên', bannerText: 'Bạn có thể dùng email hoặc chọn trợ giúp.', tone: 'error', primary: 'Dùng email', secondary: 'Tìm trợ giúp'},
      OFFLINE: {title: 'Không có kết nối mạng', lede: 'Hãy kết nối lại trước khi thêm hoặc gỡ một cách đăng nhập.', bannerTitle: 'Chưa có thay đổi nào', bannerText: 'Các cách đăng nhập hiện tại vẫn dùng được.', tone: 'warning', primary: 'Thử kết nối lại', secondary: 'Quay lại'},
      PERMISSION_REQUIRED: {title: 'Thiết bị cần bạn xác nhận', lede: 'Ở bước tiếp theo, thiết bị sẽ hướng dẫn bạn tạo khóa truy cập.', bannerTitle: 'Bạn luôn có thể hủy', bannerText: 'Ứng dụng không hiển thị thông tin mà thiết bị dùng để xác minh bạn.', tone: 'neutral', primary: 'Mở hướng dẫn trên thiết bị', secondary: 'Để sau'},
      PERMISSION_DENIED: {title: 'Thiết bị chưa cho phép tiếp tục', lede: 'Bước tạo khóa truy cập đã dừng trước khi hoàn tất.', bannerTitle: 'Không có thay đổi nào', bannerText: 'Bạn có thể thử lại hoặc dùng email.', tone: 'warning', primary: 'Thử lại', secondary: 'Dùng email'},
      SESSION_EXPIRED: {title: 'Bạn cần đăng nhập lại', lede: 'Đăng nhập lại trước khi thay đổi cách đăng nhập.', bannerTitle: 'Bước trước đó chưa được ghi nhận', bannerText: 'Các cách hiện tại vẫn giữ nguyên.', tone: 'warning', primary: 'Đăng nhập lại', secondary: 'Quay lại'},
      READ_ONLY: {title: 'Cách đăng nhập của bạn', lede: 'Bạn có thể xem nhưng chưa thể thêm hoặc gỡ cách đăng nhập.', bannerTitle: 'Chỉ xem', bannerText: 'Các cách hiện tại vẫn giữ nguyên.', tone: 'neutral', primary: 'Quay lại', secondary: 'Tìm hiểu thêm'},
      CONFIRMATION: {title: 'Kiểm tra trước khi thêm', lede: 'Hãy chắc chắn đây là thiết bị bạn muốn dùng để xác minh.', primary: 'Xác nhận và tiếp tục', secondary: 'Hủy'},
      DESTRUCTIVE_CONFIRMATION: {title: 'Kiểm tra trước khi gỡ', lede: 'Khóa truy cập này sẽ không còn dùng được sau khi bạn xác nhận.', primary: 'Gỡ khóa truy cập', secondary: 'Giữ nguyên', danger: true},
      REDUCED_MOTION: {title: 'Cách đăng nhập của bạn', lede: 'Nội dung và thao tác được giữ nguyên; chuyển động không cần thiết đã được giảm.', primary: 'Thêm khóa truy cập', secondary: 'Tìm hiểu về khóa truy cập'},
      LARGE_TEXT: {title: 'Cách đăng nhập của bạn', lede: 'Quản lý các cách đăng nhập mà không hiển thị thông tin bí mật.', primary: 'Thêm khóa truy cập', secondary: 'Tìm hiểu thêm'}
    };
    const view = config[state] || config.DEFAULT;
    let content = state === 'LOADING' ? loadingCard(5) : methodsCard({empty: state === 'EMPTY', success: state === 'SUCCESS'});
    if (state === 'CONFIRMATION') content = methodConfirmation(false);
    if (state === 'DESTRUCTIVE_CONFIRMATION') content = methodConfirmation(true);
    return shell({screenClass: 'methods-screen', overline: 'BẢO VỆ TÀI KHOẢN', view, illustration: visual.key, content, footer: 'Không chia sẻ mã dự phòng hoặc thông tin dùng để xác minh.'});
  };

  function alertCard({seen = false, stale = false} = {}) {
    return `<section class="trust-card alert-card">
      <div class="alert-heading">
        <span class="alert-symbol" aria-hidden="true">${visual.device}</span>
        <span><small>${seen ? 'ĐÃ XEM' : 'CẦN BẠN XEM'}</small><h2>Một thiết bị vừa hoạt động</h2></span>
        <span class="alert-dot ${seen ? 'seen' : ''}" aria-hidden="true"></span>
      </div>
      <dl class="trust-details">
        <div><dt>Thiết bị</dt><dd>Điện thoại Android</dd></div>
        <div><dt>Thời gian</dt><dd>Hôm nay, 09:42</dd></div>
        <div><dt>Thông tin vị trí</dt><dd>Không hiển thị vị trí chính xác</dd></div>
      </dl>
      ${stale ? '<p class="saved-note">Thông tin được lưu lúc 09:42 và có thể chưa phải mới nhất.</p>' : '<p class="saved-note">Thông báo không chứa mã hoặc thông tin bí mật.</p>'}
    </section>`;
  }

  function alertConfirmation() {
    return `<section class="trust-card confirm-card">
      ${icon('✓')}
      <h2>Đánh dấu thông báo này là đã xem?</h2>
      <p>Thao tác này chỉ đổi trạng thái hiển thị của thông báo. Quyền truy cập của thiết bị không thay đổi.</p>
    </section>`;
  }

  window.renderF044 = function renderF044() {
    const config = {
      DEFAULT: {title: 'Hoạt động cần bạn xem', lede: 'Kiểm tra từng thông báo theo nhịp của bạn, không có áp lực phải xử lý ngay.', primary: 'Xem thiết bị', secondary: 'Đánh dấu đã xem'},
      LOADING: {title: 'Đang tải hoạt động mới nhất', lede: 'Vui lòng chờ trong khi chúng tôi kiểm tra thông tin.', primary: 'Đang kiểm tra…', secondary: 'Quay lại', disabled: true},
      EMPTY: {title: 'Chưa có hoạt động cần xem', lede: 'Khi có thông tin phù hợp, bạn sẽ thấy tại đây.', primary: 'Quay lại trang tài khoản', secondary: 'Xem thiết bị của bạn'},
      SUCCESS: {title: 'Đã đánh dấu là đã xem', lede: 'Thông báo vẫn được giữ để bạn có thể xem lại.', bannerTitle: 'Đã cập nhật', bannerText: 'Quyền truy cập của thiết bị không thay đổi.', tone: 'success', primary: 'Xong', secondary: 'Xem thiết bị'},
      ERROR_RECOVERABLE: {title: 'Chưa thể cập nhật thông báo', lede: 'Kết nối vừa bị gián đoạn. Thông báo vẫn chưa được đánh dấu.', bannerTitle: 'Bạn có thể thử lại', bannerText: 'Không có quyền truy cập nào bị thay đổi.', tone: 'warning', primary: 'Thử lại', secondary: 'Quay lại'},
      ERROR_BLOCKING: {title: 'Chưa thể mở thông báo này', lede: 'Thông tin hiện tại không còn dùng được để tiếp tục.', bannerTitle: 'Không có thay đổi nào', bannerText: 'Quay lại danh sách hoặc chọn trợ giúp.', tone: 'error', primary: 'Quay lại danh sách', secondary: 'Tìm trợ giúp'},
      OFFLINE: {title: 'Không có kết nối mạng', lede: 'Bạn đang xem thông tin đã lưu trên thiết bị.', bannerTitle: 'Chưa thể cập nhật', bannerText: 'Kết nối lại để kiểm tra thông tin mới nhất.', tone: 'warning', primary: 'Thử kết nối lại', secondary: 'Quay lại'},
      PERMISSION_DENIED: {title: 'Bạn chưa thể xem thông báo này', lede: 'Tài khoản của bạn chưa được phép mở thông tin này.', bannerTitle: 'Không có thay đổi nào', bannerText: 'Quay lại hoặc chọn trợ giúp nếu bạn cho rằng có nhầm lẫn.', tone: 'error', primary: 'Quay lại', secondary: 'Tìm trợ giúp'},
      SESSION_EXPIRED: {title: 'Bạn cần đăng nhập lại', lede: 'Đăng nhập lại để xem hoạt động trong tài khoản.', bannerTitle: 'Thao tác trước đó chưa được ghi nhận', bannerText: 'Thông báo và quyền truy cập vẫn giữ nguyên.', tone: 'warning', primary: 'Đăng nhập lại', secondary: 'Quay lại'},
      READ_ONLY: {title: 'Hoạt động cần bạn xem', lede: 'Bạn có thể đọc thông báo nhưng chưa thể đánh dấu hoặc mở thiết bị.', bannerTitle: 'Chỉ xem', bannerText: 'Thông báo và quyền truy cập vẫn giữ nguyên.', tone: 'neutral', primary: 'Quay lại', secondary: 'Tìm hiểu thêm'},
      CONFIRMATION: {title: 'Kiểm tra trước khi đánh dấu', lede: 'Bạn vẫn có thể mở lại thông báo này sau khi đánh dấu đã xem.', primary: 'Đánh dấu đã xem', secondary: 'Giữ nguyên'},
      REDUCED_MOTION: {title: 'Hoạt động cần bạn xem', lede: 'Thông tin được giữ nguyên; chuyển động không cần thiết đã được giảm.', primary: 'Xem thiết bị', secondary: 'Đánh dấu đã xem'},
      LARGE_TEXT: {title: 'Hoạt động cần bạn xem', lede: 'Kiểm tra từng thông báo theo nhịp của bạn.', primary: 'Xem thiết bị', secondary: 'Đánh dấu đã xem'}
    };
    const view = config[state] || config.DEFAULT;
    let content = state === 'LOADING' ? loadingCard(4) : alertCard({seen: state === 'SUCCESS', stale: state === 'OFFLINE'});
    if (state === 'EMPTY') content = `<section class="trust-card empty-card">${icon('✓')}<h2>Mọi thứ đang yên ổn</h2><p>Chưa có thông tin nào cần bạn kiểm tra.</p></section>`;
    if (state === 'CONFIRMATION') content = alertConfirmation();
    if (state === 'ERROR_BLOCKING' || state === 'PERMISSION_DENIED') content = `<section class="trust-card empty-card">${icon('↙')}<h2>Quay lại an toàn</h2><p>Không có thông tin hoặc quyền nào được thay đổi.</p></section>`;
    return shell({screenClass: 'alerts-screen', overline: 'HOẠT ĐỘNG CẦN XEM', view, illustration: visual.alert, content, footer: 'Nếu không nhận ra thiết bị, hãy mở chi tiết trước khi thay đổi quyền truy cập.'});
  };

  function switchRow({label, note, checked, disabled = false}) {
    return `<div class="setting-row ${disabled ? 'is-disabled' : ''}">
      <span><strong>${label}</strong><small>${note}</small></span>
      <button class="setting-switch" type="button" role="switch" aria-checked="${checked}" aria-label="${label} ${checked ? 'đang bật' : 'đang tắt'}" ${disabled ? 'disabled' : ''}><span></span></button>
    </div>`;
  }

  function choiceRow({label, note, value, disabled = false}) {
    return `<div class="setting-row ${disabled ? 'is-disabled' : ''}">
      <span><strong>${label}</strong><small>${note}</small></span>
      <button class="setting-choice" type="button" aria-label="${label}: ${value}" ${disabled ? 'disabled' : ''}>${value}<span aria-hidden="true">›</span></button>
    </div>`;
  }

  function settingsCard({disabled = false, reduced = false, permission = '', large = false} = {}) {
    return `<section class="settings-stack">
      <section class="trust-card settings-card">
        <div class="card-heading"><span><small>TRÊN THIẾT BỊ NÀY</small><h2>Hiển thị và chuyển động</h2></span></div>
        ${choiceRow({label: 'Cỡ chữ', note: 'Xem trước ngay trên màn hình này', value: large ? 'Lớn' : 'Vừa', disabled})}
        ${switchRow({label: 'Giảm chuyển động', note: 'Giữ nguyên nội dung và thao tác', checked: reduced || state === 'REDUCED_MOTION', disabled})}
        ${switchRow({label: 'Luôn hiện phụ đề', note: 'Áp dụng khi nội dung có âm thanh', checked: true, disabled})}
      </section>
      <section class="trust-card settings-card">
        <div class="card-heading"><span><small>LỰA CHỌN CỦA BẠN</small><h2>Ngôn ngữ và dữ liệu</h2></span></div>
        ${choiceRow({label: 'Ngôn ngữ', note: 'Dùng trong tài khoản này', value: 'Tiếng Việt', disabled})}
        ${switchRow({label: 'Tiết kiệm dữ liệu', note: 'Giảm tải nội dung dung lượng lớn', checked: true, disabled})}
        ${switchRow({label: 'Thông báo trên thiết bị', note: permission === 'denied' ? 'Thiết bị chưa cho phép' : 'Bạn có thể đổi bất cứ lúc nào', checked: permission !== 'denied', disabled})}
      </section>
    </section>`;
  }

  function resetConfirmation() {
    return `<section class="trust-card confirm-card">
      ${icon('↻')}
      <h2>Khôi phục các lựa chọn ban đầu?</h2>
      <ul class="trust-check-list">
        <li>Cỡ chữ trở về mức vừa.</li>
        <li>Giảm chuyển động và tiết kiệm dữ liệu sẽ tắt.</li>
        <li>Ngôn ngữ và quyền thông báo không bị thay đổi.</li>
      </ul>
      <p>Các lựa chọn hiện tại vẫn được giữ cho đến khi bạn xác nhận.</p>
    </section>`;
  }

  window.renderF051 = function renderF051() {
    const config = {
      DEFAULT: {title: 'Cài đặt ứng dụng', lede: 'Điều chỉnh cách ứng dụng hiển thị và sử dụng dữ liệu theo nhu cầu của bạn.', primary: 'Lưu thay đổi', secondary: 'Khôi phục lựa chọn ban đầu'},
      LOADING: {title: 'Đang tải cài đặt', lede: 'Vui lòng chờ trong khi chúng tôi kiểm tra các lựa chọn đã lưu.', primary: 'Đang kiểm tra…', secondary: 'Quay lại', disabled: true},
      SUCCESS: {title: 'Đã lưu cài đặt', lede: 'Các lựa chọn mới đã được ghi nhận.', bannerTitle: 'Đã hoàn tất', bannerText: 'Bạn có thể thay đổi lại bất cứ lúc nào.', tone: 'success', primary: 'Xong', secondary: 'Tiếp tục chỉnh sửa'},
      ERROR_RECOVERABLE: {title: 'Chưa thể lưu cài đặt', lede: 'Kết nối vừa bị gián đoạn. Các lựa chọn mới chưa được lưu.', bannerTitle: 'Bạn có thể thử lại', bannerText: 'Cài đặt đã lưu trước đó vẫn giữ nguyên.', tone: 'warning', primary: 'Thử lại', secondary: 'Quay lại'},
      ERROR_BLOCKING: {title: 'Chưa thể mở cài đặt', lede: 'Ứng dụng chưa thể tải thông tin cần thiết.', bannerTitle: 'Không có thay đổi nào', bannerText: 'Bạn có thể quay lại hoặc chọn trợ giúp.', tone: 'error', primary: 'Quay lại', secondary: 'Tìm trợ giúp'},
      OFFLINE: {title: 'Không có kết nối mạng', lede: 'Các lựa chọn mới chưa được lưu cùng tài khoản.', bannerTitle: 'Cài đặt cũ vẫn giữ nguyên', bannerText: 'Kết nối lại trước khi lưu thay đổi.', tone: 'warning', primary: 'Thử kết nối lại', secondary: 'Quay lại'},
      PERMISSION_REQUIRED: {title: 'Cho phép thông báo khi bạn sẵn sàng', lede: 'Thiết bị sẽ hỏi trước khi bật thông báo. Các cài đặt khác không bị ảnh hưởng.', bannerTitle: 'Bạn có thể chọn để sau', bannerText: 'Từ chối sẽ không thay đổi cỡ chữ, phụ đề hoặc mức dùng dữ liệu.', tone: 'neutral', primary: 'Tiếp tục trên thiết bị', secondary: 'Để sau'},
      PERMISSION_DENIED: {title: 'Thông báo đang tắt trên thiết bị', lede: 'Bạn vẫn có thể lưu các lựa chọn khác.', bannerTitle: 'Chỉ thông báo bị ảnh hưởng', bannerText: 'Cỡ chữ, phụ đề và tiết kiệm dữ liệu vẫn có thể thay đổi.', tone: 'warning', primary: 'Mở cài đặt thiết bị', secondary: 'Để sau'},
      SESSION_EXPIRED: {title: 'Bạn cần đăng nhập lại', lede: 'Đăng nhập lại trước khi lưu thay đổi cùng tài khoản.', bannerTitle: 'Các lựa chọn mới chưa được lưu', bannerText: 'Cài đặt đã lưu trước đó vẫn giữ nguyên.', tone: 'warning', primary: 'Đăng nhập lại', secondary: 'Quay lại'},
      READ_ONLY: {title: 'Cài đặt ứng dụng', lede: 'Bạn có thể xem các lựa chọn hiện tại nhưng chưa thể thay đổi.', bannerTitle: 'Chỉ xem', bannerText: 'Mọi cài đặt hiện có vẫn giữ nguyên.', tone: 'neutral', primary: 'Quay lại', secondary: 'Tìm hiểu thêm'},
      CONFIRMATION: {title: 'Kiểm tra trước khi khôi phục', lede: 'Xem các lựa chọn sẽ trở về ban đầu.', primary: 'Khôi phục cài đặt', secondary: 'Giữ nguyên'},
      REDUCED_MOTION: {title: 'Cài đặt ứng dụng', lede: 'Chuyển động không cần thiết đã được giảm; nội dung và thao tác vẫn giữ nguyên.', primary: 'Lưu thay đổi', secondary: 'Khôi phục lựa chọn ban đầu'},
      LARGE_TEXT: {title: 'Cài đặt ứng dụng', lede: 'Cỡ chữ lớn đang được xem trước trên màn hình này.', primary: 'Lưu thay đổi', secondary: 'Khôi phục lựa chọn ban đầu'}
    };
    const view = config[state] || config.DEFAULT;
    let content = state === 'LOADING' ? loadingCard(7) : settingsCard({disabled: state === 'READ_ONLY', reduced: state === 'REDUCED_MOTION', permission: state === 'PERMISSION_DENIED' ? 'denied' : state === 'PERMISSION_REQUIRED' ? 'required' : '', large: state === 'LARGE_TEXT'});
    if (state === 'CONFIRMATION') content = resetConfirmation();
    if (state === 'ERROR_BLOCKING') content = `<section class="trust-card empty-card">${icon('↙')}<h2>Quay lại an toàn</h2><p>Không có lựa chọn nào được thay đổi.</p></section>`;
    return shell({screenClass: 'settings-screen', overline: 'ỨNG DỤNG PHÙ HỢP VỚI BẠN', view, illustration: visual.settings, content, footer: 'Mỗi lựa chọn cho biết rõ nơi áp dụng và điều gì sẽ thay đổi.'});
  };
})();
