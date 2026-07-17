/* Dedicated deterministic renderer for F-010. No network or production data. */
(() => {
  const ageOptions = [
    ['0_5_MONTHS', '0–5 tháng'],
    ['6_11_MONTHS', '6–11 tháng'],
    ['12_17_MONTHS', '12–17 tháng'],
    ['18_23_MONTHS', '18–23 tháng'],
    ['24_35_MONTHS', '24–35 tháng'],
    ['36_47_MONTHS', '36–47 tháng'],
    ['48_59_MONTHS', '48–59 tháng']
  ];

  const languages = [
    ['VI', 'Tiếng Việt', 'Nội dung bằng tiếng Việt'],
    ['BRIDGE_VI_EN', 'Việt + Anh', 'Tiếng Việt dẫn dắt, thêm tiếng Anh'],
    ['EN', 'Tiếng Anh', 'Nội dung bằng tiếng Anh']
  ];

  const base = {
    overline: 'CHỈ ĐIỀU CẦN THIẾT',
    title: 'Tạo hồ sơ cho bé',
    copy: 'Chọn nhóm tuổi và ngôn ngữ để nội dung được trình bày phù hợp. Tên gọi ở nhà là tùy chọn.',
    nickname: '', age: '', language: '', primary: 'Tạo hồ sơ', secondary: 'Để sau',
    footnote: 'Bé không có tài khoản đăng nhập riêng.', mode: 'form', tone: 'neutral', symbol: 'i',
    noticeTitle: 'Chưa có thông tin nào được lưu',
    noticeCopy: 'Bạn có thể để sau và quay lại khi thuận tiện.', disabled: true
  };

  const config = {
    DEFAULT: base,
    LOADING: {
      ...base, overline: 'ĐANG TẠO HỒ SƠ', title: 'Đang lưu thông tin cho bé',
      copy: 'Thông tin đang được gửi. Bạn có thể chờ trong giây lát.',
      nickname: 'Mây', age: '36_47_MONTHS', language: 'VI', tone: 'loading', symbol: '',
      noticeTitle: 'Đang tạo hồ sơ', noticeCopy: 'Hồ sơ chỉ xuất hiện sau khi việc lưu hoàn tất.',
      primary: 'Đang tạo hồ sơ…', secondary: 'Quay lại sau', disabled: true, busy: true, locked: true
    },
    SUCCESS: {
      ...base, overline: 'HỒ SƠ ĐÃ SẴN SÀNG', title: 'Đã tạo hồ sơ cho Mây',
      copy: 'Nhóm tuổi và ngôn ngữ đã được lưu để trình bày nội dung phù hợp.',
      nickname: 'Mây', age: '36_47_MONTHS', language: 'VI', tone: 'success', symbol: '✓',
      mode: 'summary', disabled: false, noticeTitle: 'Hồ sơ đã được tạo',
      noticeCopy: 'Không có tài khoản đăng nhập riêng nào được tạo cho bé.',
      primary: 'Tiếp tục', secondary: 'Về không gian gia đình',
      footnote: 'Bạn có thể xem lại hồ sơ trong phần gia đình.'
    },
    ERROR_RECOVERABLE: {
      ...base, overline: 'CẦN THÊM THÔNG TIN', title: 'Chọn nhóm tuổi và ngôn ngữ',
      copy: 'Hai lựa chọn này giúp trình bày nội dung phù hợp. Tên gọi ở nhà vẫn không bắt buộc.',
      nickname: 'Mây', tone: 'warning', symbol: '!', validation: true,
      noticeTitle: 'Hồ sơ chưa được tạo', noticeCopy: 'Chọn hai mục còn thiếu rồi thử lại.',
      primary: 'Tạo hồ sơ', secondary: 'Để sau', disabled: true
    },
    ERROR_BLOCKING: {
      ...base, overline: 'ĐÃ DỪNG AN TOÀN', title: 'Chưa thể tạo hồ sơ lúc này',
      copy: 'Chúng tôi đã dừng trước khi lưu, nên chưa có hồ sơ nào được tạo.',
      tone: 'error', symbol: '!', mode: 'result', disabled: false,
      noticeTitle: 'Thông tin chưa được lưu', noticeCopy: 'Các hồ sơ hiện có của gia đình vẫn giữ nguyên.',
      primary: 'Về không gian gia đình', secondary: 'Nhận trợ giúp',
      footnote: 'Bạn có thể quay lại tạo hồ sơ sau.'
    },
    OFFLINE: {
      ...base, overline: 'CHƯA CÓ KẾT NỐI MẠNG', title: 'Kết nối lại để tạo hồ sơ',
      copy: 'Thông tin bạn vừa chọn chưa được gửi. Kết nối lại rồi thử tiếp.',
      nickname: 'Mây', age: '36_47_MONTHS', language: 'VI', tone: 'warning', symbol: '↯',
      locked: true, disabled: false, noticeTitle: 'Hồ sơ chưa được tạo',
      noticeCopy: 'Tên gọi, nhóm tuổi và ngôn ngữ mới chỉ hiển thị trên màn này.',
      primary: 'Thử kết nối lại', secondary: 'Để sau',
      footnote: 'Không có thay đổi nào được gửi khi chưa kết nối.'
    },
    PERMISSION_DENIED: {
      ...base, overline: 'QUYỀN CỦA BẠN CHƯA PHÙ HỢP', title: 'Bạn chưa thể tạo hồ sơ',
      copy: 'Quyền của bạn trong gia đình này không cho phép thêm hoặc thay đổi hồ sơ trẻ.',
      tone: 'error', symbol: '!', mode: 'result', disabled: false,
      noticeTitle: 'Không có hồ sơ nào được tạo',
      noticeCopy: 'Bạn có thể quay lại hoặc nhờ người quản lý gia đình hỗ trợ.',
      primary: 'Về không gian gia đình', secondary: 'Nhận trợ giúp',
      footnote: 'Thông tin của gia đình vẫn giữ nguyên.'
    },
    SESSION_EXPIRED: {
      ...base, overline: 'ĐĂNG NHẬP LẠI ĐỂ TIẾP TỤC', title: 'Lần đăng nhập đã hết hạn',
      copy: 'Đăng nhập lại để bảo vệ thông tin gia đình rồi tạo hồ sơ từ đầu.',
      tone: 'neutral', symbol: '◷', mode: 'result', disabled: false,
      noticeTitle: 'Hồ sơ chưa được tạo', noticeCopy: 'Thông tin vừa nhập chưa được gửi hoặc lưu.',
      primary: 'Đăng nhập lại', secondary: 'Quay lại',
      footnote: 'Sau khi đăng nhập, bạn có thể kiểm tra lại trước khi tạo.'
    },
    CONFIRMATION: {
      ...base, overline: 'KIỂM TRA TRƯỚC KHI TẠO', title: 'Thông tin này đã đúng chưa?',
      copy: 'Hồ sơ sẽ dùng ba thông tin dưới đây. Bé vẫn không có tài khoản đăng nhập riêng.',
      nickname: 'Mây', age: '36_47_MONTHS', language: 'VI', tone: 'neutral', symbol: '✓',
      mode: 'confirm', disabled: false, noticeTitle: 'Chưa có gì được lưu',
      noticeCopy: 'Chỉ khi bạn chọn Tạo hồ sơ, thông tin mới được gửi.',
      primary: 'Tạo hồ sơ', secondary: 'Quay lại chỉnh sửa',
      footnote: 'Không yêu cầu ngày sinh chính xác, ảnh hoặc giọng nói.'
    },
    REDUCED_MOTION: {
      ...base, noticeTitle: 'Đã giảm chuyển động không cần thiết',
      noticeCopy: 'Nội dung và các lựa chọn vẫn giữ nguyên.'
    },
    LARGE_TEXT: {
      ...base, copy: 'Chọn nhóm tuổi và ngôn ngữ. Tên gọi ở nhà là tùy chọn.',
      noticeTitle: 'Chưa lưu thông tin', noticeCopy: 'Bạn có thể cuộn để xem đầy đủ.'
    }
  };

  const ageLabel = value => ageOptions.find(option => option[0] === value)?.[1] || 'Chưa chọn';
  const languageLabel = value => languages.find(option => option[0] === value)?.[1] || 'Chưa chọn';

  function renderProfileSymbol(view) {
    return `<div class="child-profile-symbol ${view.age && view.language ? 'is-complete' : ''}" aria-hidden="true">
      <span class="child-profile-orbit child-profile-orbit-a"></span>
      <span class="child-profile-orbit child-profile-orbit-b"></span>
      <span class="child-profile-card"><i></i><b></b><small></small></span>
      <span class="child-profile-dot child-profile-dot-a"></span>
      <span class="child-profile-dot child-profile-dot-b"></span>
    </div>`;
  }

  function renderForm(view) {
    const disabled = view.locked ? 'disabled' : '';
    return `<form class="child-profile-form" aria-label="Thông tin tối thiểu cho bé">
      <div class="child-profile-field">
        <div class="child-profile-label-row"><label for="child-nickname">Tên gọi ở nhà</label><span>Không bắt buộc</span></div>
        <div class="child-profile-input-wrap"><span aria-hidden="true">◌</span>
          <input id="child-nickname" name="child-nickname" type="text" maxlength="80" autocomplete="off"
            placeholder="Ví dụ: Mây" value="${view.nickname}" ${disabled} aria-describedby="child-nickname-help">
        </div>
        <small id="child-nickname-help">Dùng để người lớn dễ nhận ra hồ sơ.</small>
      </div>
      <div class="child-profile-field ${view.validation ? 'has-error' : ''}">
        <label for="child-age">Nhóm tuổi</label>
        <div class="child-profile-select-wrap">
          <select id="child-age" name="child-age" ${disabled} aria-describedby="child-age-help ${view.validation ? 'child-age-error' : ''}">
            <option value="" ${view.age ? '' : 'selected'}>Chọn nhóm tuổi</option>
            ${ageOptions.map(option => `<option value="${option[0]}" ${option[0] === view.age ? 'selected' : ''}>${option[1]}</option>`).join('')}
          </select><span aria-hidden="true">⌄</span>
        </div>
        <small id="child-age-help">Không cần ngày sinh chính xác.</small>
        ${view.validation ? '<small class="child-profile-error" id="child-age-error">Hãy chọn nhóm tuổi để tiếp tục.</small>' : ''}
      </div>
      <fieldset class="child-profile-field child-profile-language ${view.validation ? 'has-error' : ''}" ${disabled}>
        <legend>Ngôn ngữ</legend>
        <div class="child-profile-language-grid">
          ${languages.map(language => `<label class="child-profile-language-option ${language[0] === view.language ? 'is-selected' : ''}">
            <input type="radio" name="child-language" value="${language[0]}" ${language[0] === view.language ? 'checked' : ''} ${disabled}>
            <span><strong>${language[1]}</strong><small>${language[2]}</small></span>
          </label>`).join('')}
        </div>
        ${view.validation ? '<small class="child-profile-error">Hãy chọn ngôn ngữ để tiếp tục.</small>' : ''}
      </fieldset>
    </form>`;
  }

  function renderSummary(view, confirmation = false) {
    return `<section class="child-profile-summary ${confirmation ? 'is-confirmation' : ''}" aria-label="Thông tin hồ sơ cho bé">
      <div class="child-profile-summary-avatar" aria-hidden="true"><i></i><b></b></div>
      <div class="child-profile-summary-title"><small>Tên gọi ở nhà</small><strong>${view.nickname || 'Không dùng tên gọi'}</strong></div>
      <dl><div><dt>Nhóm tuổi</dt><dd>${ageLabel(view.age)}</dd></div><div><dt>Ngôn ngữ</dt><dd>${languageLabel(view.language)}</dd></div></dl>
      <p><span aria-hidden="true">✓</span> Không yêu cầu ngày sinh chính xác, ảnh hoặc giọng nói.</p>
    </section>`;
  }

  function renderResult(view) {
    return `<section class="child-profile-result child-profile-result-${view.tone}" aria-label="Điều cần biết">
      <span class="child-profile-result-icon" aria-hidden="true">${view.symbol}</span>
      <strong>${view.noticeTitle}</strong><p>${view.noticeCopy}</p>
    </section>`;
  }

  window.renderF010 = (state, item) => {
    const view = config[state];
    if (!view) return window.renderNotReady();
    document.documentElement.dataset.visualReviewReady = 'true';
    const stateClass = `child-profile-state-${state.toLowerCase().replaceAll('_', '-')}`;
    const mainContent = view.mode === 'summary' ? renderSummary(view)
      : view.mode === 'confirm' ? renderSummary(view, true)
        : view.mode === 'result' ? renderResult(view) : renderForm(view);

    return `<article class="child-profile-screen ${stateClass}" ${view.busy ? 'aria-busy="true"' : ''}>
      <div class="child-profile-glow child-profile-glow-teal" aria-hidden="true"></div>
      <div class="child-profile-glow child-profile-glow-blue" aria-hidden="true"></div>
      <header class="child-profile-header">
        <a class="child-profile-back" href="#" aria-label="Quay lại không gian gia đình">←</a>
        <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
        <a class="child-profile-help" href="#">Trợ giúp</a>
      </header>
      <section class="child-profile-intro">${renderProfileSymbol(view)}
        <div class="child-profile-copy"><p class="child-profile-overline">${view.overline}</p><h1>${view.title}</h1><p>${view.copy}</p></div>
      </section>
      ${mainContent}
      ${view.mode === 'form' || view.mode === 'confirm' ? `<section class="child-profile-notice child-profile-notice-${view.tone}" ${state === 'DEFAULT' || state === 'REDUCED_MOTION' || state === 'LARGE_TEXT' ? '' : 'aria-live="polite"'}>
        <span class="${view.busy ? 'is-loading' : ''}" aria-hidden="true">${view.symbol}</span>
        <span><strong>${view.noticeTitle}</strong><small>${view.noticeCopy}</small></span>
      </section>` : ''}
      <div class="child-profile-actions">
        <button class="child-profile-primary ${view.busy ? 'is-busy' : ''}" type="button" ${view.disabled ? 'disabled aria-disabled="true"' : ''}>${view.primary}<span aria-hidden="true">${view.busy ? '' : '→'}</span></button>
        <a class="child-profile-secondary" href="#">${view.secondary}</a>
      </div>
      <p class="child-profile-footnote">${view.footnote}</p>
    </article>`;
  };
})();
