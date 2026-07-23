const query = new URLSearchParams(window.location.search);
const operatorScreenIds = [
  'SCREEN-COP-OP-PRODUCT',
  'SCREEN-COP-OP-OFFER',
  'SCREEN-COP-OP-PRICEBOOK',
  'SCREEN-COP-OP-PROMOTION',
  'SCREEN-COP-OP-ORDER-SEARCH',
  'SCREEN-COP-OP-ORDER',
  'SCREEN-COP-OP-PAYMENT-ATTEMPT',
  'SCREEN-COP-OP-WEBHOOK',
  'O-031',
  'SCREEN-COP-OP-FULFILLMENT',
  'SCREEN-COP-OP-REMEDY',
  'SCREEN-COP-OP-ADJUSTMENT'
];
const supportedScreens = new Set(['F-012', 'F-013', 'F-014', 'F-015', 'F-016', 'F-017', 'F-047', 'SCREEN-COP-ORDER-PROBLEM', 'SCREEN-COP-ORDER-PROBLEM-STATUS', ...operatorScreenIds]);
const requestedScreen = query.get('screen') || 'F-012';
const screen = supportedScreens.has(requestedScreen) ? requestedScreen : 'F-012';
const requestedState = (query.get('state') || 'DEFAULT').toUpperCase();
const captureWidth = Number(query.get('captureWidth') || window.innerWidth);
if (captureWidth <= 760) {
  document.documentElement.style.width = `${captureWidth}px`;
  document.body.style.width = `${captureWidth}px`;
  document.body.style.maxWidth = `${captureWidth}px`;
  document.body.classList.add('compact');
}

