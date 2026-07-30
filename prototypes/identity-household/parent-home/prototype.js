(() => {
  const params = new URLSearchParams(window.location.search);
  const state = params.get("state") || "DEFAULT";
  const captureWidth = Number.parseInt(params.get("captureWidth") || "", 10);
  const requestedScale = Number.parseFloat(params.get("textScale") || "");
  const textScale = Number.isFinite(requestedScale)
    ? Math.min(Math.max(requestedScale, 1), 2)
    : state === "LARGE_TEXT"
      ? 1.3
      : 1;

  document.documentElement.style.setProperty("--text-scale", String(textScale));
  if (Number.isFinite(captureWidth) && captureWidth >= 320 && captureWidth <= 1600) {
    document.body.classList.add("capture");
    document.documentElement.style.setProperty("--capture-width", `${captureWidth}px`);
  }

  const icon = (name) => {
    const paths = {
      family: '<path d="M5 20v-1.5A4.5 4.5 0 0 1 9.5 14h1A4.5 4.5 0 0 1 15 18.5V20"/><circle cx="10" cy="7.5" r="3.5"/><path d="M15.5 11a3 3 0 0 0 0-5.7M18 20v-1.5a4 4 0 0 0-2.5-3.7"/>',
      shield: '<path d="M12 3 4.8 6v5.2c0 4.7 2.8 7.9 7.2 9.8 4.4-1.9 7.2-5.1 7.2-9.8V6L12 3Z"/><path d="m9 12 2 2 4-4"/>',
      settings: '<circle cx="12" cy="12" r="3.2"/><path d="M19 12a7 7 0 0 0-.1-1l2-1.6-2-3.4-2.5 1A7 7 0 0 0 14.7 6L14.3 3h-4.1L9.8 6A7 7 0 0 0 8 7L5.5 6 3.4 9.4 5.5 11a7 7 0 0 0 0 2l-2.1 1.6L5.5 18 8 17a7 7 0 0 0 1.8 1l.4 3h4.1l.4-3a7 7 0 0 0 1.8-1l2.5 1 2-3.4-2.1-1.6a7 7 0 0 0 .1-1Z"/>',
      wifi: '<path d="M4 9.5a12 12 0 0 1 16 0M7 13a7.5 7.5 0 0 1 10 0M10 16.5a3 3 0 0 1 4 0"/><circle cx="12" cy="20" r=".8" fill="currentColor" stroke="none"/>',
      lock: '<rect x="5" y="10" width="14" height="11" rx="3"/><path d="M8.5 10V7.5a3.5 3.5 0 0 1 7 0V10M12 14v3"/>',
      account: '<circle cx="12" cy="8" r="4"/><path d="M4.5 21a7.5 7.5 0 0 1 15 0"/>',
      spark: '<path d="M12 3v18M3 12h18M6.5 6.5l11 11M17.5 6.5l-11 11"/>',
    };
    return `<svg viewBox="0 0 24 24" aria-hidden="true">${paths[name] || paths.spark}</svg>`;
  };

  const header = () => `
    <header class="parent-header">
      <div class="header-rail">
        <img class="brand-lockup" src="../../../design/brand/active-playbook-lockup-horizontal.png" alt="Active Playbook">
        <a class="header-help" href="#" aria-label="Mở trợ giúp">Trợ giúp</a>
      </div>
    </header>`;

  const intro = (title = "Khu vực phụ huynh", copy = "Quản lý gia đình, hồ sơ của bé, thiết bị và cách ứng dụng hoạt động.") => `
    <section class="intro">
      <p class="overline">DÀNH CHO NGƯỜI LỚN</p>
      <h1>${title}</h1>
      <p class="intro-copy">${copy}</p>
    </section>`;

  const statusBanner = (tone, symbol, title, copy) => `
    <aside class="status-banner ${tone}" aria-live="polite">
      <span class="status-symbol" aria-hidden="true">${symbol}</span>
      <span class="status-copy"><strong>${title}</strong><span>${copy}</span></span>
    </aside>`;

  const navCard = (kind, title, links) => `
    <section class="nav-card">
      <div class="nav-heading">
        <span class="nav-icon ${kind}">${icon(kind === "security" ? "shield" : kind === "settings" ? "settings" : "family")}</span>
        <h2>${title}</h2>
      </div>
      <nav class="nav-list" aria-label="${title}">
        ${links.map((label) => `<a class="nav-link" href="#"><span>${label}</span><span class="arrow" aria-hidden="true">›</span></a>`).join("")}
      </nav>
    </section>`;

  const management = ({ readOnly = false } = {}) => `
    <section class="management-area">
      <h2 class="management-title">${readOnly ? "Những mục bạn có thể dùng" : "Quản lý"}</h2>
      <div class="nav-grid">
        ${readOnly ? "" : navCard("family", "Gia đình", ["Thành viên và lời mời", "Thêm hồ sơ cho bé"])}
        ${navCard("security", "Bảo mật và thiết bị", ["Thiết bị đang dùng tài khoản", "Cách đăng nhập", "Thiết bị dùng chung"])}
        ${navCard("settings", "Cài đặt và dữ liệu", ["Hiển thị và thông báo", "Dữ liệu của bạn"])}
      </div>
    </section>`;

  const familyCard = ({ newFamily = false, readOnly = false } = {}) => `
    <section class="family-card">
      <p class="card-label">${newFamily ? "BƯỚC TIẾP THEO" : readOnly ? "HỒ SƠ ĐƯỢC CHIA SẺ" : "GIA ĐÌNH CỦA BẠN"}</p>
      <h2>${newFamily ? "Thêm hồ sơ đầu tiên cho bé" : readOnly ? "Hồ sơ bạn được xem" : "Mọi người và hồ sơ của bé"}</h2>
      ${newFamily ? `
        <p class="state-copy">Không gian gia đình đã sẵn sàng. Hồ sơ của bé chỉ cần thông tin tối thiểu.</p>
      ` : `
        <ul class="family-summary" aria-label="Tóm tắt gia đình">
          ${readOnly ? "" : "<li>2 người lớn</li>"}
          <li>1 hồ sơ của bé</li>
          ${readOnly ? "" : "<li>1 lời mời đang chờ</li>"}
        </ul>
        <a class="child-profile" href="#" aria-label="Mở hồ sơ của Bé Mây">
          <span class="profile-avatar" aria-hidden="true">M</span>
          <span class="profile-copy"><strong>Bé Mây</strong><span>5–7 tuổi · Tiếng Việt</span></span>
          <span class="profile-arrow" aria-hidden="true">›</span>
        </a>
      `}
      <a class="primary-action" href="#">${newFamily ? "Tạo hồ sơ cho bé" : "Xem hồ sơ của bé"}</a>
      ${newFamily ? '<a class="secondary-action" href="#">Mời thêm người lớn</a>' : readOnly ? "" : '<a class="secondary-action" href="#">Quản lý thành viên</a>'}
    </section>`;

  const trustFootnote = () => `
    <p class="trust-footnote">
      ${icon("lock")}
      <span>Các chức năng này dành cho người lớn. Bé không cần tài khoản riêng.</span>
    </p>`;

  const stableDashboard = ({ banner = "", newFamily = false, readOnly = false } = {}) => `
    ${intro()}
    ${banner}
    <div class="dashboard-grid">
      ${familyCard({ newFamily, readOnly })}
      ${management({ readOnly })}
    </div>
    ${trustFootnote()}`;

  const stateCard = ({ tone = "", iconName = "spark", title, copy, primary, secondary = "Trợ giúp" }) => `
    ${intro(title, copy)}
    <section class="state-card">
      <span class="state-illustration ${tone}" aria-hidden="true">${icon(iconName)}</span>
      <h2>${title}</h2>
      <p class="state-copy">${copy}</p>
      <div class="state-actions">
        <a class="primary-action" href="#">${primary}</a>
        <a class="secondary-action" href="#">${secondary}</a>
      </div>
    </section>`;

  const loading = () => `
    <section class="intro" aria-label="Đang tải khu vực phụ huynh">
      <div class="skeleton skeleton-kicker"></div>
      <div class="skeleton skeleton-title"></div>
      <div class="skeleton skeleton-copy"></div>
    </section>
    <div class="dashboard-grid" aria-hidden="true">
      <section class="family-card skeleton-card">
        <div class="skeleton skeleton-kicker"></div>
        <div class="skeleton skeleton-line"></div>
        <div class="skeleton skeleton-line short"></div>
        <div class="skeleton skeleton-block"></div>
        <div class="skeleton skeleton-button"></div>
      </section>
      <section class="management-area">
        <div class="skeleton skeleton-line short"></div>
        <div class="nav-grid">
          <div class="nav-card skeleton-card"><div class="skeleton skeleton-line"></div><div class="skeleton skeleton-block"></div></div>
          <div class="nav-card skeleton-card"><div class="skeleton skeleton-line"></div><div class="skeleton skeleton-block"></div></div>
        </div>
      </section>
    </div>
    <p class="trust-footnote">Đang tải thông tin được phép xem.</p>`;

  const empty = () => `
    ${intro("Tạo không gian cho gia đình", "Bắt đầu với thông tin tối thiểu. Bạn có thể thêm người lớn và hồ sơ của bé sau.")}
    <section class="empty-card">
      <span class="state-illustration" aria-hidden="true">${icon("family")}</span>
      <h2>Gia đình của bạn chưa được thiết lập</h2>
      <p class="state-copy">Chưa có thành viên hoặc hồ sơ nào được thêm.</p>
      <ul class="empty-benefits">
        <li><span>1</span><span>Tạo một không gian gia đình do bạn quản lý.</span></li>
        <li><span>2</span><span>Chỉ thêm thông tin tối thiểu cho hồ sơ của bé.</span></li>
      </ul>
      <div class="state-actions">
        <a class="primary-action" href="#">Tạo không gian gia đình</a>
        <a class="secondary-action" href="#">Tìm hiểu dữ liệu được dùng</a>
      </div>
    </section>`;

  const renderByState = {
    DEFAULT: () => stableDashboard(),
    LOADING: loading,
    EMPTY: empty,
    SUCCESS: () => stableDashboard({
      banner: statusBanner("success", "✓", "Không gian gia đình đã sẵn sàng", "Chưa có hồ sơ của bé hoặc lời mời nào được thêm."),
      newFamily: true,
    }),
    ERROR_RECOVERABLE: () => stateCard({
      tone: "warning",
      iconName: "wifi",
      title: "Chưa tải đủ thông tin",
      copy: "Kết nối vừa bị gián đoạn. Không có thay đổi nào được thực hiện.",
      primary: "Thử lại",
      secondary: "Quay lại",
    }),
    ERROR_BLOCKING: () => stateCard({
      tone: "blocking",
      iconName: "lock",
      title: "Chưa thể mở khu vực phụ huynh",
      copy: "Ứng dụng chưa thể xác nhận thông tin cần thiết. Không có dữ liệu gia đình nào bị thay đổi.",
      primary: "Quay lại",
      secondary: "Tôi cần trợ giúp",
    }),
    OFFLINE: () => stateCard({
      tone: "warning",
      iconName: "wifi",
      title: "Không có kết nối mạng",
      copy: "Hãy kết nối lại để xem thông tin mới nhất hoặc thực hiện thay đổi.",
      primary: "Thử kết nối lại",
      secondary: "Xem cài đặt",
    }),
    PERMISSION_DENIED: () => stateCard({
      tone: "blocking",
      iconName: "shield",
      title: "Bạn không còn quyền xem gia đình này",
      copy: "Hồ sơ và thành viên không bị thay đổi. Hãy quay lại hoặc nhờ người quản lý gia đình hỗ trợ.",
      primary: "Quay lại",
      secondary: "Tôi cần trợ giúp",
    }),
    SESSION_EXPIRED: () => stateCard({
      tone: "blocking",
      iconName: "account",
      title: "Bạn cần đăng nhập lại",
      copy: "Đăng nhập lại để tiếp tục. Không có thay đổi nào được thực hiện.",
      primary: "Đăng nhập lại",
      secondary: "Để sau",
    }),
    READ_ONLY: () => stableDashboard({
      banner: statusBanner("denied", "i", "Bạn đang xem thông tin được chia sẻ", "Chỉ những hồ sơ được người quản lý gia đình cho phép mới xuất hiện ở đây."),
      readOnly: true,
    }),
    REDUCED_MOTION: () => stableDashboard(),
    LARGE_TEXT: () => stableDashboard(),
  };

  const root = document.querySelector("#app");
  const renderer = renderByState[state];

  if (!renderer) {
    root.innerHTML = `
      <article class="parent-home">
        ${header()}
        <div class="main-rail">
          ${stateCard({
            tone: "blocking",
            iconName: "lock",
            title: "Bản thiết kế này chưa sẵn sàng để xem",
            copy: "Hãy quay lại màn hình review để chọn một nội dung đã hoàn tất.",
            primary: "Quay lại",
          })}
        </div>
      </article>`;
    document.documentElement.dataset.visualReviewReady = "false";
    return;
  }

  root.innerHTML = `
    <article class="parent-home ${state === "REDUCED_MOTION" ? "reduced-motion" : ""} ${state === "LARGE_TEXT" ? "large-text" : ""}">
      <span class="ambient ambient-one" aria-hidden="true"></span>
      <span class="ambient ambient-two" aria-hidden="true"></span>
      ${header()}
      <div class="main-rail">${renderer()}</div>
    </article>`;

  const auditLayout = () => {
    const doc = document.documentElement;
    const body = document.body;
    const noHorizontalOverflow = doc.scrollWidth <= window.innerWidth + 1 && body.scrollWidth <= window.innerWidth + 1;
    const cornerPoints = [
      [1, 1],
      [Math.max(1, window.innerWidth - 2), 1],
      [1, Math.max(1, window.innerHeight - 2)],
      [Math.max(1, window.innerWidth - 2), Math.max(1, window.innerHeight - 2)],
    ];
    const cornersCovered = cornerPoints.every(([x, y]) => document.elementFromPoint(x, y));
    const width = Math.round(document.querySelector(".parent-home").getBoundingClientRect().width);
    doc.dataset.viewportWidth = String(width);
    doc.dataset.widthClass = width < 600 ? "compact" : width < 840 ? "medium" : width < 1200 ? "expanded" : "large";
    doc.dataset.layoutAudit = noHorizontalOverflow && cornersCovered ? "passed" : "failed";
    doc.dataset.visualReviewReady = "true";
  };

  requestAnimationFrame(() => requestAnimationFrame(auditLayout));
})();
