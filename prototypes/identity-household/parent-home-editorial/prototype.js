const links = [
  {
    title: "Gia đình",
    detail: "Thành viên, lời mời và hồ sơ của bé",
    icon: "G",
    label: "Mở phần quản lý gia đình",
  },
  {
    title: "Thiết bị & đăng nhập",
    detail: "Thiết bị đã dùng và cách bảo vệ tài khoản",
    icon: "B",
    label: "Mở phần thiết bị và đăng nhập",
  },
  {
    title: "Cài đặt",
    detail: "Hiển thị, thông báo và sử dụng dữ liệu",
    icon: "C",
    label: "Mở phần cài đặt",
  },
];

const app = document.querySelector("#app");

app.innerHTML = `
  <div class="parent-home">
    <div class="shell">
      <header class="topbar">
        <a class="brand" href="#" aria-label="Trang chính Active Playbook">
          <img
            src="../../../design/brand/active-playbook-lockup-horizontal.png"
            alt="Active Playbook"
          >
        </a>
        <a class="help" href="#" aria-label="Mở trợ giúp">
          <span class="help-mark" aria-hidden="true">?</span>
          <span>Trợ giúp</span>
        </a>
      </header>

      <div class="layout">
        <section class="story" aria-labelledby="page-title">
          <p class="eyebrow">Không gian gia đình</p>
          <h1 id="page-title">Cùng bé bắt đầu thật nhẹ nhàng.</h1>
          <p class="lede">
            Hồ sơ, người chăm sóc và thiết bị được sắp xếp ở một nơi.
          </p>

          <article class="child-feature" aria-labelledby="child-name">
            <div class="portrait-stage" aria-hidden="true">
              <span class="orbit"></span>
              <span class="orbit second"></span>
              <span class="portrait">M</span>
              <span class="spark"></span>
            </div>
            <div class="feature-copy">
              <p class="profile-label">Hồ sơ của bé</p>
              <h2 class="child-name" id="child-name">Bé Mây</h2>
              <p class="child-meta">5–7 tuổi · Tiếng Việt</p>
              <a class="primary-action" href="#">Xem hồ sơ của bé</a>
            </div>
          </article>

          <div class="care-line" aria-label="Những người cùng chăm sóc">
            <div class="faces" aria-hidden="true">
              <span class="face">B</span>
              <span class="face">A</span>
              <span class="face pending">+</span>
            </div>
            <div class="care-copy">
              <strong>2 người lớn cùng chăm sóc</strong>
              <span>1 lời mời đang chờ phản hồi</span>
            </div>
          </div>
        </section>

        <aside class="manage-pane" aria-labelledby="manage-title">
          <div class="pane-heading">
            <p>Dành cho người lớn</p>
            <h2 id="manage-title">Bạn muốn quản lý gì?</h2>
          </div>
          <ul class="manage-list">
            ${links.map((item) => `
              <li class="manage-item">
                <a class="manage-link" href="#" aria-label="${item.label}">
                  <span class="item-icon" aria-hidden="true">${item.icon}</span>
                  <span class="item-copy">
                    <strong>${item.title}</strong>
                    <span>${item.detail}</span>
                  </span>
                  <span class="chevron" aria-hidden="true">›</span>
                </a>
              </li>
            `).join("")}
          </ul>
          <p class="privacy-note">
            Bé dùng hồ sơ phụ thuộc và không cần tài khoản đăng nhập riêng.
          </p>
        </aside>
      </div>
    </div>
  </div>
`;

document.fonts.ready.then(() => {
  document.documentElement.dataset.visualReviewReady = "true";
  document.documentElement.dataset.widthClass =
    innerWidth < 600 ? "compact" :
    innerWidth < 840 ? "medium" :
    innerWidth < 1200 ? "expanded" : "large";
});