const allowedStates = {
  'F-012': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'F-013': new Set(['DEFAULT', 'LOADING', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'F-014': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'F-015': new Set(['DEFAULT', 'LOADING', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'F-016': new Set(['DEFAULT', 'LOADING', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'F-017': new Set(['DEFAULT', 'LOADING', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'F-047': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-ORDER-PROBLEM': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_REQUIRED', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-ORDER-PROBLEM-STATUS': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-PRODUCT': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-OFFER': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-PRICEBOOK': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-PROMOTION': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-ORDER-SEARCH': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-ORDER': new Set(['DEFAULT', 'LOADING', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-PAYMENT-ATTEMPT': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-WEBHOOK': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'O-031': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-FULFILLMENT': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-REMEDY': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT']),
  'SCREEN-COP-OP-ADJUSTMENT': new Set(['DEFAULT', 'LOADING', 'EMPTY', 'SUCCESS', 'ERROR_RECOVERABLE', 'ERROR_BLOCKING', 'OFFLINE', 'PERMISSION_DENIED', 'SESSION_EXPIRED', 'READ_ONLY', 'CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION', 'REDUCED_MOTION', 'LARGE_TEXT'])
};

const state = allowedStates[screen].has(requestedState) ? requestedState : 'ERROR_BLOCKING';
const main = document.querySelector('main');

if (state === 'REDUCED_MOTION') document.body.classList.add('reduced-motion');
if (state === 'LARGE_TEXT') document.body.classList.add('large-text');

const catalogueGroups = [
  ['01', 'Nội dung số', 'Quyền sở hữu và quyền theo gói sẽ được trình bày riêng.'],
  ['02', 'Bộ thẻ vật lý', 'Nội dung trong hộp và cách giao sẽ được ghi rõ.'],
  ['03', 'Kết hợp số và vật lý', 'Mỗi phần có tiến trình giao riêng.']
];

const rightsSections = [
  ['Bạn nhận được', 'Thông tin cụ thể sẽ hiển thị từ phiên bản đã được phát hành.'],
  ['Phần thuộc về bạn', 'Nội dung đã mua sẽ được tách khỏi quyền chỉ có khi gói còn hiệu lực.'],
  ['Quyền theo gói', 'Chu kỳ, ngày gia hạn và cách hủy sẽ được ghi rõ trước khi thanh toán.'],
  ['Sản phẩm giao tận nơi', 'Tình trạng giao hàng được theo dõi riêng với nội dung số.']
];

function statePanel(symbol, title, message, actionLabel, actionHref = '?screen=F-012&state=DEFAULT') {
  return `<section class="state-shell" aria-labelledby="state-title">
    <div class="state-symbol" aria-hidden="true">${symbol}</div>
    <h1 id="state-title">${title}</h1>
    <p>${message}</p>
    <a class="button" href="${actionHref}">${actionLabel}</a>
  </section>`;
}

function loadingPanel(title = 'Đang chuẩn bị thông tin', message = 'Chúng tôi đang lấy phiên bản mới nhất để bạn xem.') {
  return `<section class="state-shell" aria-labelledby="loading-title" aria-busy="true">
    <div class="state-symbol" aria-hidden="true">···</div>
    <h1 id="loading-title">${title}</h1>
    <p>${message}</p>
    <div aria-hidden="true"><div class="skeleton skeleton-line"></div><div class="skeleton skeleton-line short"></div></div>
  </section>`;
}

function renderCatalogue() {
  if (state === 'LOADING') return loadingPanel();
  if (state === 'EMPTY') return statePanel('○', 'Chưa có sản phẩm phù hợp', 'Hãy thử bỏ bớt bộ lọc để xem thêm lựa chọn.', 'Xem tất cả');
  if (state === 'ERROR_RECOVERABLE') return statePanel('↻', 'Chưa tải được danh mục', 'Kết nối có thể đang gián đoạn. Bạn có thể thử lại mà không mất lựa chọn.', 'Thử lại');
  if (state === 'ERROR_BLOCKING') return statePanel('!', 'Danh mục đang tạm dừng', 'Hiện chưa thể xác nhận thông tin sản phẩm. Vui lòng quay lại sau.', 'Về trang trước');
  if (state === 'OFFLINE') return statePanel('⌁', 'Không có kết nối mạng', 'Bạn cần kết nối để xem tình trạng và thông tin mới nhất. Chưa có đơn hàng nào được tạo.', 'Thử kết nối lại');
  const readOnly = state === 'READ_ONLY';
  return `<section class="hero">
      <div><p class="eyebrow">DÀNH CHO NGƯỜI LỚN</p><h1>Khám phá theo cách gia đình bạn muốn</h1><p class="lede">Duyệt các nhóm sản phẩm số, vật lý hoặc kết hợp. Phần thuộc sở hữu và quyền theo gói luôn được trình bày riêng.</p></div>
      <aside class="trust-note"><strong>Thông tin rõ trước khi chọn</strong><p>Giá, cách giao và điều kiện sử dụng chỉ hiện khi đã được xác nhận.</p></aside>
    </section>
    <section class="filters" aria-label="Bộ lọc danh mục">
      <div class="field"><label for="age">Độ tuổi</label><select id="age"><option>Tất cả độ tuổi</option></select></div>
      <div class="field"><label for="topic">Chủ đề</label><select id="topic"><option>Tất cả chủ đề</option></select></div>
      <div class="field"><label for="type">Loại sản phẩm</label><select id="type"><option>Tất cả loại sản phẩm</option></select></div>
    </section>
    ${readOnly ? '<div class="trust-note" role="status"><strong>Đang xem thông tin tham khảo</strong><p>Thông tin mua hàng chưa được mở. Bạn vẫn có thể xem cách các quyền được trình bày.</p></div><br />' : ''}
    <section class="grid" aria-label="Nhóm sản phẩm">${catalogueGroups.map(([number, title, summary]) => `<article class="card"><div class="card-icon" aria-hidden="true">${number}</div><h2>${title}</h2><p>${summary}</p><a class="button secondary" href="?screen=F-013&state=${readOnly ? 'READ_ONLY' : 'DEFAULT'}" aria-label="Xem chi tiết ${title}">Xem chi tiết</a></article>`).join('')}</section>`;
}

function renderProduct() {
  if (state === 'LOADING') return loadingPanel();
  if (state === 'ERROR_RECOVERABLE') return statePanel('↻', 'Chưa tải đủ thông tin', 'Một phần thông tin đang gián đoạn. Bạn có thể thử lại hoặc quay về danh mục.', 'Thử lại', '?screen=F-013&state=DEFAULT');
  if (state === 'ERROR_BLOCKING') return statePanel('!', 'Sản phẩm chưa thể hiển thị', 'Thông tin phát hành chưa đầy đủ. Chưa có đơn hàng hoặc khoản thanh toán nào được tạo.', 'Về danh mục');
  if (state === 'OFFLINE') return statePanel('⌁', 'Không có kết nối mạng', 'Bạn cần kết nối để kiểm tra tình trạng và điều kiện mới nhất. Chưa có thay đổi nào được áp dụng.', 'Thử kết nối lại', '?screen=F-013&state=DEFAULT');
  const readOnly = state === 'READ_ONLY' || state === 'DEFAULT' || state === 'REDUCED_MOTION' || state === 'LARGE_TEXT';
  return `<p class="breadcrumb"><a href="?screen=F-012&state=DEFAULT">Danh mục</a> / Chi tiết sản phẩm</p>
    <section class="product-head">
      <article class="product-summary"><p class="eyebrow">THÔNG TIN TRƯỚC KHI CHỌN</p><h1>Chi tiết sản phẩm</h1><p class="lede">Bố cục này cho thấy cách quyền sở hữu, quyền theo gói và phần vật lý được tách rõ.</p><div class="product-placeholder">Hình ảnh và thông tin sản phẩm sẽ đến từ phiên bản được phát hành</div></article>
      <aside class="purchase-panel"><span class="status">Thông tin đang được hoàn thiện</span><h2>Chưa mở lựa chọn mua</h2><p>Giá và điều kiện thương mại chưa được phê duyệt cho bản xem trước này.</p><button class="button" disabled aria-label="Chưa thể thêm vào giỏ">Chưa thể thêm vào giỏ</button><a class="button secondary" href="?screen=F-012&state=DEFAULT">Quay lại danh mục</a></aside>
    </section>
    <section class="rights-grid" aria-label="Quyền lợi sản phẩm">${rightsSections.map(([title, summary]) => `<article class="rights-card"><h2>${title}</h2><p>${summary}</p></article>`).join('')}</section>
    ${readOnly ? '<div class="trust-note" role="status" style="margin-top: 24px"><strong>Chỉ xem thông tin</strong><p>Không có giỏ hàng, đơn hàng hoặc khoản thanh toán nào được tạo từ màn hình này.</p></div>' : ''}`;
}

const cartLines = [
  ['Nội dung số đã chọn', 'Phần thuộc sở hữu và quyền theo gói sẽ được xác nhận riêng trước khi đặt hàng.'],
  ['Bộ thẻ vật lý đã chọn', 'Cách giao và tình trạng nội dung số đi kèm sẽ được trình bày riêng.']
];

function renderCart() {
  if (state === 'LOADING') return loadingPanel('Đang cập nhật giỏ hàng', 'Chúng tôi đang kiểm tra lựa chọn và thông tin mới nhất.');
  if (state === 'EMPTY') return statePanel('○', 'Giỏ hàng đang trống', 'Hãy chọn sản phẩm trước khi tiếp tục. Chưa có đơn hàng hoặc quyền sử dụng nào được tạo.', 'Xem danh mục');
  if (state === 'SUCCESS') return statePanel('✓', 'Giỏ hàng đã được cập nhật', 'Lựa chọn mới nhất đã được ghi nhận. Đây vẫn chưa phải là đơn hàng hoặc khoản thanh toán.', 'Xem giỏ hàng', '?screen=F-014&state=DEFAULT');
  if (state === 'ERROR_RECOVERABLE') return statePanel('↻', 'Chưa cập nhật được giỏ hàng', 'Lựa chọn trước đó chưa thay đổi. Bạn có thể tải lại rồi thử lần nữa.', 'Tải lại', '?screen=F-014&state=DEFAULT');
  if (state === 'ERROR_BLOCKING') return statePanel('!', 'Chưa thể mở giỏ hàng', 'Thông tin hiện tại chưa đủ tin cậy để tiếp tục. Chưa có đơn hàng hoặc khoản thanh toán nào được tạo.', 'Về danh mục');
  if (state === 'OFFLINE') return statePanel('⌁', 'Không có kết nối mạng', 'Bạn cần kết nối để kiểm tra giá và tình trạng mới nhất. Chưa có thay đổi nào được gửi.', 'Thử kết nối lại', '?screen=F-014&state=DEFAULT');
  if (state === 'SESSION_EXPIRED') return statePanel('↗', 'Bạn cần đăng nhập lại', 'Hãy đăng nhập lại để xem giỏ hàng mới nhất. Chưa có đơn hàng hoặc khoản thanh toán nào được tạo.', 'Đăng nhập lại', '?screen=F-014&state=DEFAULT');
  if (state === 'CONFIRMATION') return statePanel('?', 'Bỏ mục này khỏi giỏ hàng?', 'Mục này chỉ được bỏ sau khi bạn xác nhận. Việc này không thay đổi quyền đang có.', 'Giữ lại lựa chọn', '?screen=F-014&state=DEFAULT');
  if (state === 'DESTRUCTIVE_CONFIRMATION') return statePanel('!', 'Xóa toàn bộ lựa chọn?', 'Việc này chỉ làm trống giỏ hàng. Quyền đang có và các khoản thanh toán trước đây không bị thay đổi.', 'Giữ lại giỏ hàng', '?screen=F-014&state=DEFAULT');
  const readOnly = state === 'READ_ONLY';
  return `<p class="breadcrumb"><a href="?screen=F-012&state=DEFAULT">Danh mục</a> / Giỏ hàng</p>
    <section class="page-intro"><p class="eyebrow">DÀNH CHO NGƯỜI LỚN</p><h1>Giỏ hàng của bạn</h1><p class="lede">Kiểm tra từng phần đã chọn. Giỏ hàng chưa tạo quyền sở hữu, đơn hàng hoặc khoản thanh toán.</p></section>
    ${readOnly ? '<div class="trust-note commerce-note" role="status"><strong>Chỉ xem thông tin</strong><p>Giỏ hàng đang được giữ ở chế độ chỉ đọc. Không có thay đổi nào được gửi.</p></div>' : ''}
    <section class="commerce-layout">
      <div class="commerce-stack" aria-label="Các mục đã chọn">${cartLines.map(([title, summary], index) => `<article class="line-card"><div><span class="line-index" aria-hidden="true">0${index + 1}</span><h2>${title}</h2><p>${summary}</p></div><div class="line-actions"><label>Số lượng <input aria-label="Số lượng của ${title}" type="number" min="1" value="1" ${readOnly ? 'disabled' : ''}></label><button class="text-button" ${readOnly ? 'disabled' : ''}>Bỏ mục này</button></div></article>`).join('')}</div>
      <aside class="summary-panel"><span class="status">Chưa xác nhận giá</span><h2>Thông tin cần kiểm tra</h2><dl><div><dt>Giá sản phẩm</dt><dd>Đang chờ xác nhận</dd></div><div><dt>Phí giao hàng</dt><dd>Đang chờ xác nhận</dd></div><div><dt>Thuế</dt><dd>Đang chờ xác nhận</dd></div></dl><p class="helper">Tổng tiền cuối cùng chỉ đến từ thông tin được xác nhận trên máy chủ.</p><a class="button ${readOnly ? 'disabled-link' : ''}" ${readOnly ? 'aria-disabled="true"' : 'href="?screen=F-015&state=DEFAULT"'}>Kiểm tra trước khi đặt hàng</a><a class="button secondary" href="?screen=F-012&state=DEFAULT">Tiếp tục xem sản phẩm</a></aside>
    </section>
    <div class="trust-note commerce-note" role="note"><strong>Chưa giữ chỗ sản phẩm</strong><p>Tình trạng sẽ được kiểm tra lại trước khi tạo đơn hàng.</p></div>`;
}

function renderCheckout() {
  if (state === 'LOADING') return loadingPanel('Đang chuẩn bị bước xác nhận', 'Chúng tôi đang kiểm tra tài khoản, lựa chọn và thông tin giao hàng.');
  if (state === 'SUCCESS') return statePanel('○', 'Chưa thể minh họa đơn hàng đã tạo', 'Giá, thuế, cách giao và điều khoản mua hàng cần được phê duyệt trước khi trạng thái này có thể được xem xét.', 'Quay lại giỏ hàng', '?screen=F-014&state=DEFAULT');
  if (state === 'CONFIRMATION') return statePanel('○', 'Chưa thể mở bước xác nhận cuối', 'Tổng tiền và điều khoản mua hàng chưa được phê duyệt. Chưa có đơn hàng hoặc khoản thanh toán nào được tạo.', 'Quay lại giỏ hàng', '?screen=F-014&state=DEFAULT');
  if (state === 'ERROR_RECOVERABLE') return statePanel('↻', 'Thông tin xác nhận đã thay đổi', 'Hãy tải lại để xem thông tin mới nhất trước khi tiếp tục. Chưa có đơn hàng nào được tạo.', 'Tải lại', '?screen=F-015&state=DEFAULT');
  if (state === 'ERROR_BLOCKING') return statePanel('!', 'Chưa thể tiếp tục đặt hàng', 'Một phần thông tin bắt buộc chưa sẵn sàng. Giỏ hàng của bạn chưa trở thành đơn hàng.', 'Về giỏ hàng', '?screen=F-014&state=DEFAULT');
  if (state === 'OFFLINE') return statePanel('⌁', 'Không có kết nối mạng', 'Bạn cần kết nối để kiểm tra tổng tiền và điều kiện mới nhất. Chưa có đơn hàng nào được tạo.', 'Thử kết nối lại', '?screen=F-015&state=DEFAULT');
  if (state === 'SESSION_EXPIRED') return statePanel('↗', 'Bạn cần đăng nhập lại', 'Thông tin mua hàng chưa được gửi. Hãy đăng nhập lại rồi kiểm tra giỏ hàng mới nhất.', 'Đăng nhập lại', '?screen=F-015&state=DEFAULT');
  if (state === 'DESTRUCTIVE_CONFIRMATION') return statePanel('!', 'Xóa thông tin giao hàng đã nhập?', 'Việc này không xóa giỏ hàng, quyền đang có hoặc lịch sử thanh toán.', 'Giữ lại thông tin', '?screen=F-015&state=DEFAULT');
  const readOnly = state === 'READ_ONLY';
  return `<p class="breadcrumb"><a href="?screen=F-014&state=DEFAULT">Giỏ hàng</a> / Kiểm tra trước khi đặt hàng</p>
    <section class="page-intro"><p class="eyebrow">KIỂM TRA TRƯỚC KHI ĐẶT HÀNG</p><h1>Hoàn tất thông tin cần thiết</h1><p class="lede">Bạn chỉ có thể đặt hàng khi tài khoản, nơi sử dụng, cách giao, tổng tiền và điều khoản đều đã được xác nhận.</p></section>
    ${readOnly ? '<div class="trust-note commerce-note" role="status"><strong>Chỉ xem thông tin</strong><p>Không thể chỉnh sửa hoặc tạo đơn hàng lúc này.</p></div>' : ''}
    <section class="commerce-layout checkout-layout"><div class="commerce-stack">
      <article class="check-card"><span class="check-status">Đã nhận diện</span><h2>Tài khoản người lớn</h2><p>Bước đặt hàng chỉ tiếp tục sau khi người lớn đăng nhập.</p></article>
      <article class="check-card"><span class="check-status waiting">Chưa chọn</span><h2>Nơi sử dụng nội dung</h2><p>Chỉ những nơi bạn được phép sử dụng mới có thể được chọn.</p><button class="button secondary" ${readOnly ? 'disabled' : ''}>Chọn nơi sử dụng</button></article>
      <article class="check-card"><span class="check-status waiting">Chưa hoàn tất</span><h2>Thông tin giao hàng</h2><p>Đơn có sản phẩm vật lý nên cần địa chỉ và cách giao đã được xác nhận.</p><button class="button secondary" ${readOnly ? 'disabled' : ''}>Thêm thông tin giao hàng</button></article>
    </div><aside class="summary-panel"><span class="status">Chưa thể đặt hàng</span><h2>Tổng tiền chưa sẵn sàng</h2><p>Giá, thuế và phí giao hàng chưa được xác nhận cho bản xem này.</p><div class="consent-row"><input id="terms" type="checkbox" disabled><label for="terms">Tôi đã đọc thông tin mua hàng</label></div><button class="button" disabled>Chưa thể đặt hàng</button><a class="button secondary" href="?screen=F-014&state=DEFAULT">Quay lại giỏ hàng</a><p class="helper">Chưa có đơn hàng, khoản thanh toán hoặc quyền sử dụng nào được tạo.</p></aside></section>`;
}

function paymentStatus(kind, title, message, next, actionLabel, actionHref) {
  return `<p class="breadcrumb"><a href="?screen=F-014&state=DEFAULT">Giỏ hàng</a> / Kết quả thanh toán</p><section class="payment-card ${kind}" aria-labelledby="payment-title" role="status"><div class="payment-mark" aria-hidden="true">${kind === 'verified' ? '✓' : kind === 'attention' ? '!' : '···'}</div><p class="eyebrow">THÔNG TIN TỪ HỆ THỐNG</p><h1 id="payment-title">${title}</h1><p class="lede">${message}</p><div class="outcome-note"><strong>Điều cần biết</strong><p>${next}</p></div><a class="button" href="${actionHref}">${actionLabel}</a><a class="button secondary" href="?screen=F-012&state=DEFAULT">Về danh mục</a></section>`;
}

function renderPaymentResult() {
  if (state === 'LOADING') return loadingPanel('Đang kiểm tra thanh toán', 'Chúng tôi đang lấy kết quả đáng tin cậy. Bạn chưa cần thanh toán lại.');
  if (state === 'SUCCESS') return paymentStatus('verified', 'Thanh toán đã được xác nhận', 'Đơn hàng đã ghi nhận kết quả thanh toán được xác minh.', 'Bước giao nội dung số và sản phẩm vật lý được theo dõi riêng. Quyền sử dụng không được tạo trực tiếp từ kết quả này.', 'Xem tiến trình đơn hàng', '?screen=F-016&state=READ_ONLY');
  if (state === 'ERROR_RECOVERABLE') return paymentStatus('attention', 'Chưa có kết quả cuối cùng', 'Kết quả hiện chưa đủ rõ để kết luận thanh toán thành công hoặc thất bại.', 'Bạn chưa cần thanh toán lại. Hãy kiểm tra lần nữa sau khi có kết nối ổn định.', 'Kiểm tra lại', '?screen=F-016&state=DEFAULT');
  if (state === 'ERROR_BLOCKING') return paymentStatus('attention', 'Giao dịch cần được kiểm tra', 'Thông tin thanh toán không khớp với đơn hàng nên đơn chưa được hoàn tất.', 'Không có bước giao sản phẩm hoặc quyền sử dụng nào được bắt đầu từ kết quả này.', 'Xem đơn hàng', '?screen=F-016&state=READ_ONLY');
  if (state === 'OFFLINE') return paymentStatus('pending', 'Không có kết nối mạng', 'Chưa thể lấy kết quả thanh toán đáng tin cậy.', 'Bạn chưa cần thanh toán lại. Kết quả trên máy chủ không bị thay đổi bởi việc mất kết nối.', 'Thử kết nối lại', '?screen=F-016&state=DEFAULT');
  if (state === 'SESSION_EXPIRED') return paymentStatus('pending', 'Bạn cần đăng nhập lại', 'Hãy đăng nhập lại để xem kết quả dành cho đơn hàng của bạn.', 'Việc đăng nhập lại không thay đổi kết quả thanh toán đã được ghi nhận.', 'Đăng nhập lại', '?screen=F-016&state=DEFAULT');
  if (state === 'READ_ONLY') return paymentStatus('verified', 'Đơn hàng không cần thanh toán thêm', 'Kết quả đã được xác nhận và màn hình này chỉ dùng để xem.', 'Nếu việc giao sản phẩm có vấn đề, hãy báo từ chi tiết đơn hàng. Không thanh toán lại.', 'Xem tiến trình đơn hàng', '?screen=F-016&state=READ_ONLY');
  if (state === 'CONFIRMATION') return paymentStatus('attention', 'Kiểm tra trước khi thử lại', 'Chỉ thử lại khi thông tin đơn hàng cho biết bạn có thể tiếp tục an toàn.', 'Một đơn hàng có thể có nhiều lần thử, nhưng không được tạo thêm khoản thanh toán sau khi đã xác nhận thành công.', 'Quay lại xem đơn hàng', '?screen=F-016&state=DEFAULT');
  return paymentStatus('pending', 'Đang chờ xác nhận', 'Kết quả thanh toán chưa được xác minh.', 'Thông báo quay lại từ trang thanh toán không phải là bằng chứng. Bạn chưa cần thanh toán lại.', 'Kiểm tra trạng thái', '?screen=F-016&state=LOADING');
}

function renderOrderDetail() {
  if (state === 'LOADING') return loadingPanel('Đang lấy tiến trình đơn hàng', 'Thanh toán, nội dung số và sản phẩm giao tận nơi đang được kiểm tra riêng.');
  if (state === 'SUCCESS') return statePanel('✓', 'Tiến trình mới nhất đã sẵn sàng', 'Thông tin đã được làm mới. Mỗi phần của đơn hàng vẫn có trạng thái riêng.', 'Xem đơn hàng', '?screen=F-017&state=DEFAULT');
  if (state === 'ERROR_RECOVERABLE') return statePanel('↻', 'Chưa lấy được tiến trình mới', 'Thông tin đang xem chưa bị thay đổi. Bạn có thể tải lại mà không tạo thao tác mới.', 'Tải lại', '?screen=F-017&state=DEFAULT');
  if (state === 'ERROR_BLOCKING') return statePanel('!', 'Chưa thể mở đơn hàng', 'Chúng tôi chưa thể xác nhận đây là đơn hàng bạn được phép xem.', 'Về danh mục');
  if (state === 'OFFLINE') return statePanel('⌁', 'Không có kết nối mạng', 'Bạn cần kết nối để xem tiến trình mới nhất. Không có thay đổi nào được gửi.', 'Thử kết nối lại', '?screen=F-017&state=DEFAULT');
  if (state === 'SESSION_EXPIRED') return statePanel('↗', 'Bạn cần đăng nhập lại', 'Hãy đăng nhập lại để tiếp tục xem đơn hàng của mình. Tiến trình đơn hàng không bị thay đổi.', 'Đăng nhập lại', '?screen=F-017&state=DEFAULT');
  if (state === 'CONFIRMATION') return statePanel('?', 'Gửi báo cáo vấn đề?', 'Báo cáo chỉ mở một yêu cầu kiểm tra. Khoản thanh toán, việc giao sản phẩm và quyền đang có chưa thay đổi.', 'Tiếp tục kiểm tra', '?screen=SCREEN-COP-ORDER-PROBLEM&state=DEFAULT');
  if (state === 'DESTRUCTIVE_CONFIRMATION') return statePanel('!', 'Hủy đơn chưa thanh toán?', 'Chỉ đơn chưa có thanh toán được xác nhận mới có thể tiếp tục. Thao tác này không tạo khoản điều chỉnh hoặc thay đổi quyền đang có.', 'Giữ lại đơn hàng', '?screen=F-017&state=DEFAULT');
  const readOnly = state === 'READ_ONLY';
  return `<p class="breadcrumb"><a href="?screen=F-012&state=DEFAULT">Danh mục</a> / Chi tiết đơn hàng</p>
    <section class="page-intro"><p class="eyebrow">TIẾN TRÌNH ĐƠN HÀNG</p><h1>Đơn hàng của bạn</h1><p class="lede">Thanh toán, giao nội dung số, giao sản phẩm tận nơi và quyền sử dụng được theo dõi riêng.</p></section>
    ${readOnly ? '<div class="trust-note commerce-note" role="status"><strong>Chỉ xem thông tin</strong><p>Không có thao tác mới nào được gửi từ trạng thái này.</p></div>' : ''}
    <section class="order-layout"><div class="commerce-stack">
      <article class="progress-card verified"><span class="check-status">Đã xác nhận</span><h2>Thanh toán</h2><p>Kết quả đã được hệ thống xác minh. Đây chưa phải là bằng chứng giao sản phẩm hoặc cấp quyền.</p></article>
      <article class="progress-card"><span class="check-status waiting">Đang chuẩn bị</span><h2>Nội dung số</h2><p>Tiến trình giao nội dung số được xác minh riêng trước khi quyền có thể được ghi nhận.</p></article>
      <article class="progress-card"><span class="check-status waiting">Đang xử lý</span><h2>Sản phẩm giao tận nơi</h2><p>Tiến trình vật lý không làm thay đổi trạng thái giao nội dung số.</p></article>
      <article class="progress-card"><span class="check-status">Chưa thay đổi</span><h2>Quyền sử dụng</h2><p>Quyền chỉ được cập nhật từ kết quả giao đã được xác minh, không trực tiếp từ thanh toán.</p></article>
    </div><aside class="summary-panel"><span class="status">Theo dõi riêng từng phần</span><h2>Cần hỗ trợ?</h2><p>Nếu có sự cố thực tế, bạn có thể gửi báo cáo để được kiểm tra.</p><a class="button" href="?screen=SCREEN-COP-ORDER-PROBLEM&state=DEFAULT">Báo vấn đề đơn hàng</a><a class="button secondary" href="?screen=F-012&state=DEFAULT">Về danh mục</a><p class="helper">Việc báo vấn đề tự nó không đổi khoản thanh toán, việc giao sản phẩm hoặc quyền đang có.</p></aside></section>`;
}

function renderSubscription() {
  if (state === 'LOADING') return loadingPanel('Đang lấy thông tin gói', 'Chúng tôi đang tách phần thuộc về bạn khỏi quyền chỉ có khi gói còn hiệu lực.');
  if (state === 'EMPTY') return statePanel('○', 'Bạn chưa có gói đang hoạt động', 'Nội dung đã mua và thuộc về bạn vẫn được giữ riêng.', 'Xem phần thuộc về bạn', '?screen=F-047&state=READ_ONLY');
  if (state === 'SUCCESS') return statePanel('✓', 'Thông tin gói đã được cập nhật', 'Phần thuộc về bạn và quyền theo gói vẫn được trình bày riêng.', 'Xem thông tin gói', '?screen=F-047&state=DEFAULT');
  if (state === 'ERROR_RECOVERABLE') return statePanel('↻', 'Chưa tải được thông tin mới', 'Bạn có thể thử lại. Phần nội dung đã mua không bị thay đổi bởi lỗi này.', 'Thử lại', '?screen=F-047&state=DEFAULT');
  if (state === 'ERROR_BLOCKING') return statePanel('!', 'Chưa thể xác nhận thông tin gói', 'Chúng tôi tạm dừng thay đổi cho đến khi thông tin đáng tin cậy sẵn sàng.', 'Về thư viện', '?screen=F-047&state=READ_ONLY');
  if (state === 'OFFLINE') return statePanel('⌁', 'Không có kết nối mạng', 'Bạn cần kết nối để xem tình trạng gói mới nhất. Nội dung đã mua vẫn được giữ riêng.', 'Thử kết nối lại', '?screen=F-047&state=DEFAULT');
  if (state === 'SESSION_EXPIRED') return statePanel('↗', 'Bạn cần đăng nhập lại', 'Hãy đăng nhập lại để xem thông tin gói. Quyền đang có không bị thay đổi.', 'Đăng nhập lại', '?screen=F-047&state=DEFAULT');
  if (state === 'CONFIRMATION') return statePanel('○', 'Chưa thể mở bước xác nhận', 'Ngày hiệu lực và ảnh hưởng của thay đổi gia hạn chưa được phê duyệt cho bản xem này.', 'Quay lại', '?screen=F-047&state=DEFAULT');
  if (state === 'DESTRUCTIVE_CONFIRMATION') return statePanel('○', 'Chưa thể mở bước dừng gia hạn', 'Cách kết thúc gia hạn và thời điểm có hiệu lực cần được xác nhận trước khi hiển thị.', 'Quay lại', '?screen=F-047&state=DEFAULT');
  const readOnly = state === 'READ_ONLY';
  return `<p class="breadcrumb"><a href="?screen=F-012&state=DEFAULT">Danh mục</a> / Gói và thanh toán</p>
    <section class="page-intro"><p class="eyebrow">QUYỀN CỦA GIA ĐÌNH</p><h1>Gói và phần thuộc về bạn</h1><p class="lede">Nội dung đã mua được giữ riêng với quyền chỉ có khi gói còn hiệu lực.</p></section>
    <section class="subscription-grid">
      <article class="ownership-card"><span class="check-status">Vẫn còn</span><h2>Phần thuộc về bạn</h2><p>Nội dung số đã mua không mất đi chỉ vì gói hết hạn.</p><a class="button secondary" href="#library">Xem thư viện</a></article>
      <article class="ownership-card"><span class="check-status waiting">Chưa có thông tin cuối</span><h2>Quyền theo gói</h2><p>Chu kỳ, ngày gia hạn và ảnh hưởng khi dừng sẽ chỉ hiển thị sau khi được xác nhận.</p><button class="button" disabled>Chưa thể thay đổi gia hạn</button></article>
    </section>
    <div class="trust-note commerce-note" role="note"><strong>${readOnly ? 'Chỉ xem thông tin' : 'Tách rõ từng loại quyền'}</strong><p>Không có khoản thanh toán hoặc thay đổi quyền nào được tạo từ bản xem này.</p></div>`;
}

function renderOrderProblem() {
  if (state === 'LOADING') return loadingPanel('Đang chuẩn bị báo cáo', 'Chúng tôi đang kiểm tra đơn hàng và thông tin bạn được phép gửi.');
  if (state === 'EMPTY') return statePanel('○', 'Chưa có đơn hàng phù hợp', 'Hãy mở một đơn hàng của bạn trước khi báo vấn đề.', 'Về danh mục');
  if (state === 'SUCCESS') return statePanel('✓', 'Vấn đề đã được ghi nhận', 'Yêu cầu kiểm tra đã được mở. Khoản thanh toán, việc giao sản phẩm và quyền đang có chưa thay đổi.', 'Xem tiến trình xử lý', '?screen=SCREEN-COP-ORDER-PROBLEM-STATUS&state=DEFAULT');
  if (state === 'ERROR_RECOVERABLE') return statePanel('↻', 'Chưa gửi được báo cáo', 'Nội dung bạn nhập vẫn còn trong bản xem này. Bạn có thể kiểm tra rồi thử lại.', 'Thử lại', '?screen=SCREEN-COP-ORDER-PROBLEM&state=DEFAULT');
  if (state === 'ERROR_BLOCKING') return statePanel('!', 'Chưa thể gửi báo cáo', 'Chúng tôi chưa thể xác nhận đơn hàng hoặc phạm vi thông tin cần thiết.', 'Về đơn hàng', '?screen=F-017&state=DEFAULT');
  if (state === 'OFFLINE') return statePanel('⌁', 'Không có kết nối mạng', 'Báo cáo chưa được gửi. Không có khoản thanh toán hoặc quyền nào thay đổi.', 'Thử kết nối lại', '?screen=SCREEN-COP-ORDER-PROBLEM&state=DEFAULT');
  if (state === 'PERMISSION_REQUIRED') return statePanel('◇', 'Bạn có thể chọn thêm bằng chứng', 'Ảnh hoặc tệp là không bắt buộc. Bạn vẫn có thể tiếp tục mà không cấp quyền truy cập.', 'Tiếp tục không đính kèm', '?screen=SCREEN-COP-ORDER-PROBLEM&state=DEFAULT');
  if (state === 'PERMISSION_DENIED') return statePanel('◇', 'Không thể mở tệp trên thiết bị', 'Bạn vẫn có thể mô tả vấn đề và gửi báo cáo mà không đính kèm.', 'Tiếp tục bằng mô tả', '?screen=SCREEN-COP-ORDER-PROBLEM&state=DEFAULT');
  if (state === 'SESSION_EXPIRED') return statePanel('↗', 'Bạn cần đăng nhập lại', 'Báo cáo chưa được gửi. Hãy đăng nhập lại rồi kiểm tra nội dung trước khi tiếp tục.', 'Đăng nhập lại', '?screen=SCREEN-COP-ORDER-PROBLEM&state=DEFAULT');
  if (state === 'READ_ONLY') return statePanel('○', 'Báo cáo đã được gửi', 'Bạn có thể xem tiến trình hiện tại. Không thể tạo báo cáo trùng cho cùng vấn đề.', 'Xem tiến trình', '?screen=SCREEN-COP-ORDER-PROBLEM-STATUS&state=DEFAULT');
  if (state === 'CONFIRMATION') return statePanel('?', 'Gửi báo cáo này?', 'Việc gửi chỉ mở yêu cầu kiểm tra và chưa áp dụng thay đổi đối với tiền, giao sản phẩm hoặc quyền.', 'Gửi để kiểm tra', '?screen=SCREEN-COP-ORDER-PROBLEM&state=SUCCESS');
  if (state === 'DESTRUCTIVE_CONFIRMATION') return statePanel('!', 'Bỏ tệp đã chọn?', 'Chỉ tệp trong bản nháp bị bỏ. Nội dung báo cáo, đơn hàng và quyền đang có không thay đổi.', 'Giữ lại tệp', '?screen=SCREEN-COP-ORDER-PROBLEM&state=DEFAULT');
  return `<p class="breadcrumb"><a href="?screen=F-017&state=DEFAULT">Chi tiết đơn hàng</a> / Báo vấn đề</p>
    <section class="page-intro"><p class="eyebrow">YÊU CẦU KIỂM TRA</p><h1>Báo vấn đề đơn hàng</h1><p class="lede">Hãy mô tả điều đã xảy ra. Báo cáo này chưa thay đổi khoản thanh toán, việc giao sản phẩm hoặc quyền của bạn.</p></section>
    <section class="problem-layout"><form class="problem-form"><div class="field"><label for="problem-kind">Điều cần kiểm tra</label><select id="problem-kind"><option>Chọn nội dung phù hợp</option><option>Giao sản phẩm</option><option>Khoản thanh toán</option><option>Nội dung số</option></select></div><div class="field"><label for="problem-detail">Mô tả vấn đề</label><textarea id="problem-detail" rows="6" placeholder="Mô tả ngắn gọn điều bạn gặp phải"></textarea></div><div class="attachment-box"><strong>Bằng chứng nếu có</strong><p>Bạn có thể gửi mô tả mà không đính kèm tệp.</p><button class="button secondary" type="button">Chọn tệp</button></div><a class="button" href="?screen=SCREEN-COP-ORDER-PROBLEM&state=CONFIRMATION">Kiểm tra trước khi gửi</a></form><aside class="trust-note"><strong>Điều sẽ xảy ra tiếp theo</strong><p>Yêu cầu được kiểm tra dựa trên thông tin đáng tin cậy. Chỉ kết quả đã được xác minh và xác nhận bởi người có thẩm quyền khác mới có thể dẫn tới biện pháp bắt buộc.</p></aside></section>`;
}

function renderOrderProblemStatus() {
  if (state === 'LOADING') return loadingPanel('Đang lấy tiến trình xử lý', 'Chúng tôi đang kiểm tra thông tin mới nhất cho yêu cầu của bạn.');
  if (state === 'EMPTY') return statePanel('○', 'Chưa có yêu cầu cần theo dõi', 'Hãy mở một báo cáo từ chi tiết đơn hàng khi có sự cố thực tế.', 'Về đơn hàng', '?screen=F-017&state=DEFAULT');
  if (state === 'SUCCESS') return statePanel('○', 'Chưa thể minh họa kết quả bắt buộc', 'Loại biện pháp, ảnh hưởng chính xác và lời giải thích dành cho người dùng cần được phê duyệt trước khi hiển thị.', 'Xem tiến trình hiện tại', '?screen=SCREEN-COP-ORDER-PROBLEM-STATUS&state=DEFAULT');
  if (state === 'ERROR_RECOVERABLE') return statePanel('↻', 'Tiến trình vừa thay đổi', 'Hãy tải lại để xem thông tin mới nhất. Không có thay đổi nào được áp dụng từ màn hình này.', 'Tải lại', '?screen=SCREEN-COP-ORDER-PROBLEM-STATUS&state=DEFAULT');
  if (state === 'ERROR_BLOCKING') return statePanel('!', 'Chưa thể mở tiến trình xử lý', 'Chúng tôi chưa thể xác nhận yêu cầu bạn được phép xem.', 'Về đơn hàng', '?screen=F-017&state=DEFAULT');
  if (state === 'OFFLINE') return statePanel('⌁', 'Không có kết nối mạng', 'Bạn cần kết nối để xem tiến trình mới nhất. Không có kết quả nào được suy đoán khi mất mạng.', 'Thử kết nối lại', '?screen=SCREEN-COP-ORDER-PROBLEM-STATUS&state=DEFAULT');
  if (state === 'SESSION_EXPIRED') return statePanel('↗', 'Bạn cần đăng nhập lại', 'Hãy đăng nhập lại để xem yêu cầu của mình. Tiến trình xử lý không bị thay đổi.', 'Đăng nhập lại', '?screen=SCREEN-COP-ORDER-PROBLEM-STATUS&state=DEFAULT');
  if (state === 'CONFIRMATION') return statePanel('?', 'Gửi thêm thông tin?', 'Thông tin bổ sung sẽ được kiểm tra cùng yêu cầu hiện tại và chưa tự tạo thay đổi đối với tiền hoặc quyền.', 'Quay lại tiến trình', '?screen=SCREEN-COP-ORDER-PROBLEM-STATUS&state=DEFAULT');
  const readOnly = state === 'READ_ONLY';
  return `<p class="breadcrumb"><a href="?screen=F-017&state=DEFAULT">Chi tiết đơn hàng</a> / Tiến trình xử lý</p>
    <section class="page-intro"><p class="eyebrow">ĐANG ĐƯỢC KIỂM TRA</p><h1>Tiến trình vấn đề đơn hàng</h1><p class="lede">Báo cáo đã được ghi nhận nhưng chưa tự tạo thay đổi đối với khoản thanh toán, việc giao sản phẩm hoặc quyền.</p></section>
    <section class="case-layout"><ol class="case-steps"><li class="done"><strong>Đã ghi nhận</strong><span>Thông tin ban đầu đã được lưu để kiểm tra.</span></li><li class="current"><strong>Đang kiểm tra căn cứ</strong><span>Thông tin từ đơn hàng, giao sản phẩm và giao dịch được đối chiếu.</span></li><li><strong>Chưa có kết luận</strong><span>Không có kết quả hoặc thời hạn được suy đoán.</span></li></ol><aside class="summary-panel"><span class="status">${readOnly ? 'Chỉ xem tiến trình' : 'Chưa áp dụng thay đổi'}</span><h2>Nếu cần biện pháp bắt buộc</h2><p>Chỉ căn cứ đã được xác minh, ảnh hưởng chính xác và xác nhận của người có thẩm quyền khác mới có thể được áp dụng.</p><a class="button secondary" href="?screen=SCREEN-COP-ORDER-PROBLEM-STATUS&state=CONFIRMATION">Gửi thêm thông tin</a><a class="button secondary" href="?screen=F-017&state=DEFAULT">Về đơn hàng</a></aside></section>`;
}

const operatorConfigs = {
  'SCREEN-COP-OP-PRODUCT': {
    eyebrow: 'Danh mục vận hành', title: 'Phiên bản sản phẩm',
    summary: 'Soạn và kiểm tra phiên bản trước khi chuyển sang bước xem xét độc lập.',
    primary: 'Gửi để xem xét', success: 'Bản nháp đã được ghi nhận. Sản phẩm chưa được phát hành.',
    guard: 'Người soạn không tự xác nhận bước phát hành.',
    columns: ['Phiên bản', 'Tình trạng', 'Bước tiếp theo'],
    rows: [['Bản nháp hiện tại', 'Đang soạn', 'Hoàn thiện thông tin'], ['Bản đã gửi trước', 'Đang được xem xét', 'Chờ người khác xác nhận']],
    confirm: 'Gửi bản hiện tại để người có thẩm quyền khác xem xét? Chưa có nội dung nào được phát hành.'
  },
  'SCREEN-COP-OP-OFFER': {
    eyebrow: 'Danh mục vận hành', title: 'Lựa chọn bán',
    summary: 'Ghép sản phẩm, điều kiện áp dụng và thời gian hiệu lực theo phiên bản.',
    primary: 'Gửi để xem xét', success: 'Bản nháp đã được ghi nhận. Lựa chọn bán chưa có hiệu lực.',
    guard: 'Chỉ phiên bản đã được xem xét độc lập mới có thể mở bán.',
    columns: ['Bản soạn', 'Liên kết sản phẩm', 'Tình trạng'],
    rows: [['Bản hiện tại', 'Chưa công bố', 'Đang soạn'], ['Bản trước', 'Đã khóa để xem xét', 'Chờ xác nhận']],
    confirm: 'Gửi lựa chọn bán để xem xét? Việc này chưa làm lựa chọn xuất hiện với người mua.'
  },
  'SCREEN-COP-OP-PRICEBOOK': {
    eyebrow: 'Điều kiện thương mại', title: 'Bảng giá',
    summary: 'Kiểm soát phiên bản và thời gian hiệu lực mà không đưa giá chưa duyệt ra ngoài.',
    primary: 'Gửi để xem xét', success: 'Bản nháp đã được ghi nhận. Chưa có giá nào được đưa vào sử dụng.',
    guard: 'Giá trị và cách làm tròn phải đến từ cấu hình đã được phê duyệt.',
    columns: ['Phiên bản', 'Phạm vi', 'Tình trạng'],
    rows: [['Bản hiện tại', 'Chưa công bố', 'Đang soạn'], ['Bản đang dùng', 'Thông tin đã che', 'Chỉ xem']],
    confirm: 'Gửi bảng giá để xem xét? Việc này chưa thay đổi số tiền người mua nhìn thấy.'
  },
  'SCREEN-COP-OP-PROMOTION': {
    eyebrow: 'Điều kiện thương mại', title: 'Ưu đãi',
    summary: 'Soạn điều kiện áp dụng rõ ràng, không tạo khẩn cấp hoặc khan hiếm giả.',
    primary: 'Gửi để xem xét', success: 'Bản nháp đã được ghi nhận. Chưa có ưu đãi nào được kích hoạt.',
    guard: 'Kết hợp ưu đãi mơ hồ phải bị từ chối, không để giao diện tự chọn tổng tiền.',
    columns: ['Bản soạn', 'Thời gian', 'Tình trạng'],
    rows: [['Bản hiện tại', 'Chưa xác nhận', 'Đang soạn'], ['Bản trước', 'Đã kết thúc', 'Chỉ xem']],
    confirm: 'Gửi ưu đãi để xem xét? Việc này chưa thay đổi báo giá hoặc đơn hàng.'
  },
  'SCREEN-COP-OP-ORDER-SEARCH': {
    eyebrow: 'Hỗ trợ đơn hàng', title: 'Tra cứu đơn hàng',
    summary: 'Tìm đúng hồ sơ theo mục đích công việc và chỉ hiển thị thông tin đã che.',
    primary: 'Tra cứu', success: '',
    guard: 'Không mở rộng kết quả khi thiếu thông tin; mọi lần xem dữ liệu nhạy cảm đều được ghi nhận.',
    columns: ['Đơn hàng', 'Thanh toán', 'Giao sản phẩm'],
    rows: [['Đơn •••• 1042', 'Đang kiểm tra', 'Tách theo từng phần'], ['Đơn •••• 0871', 'Đã xác minh', 'Đã hoàn tất']],
    confirm: ''
  },
  'SCREEN-COP-OP-ORDER': {
    eyebrow: 'Hỗ trợ đơn hàng', title: 'Chi tiết đơn hàng',
    summary: 'Xem lịch sử nối tiếp của đơn, thanh toán và từng phần giao sản phẩm.',
    primary: 'Gửi đề nghị kiểm tra', success: 'Đề nghị kiểm tra đã được ghi nhận. Đơn hàng, tiền và quyền chưa thay đổi.',
    guard: 'Màn hình này không được sửa trực tiếp khoản thanh toán hoặc quyền sử dụng.',
    columns: ['Mốc', 'Tình trạng', 'Nguồn xác nhận'],
    rows: [['Đơn hàng', 'Đã tạo', 'Bản ghi hệ thống'], ['Thanh toán', 'Đã xác minh', 'Bằng chứng đã che'], ['Nội dung số', 'Đang xử lý', 'Yêu cầu riêng'], ['Sản phẩm giao tận nơi', 'Chưa bắt đầu', 'Yêu cầu riêng']],
    confirm: 'Gửi đề nghị kiểm tra? Việc này chỉ mở bước đối chiếu và chưa áp dụng thay đổi.'
  },
  'SCREEN-COP-OP-PAYMENT-ATTEMPT': {
    eyebrow: 'Kiểm tra giao dịch', title: 'Lần thử thanh toán',
    summary: 'Xem kết quả đã xác minh và quyết định có an toàn để kiểm tra lại hay không.',
    primary: 'Đề nghị đối chiếu', success: 'Đề nghị đối chiếu đã được ghi nhận. Không có khoản thu mới được tạo.',
    guard: 'Không hiển thị dữ liệu thẻ, bí mật hoặc nội dung thô từ bên xử lý thanh toán.',
    columns: ['Lần thử', 'Kết quả', 'Hành động an toàn'],
    rows: [['Lần 02', 'Chưa xác định', 'Chờ đối chiếu'], ['Lần 01', 'Không thành công', 'Không tạo quyền']],
    confirm: 'Gửi lần thử này sang đối chiếu? Việc này không yêu cầu thanh toán lại và không tạo khoản thu.'
  },
  'SCREEN-COP-OP-WEBHOOK': {
    eyebrow: 'Kiểm tra thông báo thanh toán', title: 'Hộp nhận thông báo',
    summary: 'Theo dõi thông báo đã được xác thực, trùng lặp hoặc bị từ chối mà không lộ nội dung nhạy cảm.',
    primary: 'Đề nghị xử lý lại an toàn', success: 'Đề nghị đã được ghi nhận. Không có yêu cầu thu tiền mới được gửi.',
    guard: 'Xử lý lại chỉ đọc bản ghi đã xác thực và phải cho cùng một kết quả ổn định.',
    columns: ['Thông báo', 'Kiểm tra', 'Kết quả'],
    rows: [['Thông báo •••• 731', 'Đã xác thực', 'Đã xử lý'], ['Thông báo •••• 645', 'Trùng lặp', 'Không tạo tác động'], ['Thông báo •••• 592', 'Không hợp lệ', 'Đã từ chối']],
    confirm: 'Đề nghị xử lý lại bản ghi đã xác thực? Việc này không gửi yêu cầu thu tiền và không lặp tác động cũ.'
  },
  'O-031': {
    eyebrow: 'Kiểm soát tài chính', title: 'Đối soát đơn và thanh toán',
    summary: 'So sánh nguồn đã xác minh, giữ nguyên lịch sử và chuyển sai lệch sang quy trình kiểm soát.',
    primary: 'Gửi đề xuất để kiểm tra', success: 'Đề xuất đã được ghi nhận nhưng chưa được áp dụng.',
    guard: 'Không sửa đè lịch sử; thay đổi nhạy cảm cần người khác xác nhận và phải ghi được đầy đủ.',
    columns: ['Hồ sơ', 'Sai lệch', 'Tình trạng'],
    rows: [['Đối soát •••• 204', 'Thông báo thanh toán trùng', 'Sẵn sàng lập đề xuất'], ['Đối soát •••• 177', 'Nguồn đã khớp', 'Đã đóng']],
    confirm: 'Gửi đề xuất để một người có thẩm quyền khác kiểm tra? Việc gửi chưa áp dụng thay đổi.'
  },
  'SCREEN-COP-OP-FULFILLMENT': {
    eyebrow: 'Giao sản phẩm', title: 'Theo dõi giao sản phẩm',
    summary: 'Theo dõi nội dung số và sản phẩm giao tận nơi như hai tiến trình độc lập.',
    primary: 'Đề nghị kiểm tra lại', success: 'Đề nghị kiểm tra đã được ghi nhận. Thanh toán và các quyền đã có không bị viết lại.',
    guard: 'Chỉ thanh toán đã xác minh mới có thể bắt đầu yêu cầu giao; lỗi giao không xóa lịch sử thanh toán.',
    columns: ['Phần giao', 'Tình trạng', 'Bước tiếp theo'],
    rows: [['Nội dung số', 'Đã hoàn tất', 'Chờ xác nhận quyền'], ['Sản phẩm giao tận nơi', 'Cần kiểm tra', 'Đối chiếu riêng']],
    confirm: 'Gửi đề nghị kiểm tra lại phần giao này? Không có yêu cầu giao trùng nào được tạo từ màn hình.'
  },
  'SCREEN-COP-OP-REMEDY': {
    eyebrow: 'Khắc phục bắt buộc', title: 'Hàng đợi khắc phục',
    summary: 'Phân loại ngoại lệ đã được báo và chỉ tiến tiếp khi có căn cứ đáng tin cậy.',
    primary: 'Gửi sang kiểm tra căn cứ', success: 'Hồ sơ đã được chuyển sang kiểm tra. Chưa có thay đổi nào đối với tiền hoặc quyền.',
    guard: 'Báo cáo ban đầu không tạo tác động; kết quả bắt buộc cần căn cứ, ảnh hưởng chính xác và xác nhận độc lập.',
    columns: ['Hồ sơ', 'Căn cứ', 'Tình trạng'],
    rows: [['Hồ sơ •••• 318', 'Đang kiểm tra', 'Chưa có kết luận'], ['Hồ sơ •••• 271', 'Không xác minh được', 'Không áp dụng thay đổi']],
    confirm: 'Gửi hồ sơ sang kiểm tra căn cứ? Việc này chưa tạo thay đổi đối với tiền, giao sản phẩm hoặc quyền.'
  },
  'SCREEN-COP-OP-ADJUSTMENT': {
    eyebrow: 'Kiểm soát thay đổi', title: 'Duyệt điều chỉnh giao dịch',
    summary: 'Xem nguồn đã xác minh, ảnh hưởng chính xác và bằng chứng xác nhận độc lập trước khi áp dụng.',
    primary: 'Chưa thể duyệt', success: 'Chưa thể minh họa kết quả điều chỉnh khi ma trận phê duyệt và ảnh hưởng chưa được chốt.',
    guard: 'Người đề xuất không được xác nhận chính đề xuất đó; nếu không ghi được đầy đủ thì không áp dụng.',
    columns: ['Nguồn', 'Ảnh hưởng', 'Xác nhận'],
    rows: [['Nguồn •••• 514', 'Đã mô tả chính xác', 'Chờ người khác xác nhận'], ['Lịch sử gốc', 'Được giữ nguyên', 'Chỉ xem']],
    confirm: 'Chưa thể hiển thị bước xác nhận khi quyền phê duyệt và ngưỡng áp dụng chưa được chốt.'
  }
};

const reconciliationEffect = [
  ['Hồ sơ', 'Đối soát •••• 204'],
  ['Loại sai lệch', 'Thông báo thanh toán trùng'],
  ['Đề xuất', 'Đánh dấu thông báo lặp là không tạo tác động'],
  ['Ảnh hưởng tiền', '0 VND'],
  ['Ghi nhận kế toán', 'Không tạo bút toán'],
  ['Giao sản phẩm và quyền sử dụng', 'Không thay đổi'],
  ['Lịch sử gốc', 'Được giữ nguyên']
];

function reconciliationEffectList() {
  return `<dl class="effect-list">${reconciliationEffect.map(([term, description]) => `<div><dt>${term}</dt><dd>${description}</dd></div>`).join('')}</dl>`;
}

function renderReconciliationDecision(mode) {
  const isSuccess = mode === 'success';
  return `<section class="reconciliation-decision" aria-labelledby="reconciliation-decision-title">
    <div class="decision-heading">
      <div class="state-symbol" aria-hidden="true">${isSuccess ? '✓' : '?'}</div>
      <div>
        <p class="eyebrow">${isSuccess ? 'Đã ghi nhận an toàn' : 'Kiểm tra trước khi gửi'}</p>
        <h1 id="reconciliation-decision-title">${isSuccess ? 'Đề xuất đang chờ người khác kiểm tra' : 'Xác nhận đúng hồ sơ và tác động'}</h1>
        <p>${isSuccess
          ? 'Mã tham chiếu đề xuất •••• 842 đã được tạo. Đề xuất chưa được áp dụng và không tự thay đổi tiền, kế toán, giao sản phẩm hoặc quyền sử dụng.'
          : 'Bạn sắp gửi đề xuất này để một người có thẩm quyền khác kiểm tra. Hãy đối chiếu từng mục; việc gửi chưa áp dụng thay đổi.'}</p>
      </div>
    </div>
    ${reconciliationEffectList()}
    <div class="decision-next">
      <strong>${isSuccess ? 'Bước tiếp theo' : 'Điều sẽ xảy ra'}</strong>
      <p>${isSuccess
        ? 'Một người khác sẽ kiểm tra đúng đề xuất này. Nếu thông tin thay đổi, đề xuất phải được lập lại; không có tác động tự động.'
        : 'Đề xuất được khóa theo nội dung đang hiển thị và chuyển sang hàng đợi kiểm tra độc lập. Bạn không thể tự xác nhận đề xuất của mình.'}</p>
    </div>
    <div class="decision-actions">
      <a class="button ${isSuccess ? '' : 'secondary'}" href="?screen=O-031&state=DEFAULT">${isSuccess ? 'Về hồ sơ đối soát' : 'Quay lại kiểm tra'}</a>
      ${isSuccess ? '' : '<a class="button" href="?screen=O-031&state=SUCCESS">Gửi đề xuất để kiểm tra</a>'}
    </div>
  </section>`;
}

function renderReconciliationWorkspace(config, readOnly) {
  return `<section class="operator-hero"><div><p class="eyebrow">${config.eyebrow}</p><h1>${config.title}</h1><p class="lede">${config.summary}</p></div><div class="operator-context"><span>${readOnly ? 'Chỉ xem' : 'Phạm vi được giao'}</span><strong>Dữ liệu nhạy cảm đã được che</strong><small>Mọi lần xem và đề nghị thay đổi đều được ghi nhận.</small></div></section>
    <section class="operator-layout"><div class="operator-panel"><div class="operator-toolbar"><div><h2>Hồ sơ hiện tại</h2><p>Chọn đúng một hồ sơ trước khi lập đề xuất.</p></div><button class="button secondary" type="button">Làm mới</button></div>
      <div class="operator-table" role="table" aria-label="${config.title}"><div class="operator-row operator-head" role="row">${config.columns.map(value => `<span role="columnheader">${value}</span>`).join('')}</div>
        <div class="operator-row selected-record" role="row" aria-selected="true"><span role="cell"><button class="record-choice" type="button" aria-pressed="true">Đối soát •••• 204<small>Đang chọn</small></button></span><span role="cell">Thông báo thanh toán trùng</span><span role="cell">Sẵn sàng lập đề xuất</span></div>
        <div class="operator-row" role="row"><span role="cell">Đối soát •••• 177</span><span role="cell">Nguồn đã khớp</span><span role="cell">Đã đóng</span></div>
      </div></div>
      <aside class="operator-side"><span class="status">${readOnly ? 'Không thể thay đổi' : 'Hồ sơ đang chọn'}</span><h2>Đối soát •••• 204</h2>
        <div class="selected-effect-summary"><strong>Đề xuất đang chuẩn bị</strong><p>Thông báo trùng được đánh dấu là không tạo tác động.</p><ul><li>Tiền: 0 VND</li><li>Kế toán: không tạo bút toán</li><li>Giao sản phẩm và quyền: không đổi</li></ul></div>
        <a class="button ${readOnly ? 'disabled-link' : ''}" ${readOnly ? 'aria-disabled="true"' : 'href="?screen=O-031&state=CONFIRMATION"'}>${readOnly ? 'Chỉ xem hồ sơ' : config.primary}</a>
        <p class="helper">Lịch sử không bị sửa. Việc mở hồ sơ hoặc gửi đề xuất không tự áp dụng thay đổi.</p>
      </aside></section>`;
}

function renderOperator() {
  const config = operatorConfigs[screen];
  const home = `?screen=${screen}&state=DEFAULT`;
  if (state === 'LOADING') return loadingPanel(`Đang lấy ${config.title.toLowerCase()}`, 'Thông tin mới nhất và quyền truy cập đang được kiểm tra.');
  if (state === 'EMPTY') return statePanel('○', 'Chưa có hồ sơ phù hợp', 'Không có dữ liệu trong phạm vi bạn được phép xem. Không có thay đổi nào được áp dụng.', 'Tải lại', home);
  if (screen === 'O-031' && state === 'SUCCESS') return renderReconciliationDecision('success');
  if (state === 'SUCCESS') return statePanel('✓', 'Đã ghi nhận', config.success, 'Về màn hình chính', home);
  if (state === 'ERROR_RECOVERABLE') return statePanel('↻', 'Thông tin vừa thay đổi', 'Hãy tải lại để xem bản mới nhất trước khi tiếp tục. Thao tác vừa rồi chưa được áp dụng.', 'Tải lại', home);
  if (state === 'ERROR_BLOCKING') return statePanel('!', 'Chưa thể tiếp tục', 'Nguồn thông tin hoặc nhật ký bắt buộc chưa sẵn sàng. Không có thay đổi nhạy cảm nào được áp dụng.', 'Về màn hình an toàn', '?screen=SCREEN-COP-OP-ORDER-SEARCH&state=DEFAULT');
  if (state === 'OFFLINE') return statePanel('⌁', 'Không có kết nối mạng', 'Bạn cần kết nối để xem thông tin mới nhất. Không có lệnh thay đổi nào được gửi.', 'Thử kết nối lại', home);
  if (state === 'PERMISSION_DENIED') return statePanel('◇', 'Bạn không có quyền truy cập', 'Chỉ những hồ sơ được giao đúng mục đích mới có thể được xem hoặc thay đổi.', 'Về tra cứu đơn hàng', '?screen=SCREEN-COP-OP-ORDER-SEARCH&state=DEFAULT');
  if (state === 'SESSION_EXPIRED') return statePanel('↗', 'Bạn cần đăng nhập lại', 'Hãy đăng nhập lại để tiếp tục. Bản nháp và hồ sơ gốc chưa bị thay đổi.', 'Đăng nhập lại', home);
  if (screen === 'O-031' && state === 'CONFIRMATION') return renderReconciliationDecision('confirmation');
  if (state === 'CONFIRMATION') return statePanel('?', 'Kiểm tra trước khi gửi', config.confirm, config.primary, `?screen=${screen}&state=SUCCESS`);
  if (state === 'DESTRUCTIVE_CONFIRMATION') return statePanel('!', 'Chưa thể mở bước thay đổi nhạy cảm', 'Quyền xác nhận, ảnh hưởng chính xác và cách ghi nhận bắt buộc chưa được chốt. Không có thay đổi nào được áp dụng.', 'Quay lại', home);
  const readOnly = state === 'READ_ONLY';
  if (screen === 'O-031') return renderReconciliationWorkspace(config, readOnly);
  return `<section class="operator-hero"><div><p class="eyebrow">${config.eyebrow}</p><h1>${config.title}</h1><p class="lede">${config.summary}</p></div><div class="operator-context"><span>${readOnly ? 'Chỉ xem' : 'Phạm vi được giao'}</span><strong>Dữ liệu nhạy cảm đã được che</strong><small>Mọi lần xem và đề nghị thay đổi đều được ghi nhận.</small></div></section>
    <section class="operator-layout"><div class="operator-panel"><div class="operator-toolbar"><div><h2>Hồ sơ hiện tại</h2><p>Thông tin minh họa xác định, không phải dữ liệu thật.</p></div><button class="button secondary" type="button">Làm mới</button></div>
      <div class="operator-table" role="table" aria-label="${config.title}"><div class="operator-row operator-head" role="row">${config.columns.map(value => `<span role="columnheader">${value}</span>`).join('')}</div>${config.rows.map(row => `<div class="operator-row" role="row">${row.map(value => `<span role="cell">${value}</span>`).join('')}</div>`).join('')}</div></div>
      <aside class="operator-side"><span class="status">${readOnly ? 'Không thể thay đổi' : 'Chưa áp dụng thay đổi'}</span><h2>Điểm kiểm soát</h2><p>${config.guard}</p><a class="button ${readOnly ? 'disabled-link' : ''}" ${readOnly ? 'aria-disabled="true"' : `href="?screen=${screen}&state=CONFIRMATION"`}>${readOnly ? 'Chỉ xem hồ sơ' : config.primary}</a><p class="helper">Không có khoản tiền, việc giao sản phẩm hoặc quyền sử dụng nào được thay đổi chỉ từ việc mở màn hình này.</p></aside></section>`;
}

const renderers = {
  'F-012': renderCatalogue,
  'F-013': renderProduct,
  'F-014': renderCart,
  'F-015': renderCheckout,
  'F-016': renderPaymentResult,
  'F-017': renderOrderDetail,
  'F-047': renderSubscription,
  'SCREEN-COP-ORDER-PROBLEM': renderOrderProblem,
  'SCREEN-COP-ORDER-PROBLEM-STATUS': renderOrderProblemStatus,
  ...Object.fromEntries(operatorScreenIds.map(id => [id, renderOperator]))
};
const titles = {
  'F-012': 'Active Playbook — Danh mục sản phẩm',
  'F-013': 'Active Playbook — Chi tiết sản phẩm',
  'F-014': 'Active Playbook — Giỏ hàng',
  'F-015': 'Active Playbook — Kiểm tra trước khi đặt hàng',
  'F-016': 'Active Playbook — Kết quả thanh toán',
  'F-017': 'Active Playbook — Chi tiết đơn hàng',
  'F-047': 'Active Playbook — Gói và phần thuộc về bạn',
  'SCREEN-COP-ORDER-PROBLEM': 'Active Playbook — Báo vấn đề đơn hàng',
  'SCREEN-COP-ORDER-PROBLEM-STATUS': 'Active Playbook — Tiến trình vấn đề đơn hàng',
  ...Object.fromEntries(operatorScreenIds.map(id => [id, `Active Playbook — ${operatorConfigs[id].title}`]))
};
main.innerHTML = renderers[screen]();
document.title = titles[screen];

if (operatorScreenIds.includes(screen)) {
  document.body.classList.add('operator');
  const brand = document.querySelector('.brand');
  brand.href = '?screen=SCREEN-COP-OP-ORDER-SEARCH&state=DEFAULT';
  brand.setAttribute('aria-label', 'Active Playbook, về trang vận hành');
  const nav = document.querySelector('nav');
  nav.setAttribute('aria-label', 'Điều hướng vận hành');
  nav.innerHTML = '<a href="?screen=SCREEN-COP-OP-PRODUCT&state=DEFAULT">Sản phẩm</a><a href="?screen=SCREEN-COP-OP-ORDER-SEARCH&state=DEFAULT">Đơn hàng</a><a href="?screen=O-031&state=DEFAULT">Đối soát</a><a href="?screen=SCREEN-COP-OP-REMEDY&state=DEFAULT">Khắc phục bắt buộc</a>';
  document.querySelector('footer p').textContent = 'Thay đổi nhạy cảm chỉ được áp dụng khi đủ căn cứ, xác nhận độc lập và ghi nhận đầy đủ.';
}

const forbiddenVisibleTerms = ['Screen ID', 'backend', 'frontend', 'API', 'payload', 'telemetry', 'session', 'recovery', 'fallback', 'challenge', 'factor', 'registry', 'policy', 'scope', 'role', '[OWNER DECISION REQUIRED]', 'PROVISIONAL_PENDING_', 'BR-', 'OD-', 'ODG-', 'EVT-'];
const userFacingText = `${document.body.innerText} ${[...document.querySelectorAll('[aria-label], [alt], [placeholder], [title]')].map(node => `${node.getAttribute('aria-label') || ''} ${node.getAttribute('alt') || ''} ${node.getAttribute('placeholder') || ''} ${node.getAttribute('title') || ''}`).join(' ')}`;
const blocked = forbiddenVisibleTerms.filter(term => userFacingText.includes(term));
document.body.dataset.userLanguageGate = blocked.length === 0 ? 'passed' : 'failed';
const ownerDecisionBlocked = (screen === 'F-015' && ['SUCCESS', 'CONFIRMATION'].includes(state))
  || (screen === 'F-047' && ['CONFIRMATION', 'DESTRUCTIVE_CONFIRMATION'].includes(state))
  || (screen === 'SCREEN-COP-ORDER-PROBLEM-STATUS' && state === 'SUCCESS')
  || (operatorScreenIds.includes(screen) && state === 'DESTRUCTIVE_CONFIRMATION')
  || (screen === 'SCREEN-COP-OP-ADJUSTMENT' && ['SUCCESS', 'CONFIRMATION'].includes(state));
if (ownerDecisionBlocked) document.body.classList.add('owner-decision-blocked');
if (blocked.length) {
  main.innerHTML = statePanel('!', 'Bản xem trước chưa sẵn sàng', 'Nội dung cần được chỉnh lại trước khi xem.', 'Về danh mục');
  document.body.classList.add('user-copy-blocked');
}

function markVisualReviewReady() {
  setTimeout(() => {
    document.body.dataset.visualReviewReady = blocked.length === 0 && !ownerDecisionBlocked ? 'true' : 'false';
  }, 100);
}

if (document.readyState === 'complete') markVisualReviewReady();
else window.addEventListener('load', markVisualReviewReady, { once: true });
