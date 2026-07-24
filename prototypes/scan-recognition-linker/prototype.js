(function () {
  const params = new URLSearchParams(window.location.search);
  const screen = params.get("screen") || "F-028";
  const state = params.get("state") || "DEFAULT";
  const variant = params.get("variant") || "FACTUAL";
  const captureWidth = Number.parseInt(params.get("captureWidth") || "", 10);
  if (Number.isFinite(captureWidth) && captureWidth >= 320 && captureWidth <= 1600) {
    document.documentElement.style.width = `${captureWidth}px`;
    document.body.style.width = `${captureWidth}px`;
    document.body.style.maxWidth = `${captureWidth}px`;
  }
  const app = document.getElementById("app");

  const blocked = new Set([]);

  const notApplicable = {
    "F-028": new Set(["EMPTY", "READ_ONLY", "CONFIRMATION", "DESTRUCTIVE_CONFIRMATION"]),
    "F-029": new Set(["PERMISSION_REQUIRED", "PERMISSION_DENIED", "CONFIRMATION", "DESTRUCTIVE_CONFIRMATION"]),
    "F-030": new Set(["EMPTY", "PERMISSION_REQUIRED", "PERMISSION_DENIED", "CONFIRMATION", "DESTRUCTIVE_CONFIRMATION"]),
    "O-008": new Set(["PERMISSION_REQUIRED", "DESTRUCTIVE_CONFIRMATION"])
  };

  const selectedCards = `
    <div class="selected-row" aria-label="Các thẻ đã chọn">
      <span class="chip">Hạt giống</span>
      <span class="chip">Nước</span>
    </div>`;

  const confirmedCard = `
    <div class="selected-row" aria-label="Thẻ vừa được xác nhận">
      <span class="chip">Hạt giống</span>
    </div>`;

  const actions = (primary, secondary, kind) => `
    <div class="actions">
      ${primary ? `<button class="${kind === "danger" ? "danger-quiet" : "primary"}" type="button">${primary}</button>` : ""}
      ${secondary ? `<button class="secondary" type="button">${secondary}</button>` : ""}
    </div>`;

  const notice = (tone, icon, title, description) => `
    <section class="content-card notice ${tone || ""}" aria-labelledby="notice-title">
      <div class="notice-icon" aria-hidden="true">${icon}</div>
      <div>
        <h2 id="notice-title">${title}</h2>
        <p>${description}</p>
      </div>
    </section>`;

  const familyHeader = (title) => `
    <header class="family-header">
      <img class="brand-mark" src="../../design/brand/active-playbook-mark.png" alt="Active Playbook" />
      <div class="header-title"><small>Cùng khám phá</small><strong>${title}</strong></div>
      <button class="quiet-button" type="button">Đóng</button>
    </header>`;

  const familyShell = (title, body, className) => `
    <div class="family-shell ${className || ""}">
      <div class="family-frame">
        ${familyHeader(title)}
        <main id="main" class="family-main" tabindex="-1">${body}</main>
      </div>
    </div>`;

  const scanStage = (mode) => {
    if (mode === "confirmed") {
      return `<section class="content-card scan-stage" aria-label="Thẻ đã được nhận diện">
        <div class="scan-window"><div class="scan-card"><span class="seed-icon" aria-hidden="true"></span><strong>Hạt giống</strong></div></div>
      </section>`;
    }
    const message = mode === "active" ? "Giữ thẻ trong khung một chút" : "Mã trên thẻ sẽ nằm trong khung này";
    return `<section class="content-card scan-stage" aria-label="${message}">
      <div class="scan-window"><strong>${message}</strong></div>
    </section>`;
  };

  function renderF028() {
    const successVariants = {
      CARD_CONFIRMED: ["Đã nhận ra thẻ", "Hạt giống đã được thêm vào danh sách. Quyền sử dụng nội dung chưa thay đổi.", "Đã thêm thẻ", "Xem danh sách", "Chọn thẻ theo cách khác", "confirmed"],
      DUPLICATE_IGNORED: ["Thẻ này đã có trong danh sách", "Không có lựa chọn thứ hai nào được tạo. Danh sách và quyền sử dụng nội dung không thay đổi.", "Không thêm lần nữa", "Xem danh sách", "Chọn thẻ theo cách khác", "confirmed"]
    };
    const recoverableVariants = {
      NOT_RECOGNIZED: ["Chưa nhận ra thẻ", "Hãy đưa thẻ gần hơn hoặc chọn thẻ theo cách khác. Danh sách của bạn vẫn được giữ.", "Có thể thử lại", "Thử lại", "Chọn thẻ theo cách khác", "idle"],
      CAMERA_UNAVAILABLE: ["Máy ảnh chưa sẵn sàng", "Không có hình ảnh nào được lưu. Bạn vẫn có thể chọn thẻ theo cách khác.", "Có thể tiếp tục cách khác", "Thử lại", "Chọn thẻ theo cách khác", "idle"],
      MAPPING_UNAVAILABLE: ["Chưa thể kiểm tra thẻ", "Thông tin cần thiết chưa sẵn sàng nên thẻ chưa được thêm. Danh sách và quyền của bạn không thay đổi.", "Có thể thử lại", "Thử lại", "Chọn thẻ theo cách khác", "idle"]
    };
    const blockingVariants = {
      EDITION_RECALLED: ["Vui lòng dừng dùng thẻ này", "Thẻ thuộc phạm vi cần ngừng sử dụng. Hãy xem hướng dẫn dành cho người lớn; các thẻ khác và quyền của bạn không thay đổi.", "Cần dừng lại", "Chọn thẻ khác", "Xem hướng dẫn", "confirmed"],
      EDITION_RETIRED: ["Phiên bản thẻ này không còn được hỗ trợ", "Thẻ này chưa thể dùng với hoạt động hiện tại. Đây không phải thông báo thu hồi và quyền của bạn không thay đổi.", "Không thể dùng thẻ này", "Chọn thẻ khác", "Xem hướng dẫn", "confirmed"],
      VERSION_MISMATCH: ["Chưa thể kiểm tra thẻ an toàn", "Thông tin trên thiết bị chưa khớp nên thẻ chưa được thêm. Hãy cập nhật dữ liệu đã được kiểm tra hoặc chọn thẻ khác.", "Cần dữ liệu phù hợp", "Chọn thẻ khác", "Thử kết nối lại", "confirmed"],
      MAPPING_INTEGRITY_FAILED: ["Chưa thể tin cậy thông tin của thẻ", "Thiết bị không dùng thông tin chưa được xác minh. Không có lựa chọn hoặc quyền nào bị thay đổi.", "Không thể dùng thông tin này", "Chọn thẻ khác", "Thử kết nối lại", "confirmed"]
    };
    const offlineVariants = {
      VERIFIED_LOCAL: ["Không có kết nối mạng", "Bạn chỉ có thể dùng những thẻ đã được kiểm tra và lưu an toàn trên thiết bị.", "Đang dùng dữ liệu đã lưu", "Chọn thẻ theo cách khác", "Thử kết nối lại", "idle"],
      LOCAL_DATA_MISSING: ["Thẻ này chưa có trên thiết bị", "Không có đủ thông tin đã được kiểm tra để dùng thẻ này khi không có mạng. Không có lựa chọn hoặc quyền nào thay đổi.", "Chưa thể dùng thẻ này", "Chọn thẻ theo cách khác", "Thử kết nối lại", "idle"]
    };
    const copy = {
      DEFAULT: ["Sẵn sàng quét thẻ", "Đưa mã trên thẻ vào khung khi bạn đã sẵn sàng.", "Sẵn sàng", "Bắt đầu quét", "Chọn thẻ theo cách khác", "idle"],
      LOADING: ["Đang nhận diện thẻ", "Hình ảnh chỉ được xử lý trong lúc nhận diện.", "Đang quét", "Dừng quét", "Chọn thẻ theo cách khác", "active"],
      SUCCESS: successVariants[variant] || successVariants.CARD_CONFIRMED,
      ERROR_RECOVERABLE: recoverableVariants[variant] || recoverableVariants.NOT_RECOGNIZED,
      ERROR_BLOCKING: blockingVariants[variant] || blockingVariants.EDITION_RECALLED,
      OFFLINE: offlineVariants[variant] || offlineVariants.VERIFIED_LOCAL,
      PERMISSION_REQUIRED: ["Cho phép dùng máy ảnh?", "Máy ảnh giúp đọc mã trên thẻ. Hình ảnh không được lưu hoặc gửi đi mặc định.", "Cần bạn cho phép", "Cho phép quét", "Chọn thẻ theo cách khác", "idle"],
      PERMISSION_DENIED: ["Chưa thể dùng máy ảnh", "Bạn vẫn có thể chọn thẻ theo cách khác. Không có hình ảnh nào được lưu.", "Máy ảnh chưa được phép", "Chọn thẻ theo cách khác", "Mở cài đặt", "idle"],
      SESSION_EXPIRED: ["Cần đăng nhập lại", "Máy ảnh đã được đóng và danh sách đã lưu an toàn vẫn được giữ.", "Đã đóng máy ảnh", "Đăng nhập lại", "Quay lại", "idle"],
      REDUCED_MOTION: ["Sẵn sàng quét thẻ", "Mọi phản hồi được hiển thị tĩnh để bạn dễ theo dõi.", "Chuyển động đã giảm", "Bắt đầu quét", "Chọn thẻ theo cách khác", "idle"],
      LARGE_TEXT: ["Sẵn sàng quét thẻ", "Đưa mã trên thẻ vào khung khi bạn đã sẵn sàng.", "Chữ lớn", "Bắt đầu quét", "Chọn thẻ theo cách khác", "idle"]
    }[state];
    if (!copy) return renderNotReady();
    const [title, description, pill, primary, secondary, mode] = copy;
    const tone = state === "ERROR_BLOCKING" ? "blocking" : state === "OFFLINE" ? "warning" : "";
    const body = `
      <section class="hero-copy">
        <span class="status-pill ${tone}">${pill}</span>
        <h1>${title}</h1>
        <p>${description}</p>
      </section>
      ${scanStage(mode)}
      ${state === "SUCCESS" ? confirmedCard : ""}
      ${actions(primary, secondary)}
    `;
    return familyShell("Quét thẻ", body, state === "LARGE_TEXT" ? "large-text" : state === "REDUCED_MOTION" ? "static-motion" : "");
  }

  function renderF029() {
    const catalogue = `
      <div class="card-grid">
        <article class="catalogue-card"><strong>Hạt giống</strong><span>Thiên nhiên</span><button type="button">Thêm thẻ</button></article>
        <article class="catalogue-card"><strong>Nước</strong><span>Khám phá</span><button type="button">Đã chọn</button></article>
        <article class="catalogue-card"><strong>Chờ lượt</strong><span>Cùng nhau</span><button type="button">Thêm thẻ</button></article>
      </div>`;
    const blockingVariants = {
      EDITION_RECALLED: ["Vui lòng dừng dùng thẻ này", "Thẻ thuộc phạm vi cần ngừng sử dụng. Danh sách và quyền của bạn chưa thay đổi.", "Cần dừng lại", notice("blocking", "!", "Không thể dùng thẻ này", "Hãy xem hướng dẫn dành cho người lớn và chọn thẻ khác."), "Chọn thẻ khác", "Xem hướng dẫn"],
      EDITION_RETIRED: ["Phiên bản thẻ này không còn được hỗ trợ", "Thẻ chưa thể dùng trong hoạt động hiện tại. Đây không phải thông báo thu hồi và quyền của bạn chưa thay đổi.", "Không thể thêm thẻ", notice("blocking", "!", "Chọn một thẻ khác", "Danh sách hiện tại vẫn được giữ nguyên."), "Chọn thẻ khác", "Quay lại"]
    };
    const data = {
      DEFAULT: ["Chọn thẻ theo cách khác", "Tìm và thêm những thẻ phù hợp với hoạt động này.", "Thư viện thẻ", catalogue, "Dùng các thẻ này", "Quay lại máy ảnh"],
      LOADING: ["Đang tải các thẻ có thể dùng", "Danh sách đã chọn của bạn vẫn được giữ.", "Đang kiểm tra", `<div class="loading-line" aria-label="Đang tải"><span></span></div>`, "", "Quay lại"],
      EMPTY: ["Chưa có thẻ phù hợp", "Hãy thử từ khóa khác hoặc bỏ bớt bộ lọc.", "Không tìm thấy", notice("warning", "⌕", "Không có kết quả", "Không có thẻ nào khớp với cách tìm hiện tại."), "Xóa từ khóa", "Quay lại"],
      SUCCESS: ["Đã thêm thẻ", "Nước đã được thêm vào danh sách. Không có ý nghĩa vị trí nào được suy ra và quyền sử dụng nội dung chưa thay đổi.", "Danh sách đã cập nhật", catalogue, "Dùng các thẻ này", "Chọn thêm"],
      ERROR_RECOVERABLE: ["Chưa thể cập nhật danh sách", "Danh sách hiện tại vẫn được giữ. Hãy tải lại rồi thử thêm thẻ.", "Có thể thử lại", notice("warning", "↻", "Danh sách vừa thay đổi", "Hãy tải bản mới trước khi tiếp tục."), "Tải lại", "Quay lại"],
      ERROR_BLOCKING: blockingVariants[variant] || blockingVariants.EDITION_RECALLED,
      OFFLINE: ["Không có kết nối mạng", "Chỉ những thẻ đã được kiểm tra và lưu an toàn mới xuất hiện.", "Đang dùng dữ liệu đã lưu", catalogue, "Dùng các thẻ này", "Thử kết nối lại"],
      SESSION_EXPIRED: ["Cần đăng nhập lại", "Danh sách đã lưu an toàn vẫn được giữ. Chưa có lựa chọn mới nào được gửi.", "Đã dừng cập nhật", notice("warning", "⌁", "Đăng nhập lại để tiếp tục", "Bạn có thể quay lại sau mà không mất danh sách đã lưu."), "Đăng nhập lại", "Quay lại"],
      READ_ONLY: ["Thẻ này chưa thể dùng ở đây", "Thông tin đã được kiểm tra nhưng hoạt động này chưa sẵn sàng. Danh sách và quyền của bạn không thay đổi.", "Chỉ có thể xem", notice("warning", "i", "Chọn một thẻ khác để tiếp tục", "Không có mua hàng hoặc thay đổi quyền nào trên màn hình này."), "Chọn thẻ khác", "Quay lại"],
      REDUCED_MOTION: ["Chọn thẻ theo cách khác", "Phản hồi được hiển thị tĩnh; cách chọn thẻ không thay đổi.", "Chuyển động đã giảm", catalogue, "Dùng các thẻ này", "Quay lại máy ảnh"],
      LARGE_TEXT: ["Chọn thẻ theo cách khác", "Tìm và thêm những thẻ phù hợp với hoạt động này.", "Chữ lớn", catalogue, "Dùng các thẻ này", "Quay lại máy ảnh"]
    }[state];
    if (!data) return renderNotReady();
    const [title, description, pill, content, primary, secondary] = data;
    const tone = state === "ERROR_BLOCKING" ? "blocking" : state === "OFFLINE" || state === "ERROR_RECOVERABLE" ? "warning" : "";
    const body = `
      <section class="hero-copy">
        <span class="status-pill ${tone}">${pill}</span>
        <h1>${title}</h1>
        <p>${description}</p>
      </section>
      <section class="content-card selection-panel">
        <label class="eyebrow" for="card-search">Tìm thẻ</label>
        <input id="card-search" class="search-box" type="search" placeholder="Tìm theo tên thẻ" />
        ${content}
        <h2>Các thẻ đã chọn</h2>
        ${selectedCards}
      </section>
      ${actions(primary, secondary)}
    `;
    return familyShell("Chọn thẻ", body, state === "LARGE_TEXT" ? "large-text" : state === "REDUCED_MOTION" ? "static-motion" : "");
  }

  function resultVariant() {
    if (variant === "CONTEXTUAL") {
      return {
        pill: "Đúng khi có đủ điều kiện",
        className: "contextual",
        title: "Hạt có thể nảy mầm",
        text: "Hạt có thể nảy mầm khi có đủ nước, không khí và nhiệt độ phù hợp.",
        primary: "Tiếp tục",
        secondary: "Đổi thẻ"
      };
    }
    if (variant === "IMAGINARY") {
      return {
        pill: "Câu chuyện tưởng tượng",
        className: "imaginary",
        title: "Hạt giống đi tìm mưa",
        text: "Đây là một câu chuyện tưởng tượng: hạt giống đội chiếc mũ nhỏ và đi tìm mưa.",
        primary: "Đổi thẻ",
        secondary: "Dừng lại"
      };
    }
    return {
      pill: "Điều có thật",
      className: "",
      title: "Hạt giống cần nước",
      text: "Nước là một trong những điều giúp hạt giống nảy mầm khi các điều kiện khác cũng phù hợp.",
      primary: "Tiếp tục",
      secondary: "Đổi thẻ"
    };
  }

  function renderF030() {
    const result = resultVariant();
    const recoverableVariants = {
      UNRESOLVED: ["Chưa có cách kết hợp đã được kiểm tra", "Các thẻ này chưa có quan hệ đã phát hành. Không có nội dung mới nào được tạo và không có gì bị đánh dấu sai.", "Chưa có kết quả", notice("warning", "?", "Hãy chọn thẻ khác hoặc dừng lại", "Không có hoạt động nào tự bắt đầu."), "Chọn thẻ khác", "Dừng lại"],
      CONTENT_NOT_AVAILABLE: ["Hoạt động này chưa sẵn sàng", "Ý nghĩa của các thẻ vẫn được giữ, nhưng chưa có hoạt động phù hợp đã được phát hành.", "Chưa có hoạt động", notice("warning", "i", "Kết quả vẫn được giữ nguyên", "Không có nội dung mới nào được tạo hoặc tự phát."), "Chọn thẻ khác", "Dừng lại"]
    };
    const blockingVariants = {
      SAFETY_BLOCKED: ["Cách kết hợp này chưa phù hợp để chơi", "Hãy chọn một cách chơi an toàn hơn. Thiết bị không thể bỏ qua hướng dẫn này.", "Cần chọn cách khác", notice("blocking", "!", "Chưa thể tiếp tục", "Không có hoạt động nào được bắt đầu và các thẻ của bạn không bị thay đổi."), "Chọn cách chơi khác", "Dừng lại"],
      VERSION_MISMATCH: ["Chưa thể kiểm tra kết quả an toàn", "Thông tin đã được kiểm tra trên thiết bị chưa khớp. Không có kết quả hoặc hoạt động nào được bắt đầu.", "Cần dữ liệu phù hợp", notice("blocking", "!", "Hãy thử kết nối lại", "Thiết bị không trộn dữ liệu từ những bản khác nhau."), "Thử kết nối lại", "Đổi thẻ"],
      PROVENANCE_INCOMPLETE: ["Chưa đủ thông tin để tin cậy kết quả", "Một phần bằng chứng cần thiết còn thiếu nên không có hoạt động nào được bắt đầu.", "Cần dừng lại", notice("blocking", "!", "Không dùng kết quả chưa được kiểm tra đủ", "Hãy đổi thẻ hoặc thử lại khi dữ liệu đã sẵn sàng."), "Đổi thẻ", "Dừng lại"]
    };
    const offlineVariants = {
      OFFLINE_DATA_MISSING: ["Không có đủ nội dung đã lưu", "Thiết bị chỉ dùng dữ liệu đã được kiểm tra trong cùng một bộ. Chưa có hoạt động nào tự bắt đầu.", "Chưa thể dùng khi không có mạng", notice("warning", "⌁", "Hãy chọn thẻ có sẵn trên thiết bị", "Bạn cũng có thể thử kết nối lại."), "Chọn thẻ khác", "Thử kết nối lại"],
      OFFLINE_RECALL_BLOCKED: ["Nội dung này cần dừng sử dụng", "Thiết bị đã nhận được hướng dẫn an toàn áp dụng cho nội dung này. Không có kết nối mạng cũng không thể bỏ qua.", "Cần dừng lại", notice("blocking", "!", "Chọn nội dung không bị ảnh hưởng", "Hãy hỏi người lớn nếu cần xem hướng dẫn."), "Chọn thẻ khác", "Dừng lại"]
    };
    const successDescription = variant === "IMAGINARY"
      ? "Đây là kết quả tưởng tượng chỉ để xem. Chưa có hoạt động nào bắt đầu và chưa có lựa chọn xác nhận nào được suy ra."
      : "Kết quả đã được kiểm tra. Hoạt động chỉ có thể chuyển sang bước tiếp theo khi bạn chủ động chọn.";
    const data = {
      DEFAULT: ["Các thẻ đã chọn", "Hãy xem lại trước khi tìm hoạt động phù hợp.", "Sẵn sàng", `${selectedCards}`, "Tìm hoạt động phù hợp", "Đổi thẻ"],
      LOADING: ["Đang tìm cách kết hợp phù hợp", "Hệ thống đang kiểm tra ý nghĩa và điều kiện an toàn trước.", "Đang kiểm tra", `<div class="result-stage content-card"><div class="result-copy"><div class="loading-line" aria-label="Đang tìm hoạt động"><span></span></div>${selectedCards}</div></div>`, "", "Dừng lại"],
      SUCCESS: [result.title, successDescription, result.pill, `<div class="result-stage content-card"><div class="result-copy"><span class="truth-pill ${result.className}">${result.pill}</span>${selectedCards}<blockquote>${result.text}</blockquote></div></div>`, result.primary, result.secondary],
      ERROR_RECOVERABLE: recoverableVariants[variant] || recoverableVariants.UNRESOLVED,
      ERROR_BLOCKING: blockingVariants[variant] || blockingVariants.SAFETY_BLOCKED,
      OFFLINE: offlineVariants[variant] || offlineVariants.OFFLINE_DATA_MISSING,
      SESSION_EXPIRED: ["Cần đăng nhập lại", "Kết quả đang xem không thay đổi và chưa có hoạt động nào bắt đầu.", "Đã dừng tiếp tục", notice("warning", "⌁", "Đăng nhập lại để tiếp tục", "Bạn có thể quay lại các thẻ đã chọn sau khi đăng nhập."), "Đăng nhập lại", "Dừng lại"],
      READ_ONLY: ["Kết quả có thể xem nhưng hoạt động chưa sẵn sàng", "Không có mua hàng hoặc thay đổi quyền nào trên màn hình này. Bạn có thể đổi thẻ hoặc dừng lại.", "Chỉ có thể xem", notice("warning", "i", "Chưa thể tiếp tục hoạt động", "Kết quả và các thẻ của bạn không thay đổi."), "Đổi thẻ", "Dừng lại"],
      REDUCED_MOTION: [result.title, variant === "IMAGINARY" ? successDescription : "Kết quả xuất hiện ngay, không dùng chuyển động trang trí.", result.pill, `<div class="result-stage content-card"><div class="result-copy"><span class="truth-pill ${result.className}">${result.pill}</span>${selectedCards}<blockquote>${result.text}</blockquote></div></div>`, result.primary, result.secondary],
      LARGE_TEXT: [result.title, successDescription, result.pill, `<div class="result-stage content-card"><div class="result-copy"><span class="truth-pill ${result.className}">${result.pill}</span>${selectedCards}<blockquote>${result.text}</blockquote></div></div>`, result.primary, result.secondary]
    }[state];
    if (!data) return renderNotReady();
    const [title, description, pill, content, primary, secondary] = data;
    const tone = state === "ERROR_BLOCKING" ? "blocking" : state === "OFFLINE" || state === "ERROR_RECOVERABLE" ? "warning" : "";
    const body = `
      <section class="hero-copy">
        <span class="status-pill ${tone}">${pill}</span>
        <h1>${title}</h1>
        <p>${description}</p>
      </section>
      ${content}
      ${actions(primary, secondary)}
    `;
    return familyShell("Kết quả kết hợp", body, state === "LARGE_TEXT" ? "large-text" : state === "REDUCED_MOTION" ? "static-motion" : "");
  }

  function operatorSidebar() {
    return `
      <aside class="operator-sidebar">
        <img class="operator-brand" src="../../design/brand/active-playbook-lockup-horizontal.png" alt="Active Playbook" />
        <nav class="operator-nav" aria-label="Điều hướng dành cho người vận hành">
          <a href="#">Công việc của tôi</a>
          <a class="current" aria-current="page" href="#">Quan hệ tri thức</a>
          <a href="#">Bản phát hành</a>
          <a href="#">An toàn và sự cố</a>
          <a href="#">Lịch sử thay đổi</a>
        </nav>
      </aside>`;
  }

  function operatorEditor(readonly) {
    return `
      <section class="content-card operator-panel">
        <div class="operator-tabs" aria-label="Các phần của bản nháp">
          <button class="active" type="button">Quan hệ</button>
          <button type="button">Nguồn kiểm chứng</button>
          <button type="button">Điều kiện an toàn</button>
          <button type="button">Độ tuổi và cách chơi</button>
        </div>
        <h2>Quan hệ đang xem</h2>
        <div class="field-grid">
          <div class="field"><label for="subject">Đối tượng đầu tiên</label><input id="subject" value="Hạt giống" ${readonly ? "readonly" : ""} /></div>
          <div class="field"><label for="predicate">Mối liên hệ</label><input id="predicate" value="cần" ${readonly ? "readonly" : ""} /></div>
          <div class="field"><label for="object">Đối tượng thứ hai</label><input id="object" value="Nước" ${readonly ? "readonly" : ""} /></div>
        </div>
      </section>`;
  }

  function renderO008() {
    const views = {
      DEFAULT: {
        pill: "Bản nháp số 7",
        title: "Biên tập quan hệ",
        desc: "Chỉnh sửa bản nháp, kiểm tra nguồn và điều kiện an toàn trước khi gửi người có thẩm quyền xem xét.",
        main: operatorEditor(false),
        side: `<section class="content-card operator-panel"><h2>Việc cần hoàn tất</h2><ul class="evidence-list"><li><span>Nguồn kiểm chứng</span><strong>Đã có</strong></li><li><span>Điều kiện an toàn</span><strong>Cần xem lại</strong></li><li><span>Bộ kiểm tra chuẩn</span><strong>Chưa chạy</strong></li></ul></section>`,
        primary: "Kiểm tra quan hệ",
        secondary: "Lưu bản nháp"
      },
      LOADING: {
        pill: "Đang kiểm tra",
        title: "Đang chạy bộ kiểm tra chuẩn",
        desc: "Kết quả chỉ là bằng chứng cho bản nháp đang xem. Bản đang dùng không thay đổi.",
        main: `<section class="content-card operator-panel"><h2>Tiến độ kiểm tra</h2><div class="loading-line" aria-label="Đang kiểm tra"><span></span></div><ul class="evidence-list"><li><span>Ý nghĩa</span><strong>Đã kiểm tra</strong></li><li><span>Điều kiện an toàn</span><strong>Đang kiểm tra</strong></li><li><span>Độ tuổi và cách chơi</span><small>Đang chờ</small></li></ul></section>`,
        side: operatorEditor(true),
        primary: "",
        secondary: "Quay lại bản nháp"
      },
      EMPTY: {
        pill: "Không có việc phù hợp",
        title: "Chưa có tổ hợp nào cần xem",
        desc: "Không có công việc được giao khớp với cách lọc hiện tại.",
        main: `<section class="content-card operator-panel"><h2>Danh sách trống</h2><p>Hãy bỏ bớt điều kiện tìm kiếm hoặc quay lại công việc của bạn.</p></section>`,
        side: `<section class="content-card operator-panel"><h2>Dữ liệu được bảo vệ</h2><p>Danh sách này không hiển thị thông tin trẻ em hoặc gia đình.</p></section>`,
        primary: "Xóa điều kiện tìm",
        secondary: "Quay lại"
      },
      SUCCESS: {
        pill: "Kiểm tra đã hoàn tất",
        title: "Bản nháp đạt bộ kiểm tra hiện tại",
        desc: "Kết quả này không phải phê duyệt. Bản đang dùng và đợt thu hồi không thay đổi.",
        main: `<section class="content-card operator-panel"><h2>Kết quả</h2><ul class="evidence-list"><li><span>Ý nghĩa và nguồn</span><strong>Đạt</strong></li><li><span>Điều kiện an toàn</span><strong>Đạt</strong></li><li><span>Kết quả lặp lại</span><strong>Khớp</strong></li></ul></section>`,
        side: operatorEditor(false),
        primary: "Gửi người có thẩm quyền xem xét",
        secondary: "Xem chi tiết"
      },
      ERROR_RECOVERABLE: {
        pill: "Có bản mới hơn",
        title: "Bản nháp đã được cập nhật ở nơi khác",
        desc: "Không có nội dung nào bị ghi đè. Hãy tải bản mới rồi xem lại thay đổi của bạn.",
        main: `<section class="content-card operator-panel"><h2>So sánh thay đổi</h2><ul class="diff-list"><li><span>Điều kiện an toàn</span><small>Đã được cập nhật</small></li><li><span>Nguồn kiểm chứng</span><small>Không thay đổi</small></li></ul></section>`,
        side: operatorEditor(true),
        primary: "Tải bản mới",
        secondary: "Quay lại"
      },
      ERROR_BLOCKING: {
        pill: "Chưa đủ thông tin",
        title: "Chưa thể kết luận ảnh hưởng",
        desc: "Một số nội dung liên quan chưa được kiểm tra đầy đủ. Không có thay đổi nào với đợt thu hồi hoặc bản đang dùng.",
        main: `<section class="content-card operator-panel"><h2>Ảnh hưởng cần làm rõ</h2><ul class="evidence-list"><li><span>Quan hệ đã phát hành</span><strong>Bị ảnh hưởng</strong></li><li><span>Nội dung đã lưu trên thiết bị</span><strong>Chưa rõ</strong></li><li><span>Bộ kiểm tra chuẩn</span><strong>Cần chạy lại</strong></li></ul></section>`,
        side: `<section class="content-card operator-panel"><h2>Bước tiếp theo</h2><p>Chuyển bằng chứng cho nhóm an toàn. Màn hình này không thể thay đổi đợt thu hồi.</p></section>`,
        primary: "Chuyển cho nhóm an toàn",
        secondary: "Đóng"
      },
      OFFLINE: {
        pill: "Không có kết nối mạng",
        title: "Chưa thể tải dữ liệu mới nhất",
        desc: "Bản nháp, bản đang dùng và các quyết định an toàn không thay đổi.",
        main: `<section class="content-card operator-panel"><h2>Chưa thể tiếp tục</h2><p>Việc lưu, kiểm tra và gửi xem xét cần kết nối an toàn.</p></section>`,
        side: operatorEditor(true),
        primary: "Thử kết nối lại",
        secondary: "Quay lại"
      },
      PERMISSION_DENIED: {
        pill: "Chỉ có thể xem",
        title: "Bạn không có quyền thay đổi bản này",
        desc: "Không có nội dung nào được sửa. Bạn có thể quay lại công việc đã được giao.",
        main: operatorEditor(true),
        side: `<section class="content-card operator-panel"><h2>Quyền truy cập</h2><p>Nếu cần thay đổi, hãy yêu cầu người quản lý công việc cấp quyền phù hợp.</p></section>`,
        primary: "Quay lại",
        secondary: ""
      },
      SESSION_EXPIRED: {
        pill: "Cần đăng nhập lại",
        title: "Thời gian đăng nhập đã kết thúc",
        desc: "Thay đổi chưa lưu không được gửi đi. Bản đã lưu và bản đang dùng không thay đổi.",
        main: `<section class="content-card operator-panel"><h2>Tiếp tục an toàn</h2><p>Đăng nhập lại rồi tải bản mới nhất trước khi chỉnh sửa.</p></section>`,
        side: operatorEditor(true),
        primary: "Đăng nhập lại",
        secondary: "Đóng"
      },
      READ_ONLY: {
        pill: "Bản đang dùng",
        title: "So sánh hai bản",
        desc: "Đây là phần chỉ xem. So sánh không thể chọn bản phát hành hoặc thay đổi nội dung đang dùng.",
        main: `<section class="content-card operator-panel"><h2>Điểm khác nhau</h2><ul class="diff-list"><li><span>Lời giải thích</span><strong>Đã thay đổi</strong></li><li><span>Điều kiện an toàn</span><strong>Không đổi</strong></li><li><span>Độ tuổi phù hợp</span><strong>Chưa đủ thông tin</strong></li></ul></section>`,
        side: operatorEditor(true),
        primary: "Tạo bản nháp mới",
        secondary: "Quay lại"
      },
      CONFIRMATION: {
        pill: "Xác nhận gửi xem xét",
        title: "Gửi bản nháp cho người có thẩm quyền?",
        desc: "Bản nháp sẽ được khóa để xem xét. Việc này không phê duyệt hoặc đưa nội dung vào sử dụng.",
        main: operatorEditor(true),
        side: `<section class="content-card operator-panel"><h2>Sau khi gửi</h2><p>Người có thẩm quyền sẽ xem nguồn, điều kiện an toàn và kết quả kiểm tra.</p></section>`,
        primary: "Gửi xem xét",
        secondary: "Tiếp tục chỉnh sửa"
      },
      REDUCED_MOTION: null,
      LARGE_TEXT: null
    };
    if (state === "REDUCED_MOTION") views.REDUCED_MOTION = {...views.DEFAULT, pill: "Chuyển động đã giảm", desc: "Các bảng và phần so sánh thay đổi ngay, không dùng chuyển động trang trí."};
    if (state === "LARGE_TEXT") views.LARGE_TEXT = {...views.DEFAULT, pill: "Chữ lớn"};
    const view = views[state];
    if (!view) return renderNotReady();
    const tone = state === "ERROR_BLOCKING" ? "blocking" : state === "OFFLINE" || state === "ERROR_RECOVERABLE" ? "warning" : "";
    return `
      <div class="operator-shell ${state === "LARGE_TEXT" ? "large-text" : state === "REDUCED_MOTION" ? "static-motion" : ""}">
        ${operatorSidebar()}
        <div class="operator-workspace">
          <header class="operator-header"><strong>Không gian biên tập</strong><button class="quiet-button" type="button">Trợ giúp</button></header>
          <main id="main" class="operator-main" tabindex="-1">
            <section class="operator-title">
              <div><span class="status-pill ${tone}">${view.pill}</span><h1>${view.title}</h1><p>${view.desc}</p></div>
            </section>
            <div class="operator-grid">${view.main}${view.side}</div>
            <div class="operator-actions">${view.primary ? `<button class="primary" type="button">${view.primary}</button>` : ""}${view.secondary ? `<button class="secondary" type="button">${view.secondary}</button>` : ""}</div>
          </main>
        </div>
      </div>`;
  }

  function renderNotReady() {
    document.body.setAttribute("data-visual-review-ready", "false");
    document.body.setAttribute("data-user-language-gate", "failed");
    return `<main id="main"><p class="user-copy-blocked">Nội dung này chưa sẵn sàng để xem.</p></main>`;
  }

  if (!["F-028", "F-029", "F-030", "O-008"].includes(screen) || blocked.has(`${screen}:${state}`) || notApplicable[screen]?.has(state)) {
    app.innerHTML = renderNotReady();
    return;
  }

  const renderers = {"F-028": renderF028, "F-029": renderF029, "F-030": renderF030, "O-008": renderO008};
  app.innerHTML = renderers[screen]();

  const visibleAndAccessible = [
    document.body.innerText,
    ...Array.from(document.querySelectorAll("[aria-label]")).map(node => node.getAttribute("aria-label") || ""),
    ...Array.from(document.querySelectorAll("[alt]")).map(node => node.getAttribute("alt") || ""),
    ...Array.from(document.querySelectorAll("[placeholder]")).map(node => node.getAttribute("placeholder") || "")
  ].join("\n");
  const forbidden = [
    /\bScreen ID\b/i,
    /\bbackend\b/i,
    /\bfrontend\b/i,
    /\bAPI\b/,
    /\bpayload\b/i,
    /\btelemetry\b/i,
    /\bsession\b/i,
    /\brecovery\b/i,
    /\bfallback\b/i,
    /\bfixture\b/i,
    /\btoken\b/i,
    /\bregistry\b/i,
    /\bpolicy\b/i,
    /\bstate\b/i,
    /\brole\b/i,
    /\bODG?-\d+/i,
    /\bBR-[A-Z0-9-]+/i,
    /\bEVT-[A-Z0-9-]+/i,
    /\[OWNER DECISION REQUIRED\]/i
  ];
  const languagePassed = !forbidden.some(pattern => pattern.test(visibleAndAccessible));
  document.body.setAttribute("data-user-language-gate", languagePassed ? "passed" : "failed");
  if (!languagePassed) {
    document.body.setAttribute("data-visual-review-ready", "false");
    return;
  }
  document.body.setAttribute("data-visual-review-ready", "true");
  const imageChecks = Array.from(document.images).map(image =>
    image.decode().then(() => image.naturalWidth > 0)
  );
  Promise.all(imageChecks)
    .then(results => {
      document.body.setAttribute("data-brand-assets-ready", results.every(Boolean) ? "passed" : "failed");
    })
    .catch(() => {
      document.body.setAttribute("data-brand-assets-ready", "failed");
    });
})();
