/* Dedicated deterministic BA renderer for F-038. No network or production data. */
function renderF038(){
  const inviteFixture={
    email:'min***@example.test',
    participation:'Người chăm sóc',
    participationHelp:'Có thể cùng chơi và xem những hồ sơ bạn chọn.',
    child:'Bé Mây',
    content:'Nội dung đã chia sẻ với hồ sơ này',
    expiry:'20:00, 20/07/2026'
  };
  const config={
    DEFAULT:{
      overline:'MỜI VỚI QUYỀN RÕ RÀNG',title:'Mời một người lớn',
      copy:'Chọn rõ những gì họ được xem trước khi gửi lời mời.',
      tone:'default',symbol:'→',mode:'form',primary:'Xem lại lời mời',secondary:'Hủy',
      step:'Thông tin',stepCopy:'Tiếp theo: xem lại',
      notice:'Người nhận sẽ xem những điều này trước khi đồng ý.',
      noticeCopy:'Họ chưa có quyền truy cập ở bước này.',
      heroLabel:'Minh họa một lời mời đang kết nối với gia đình'
    },
    LOADING:{
      overline:'ĐANG GỬI LỜI MỜI',title:'Vui lòng chờ một chút',
      copy:'Chúng tôi đang xác nhận thông tin và gửi lời mời.',
      tone:'loading',symbol:'',mode:'form',primary:'Đang gửi…',secondary:'Quay lại',disabled:true,
      step:'Đang gửi',stepCopy:'Không cần gửi thêm lần nữa',
      notice:'Chưa có quyền mới nào được cấp trong lúc chờ.',
      noticeCopy:'Kết quả chỉ được xác nhận sau khi gửi xong.',
      heroLabel:'Lời mời đang được gửi an toàn'
    },
    SUCCESS:{
      overline:'LỜI MỜI ĐÃ ĐƯỢC GỬI',title:'Đang chờ người nhận trả lời',
      copy:'Lời mời tới min***@example.test có thể được trả lời trước 20:00, 20/07/2026.',
      tone:'success',symbol:'✓',mode:'result',primary:'Về danh sách thành viên',secondary:'Mời người khác',
      step:'Đã gửi',stepCopy:'Đang chờ trả lời',
      notice:'Người được mời chưa có quyền truy cập.',
      noticeCopy:'Quyền chỉ có hiệu lực sau khi họ đồng ý.',
      heroLabel:'Lời mời đã được gửi và đang chờ trả lời'
    },
    ERROR_RECOVERABLE:{
      overline:'LỜI MỜI CHƯA ĐƯỢC GỬI',title:'Kết nối vừa bị gián đoạn',
      copy:'Thông tin vẫn đang hiển thị để bạn kiểm tra và thử lại.',
      tone:'warning',symbol:'↻',mode:'form',primary:'Thử gửi lại',secondary:'Hủy',
      step:'Chưa gửi',stepCopy:'Có thể thử lại',
      notice:'Chưa có lời mời hoặc quyền mới nào được tạo.',
      noticeCopy:'Kiểm tra kết nối trước khi thử lại.',
      heroLabel:'Lời mời đang chờ được gửi lại'
    },
    ERROR_BLOCKING:{
      overline:'ĐÃ DỪNG AN TOÀN',title:'Tạm thời chưa thể gửi lời mời',
      copy:'Chúng tôi chưa thể xác nhận thay đổi này. Bạn có thể quay lại hoặc nhận trợ giúp.',
      tone:'blocking',symbol:'!',mode:'blocked',primary:'Quay lại',secondary:'Nhận trợ giúp',
      step:'Chưa gửi',stepCopy:'Không có thay đổi',
      notice:'Không có lời mời hoặc quyền mới nào được tạo.',
      noticeCopy:'Thông tin gia đình hiện tại vẫn giữ nguyên.',
      heroLabel:'Lời mời đã dừng trước khi được gửi'
    },
    OFFLINE:{
      overline:'KHÔNG CÓ KẾT NỐI MẠNG',title:'Chưa thể gửi lời mời',
      copy:'Hãy kết nối lại rồi gửi. Thông tin trên màn hình chưa được lưu.',
      tone:'offline',symbol:'↯',mode:'form',primary:'Thử kết nối lại',secondary:'Hủy',
      step:'Chưa gửi',stepCopy:'Đang chờ kết nối',
      notice:'Chưa có lời mời hoặc quyền mới nào được tạo.',
      noticeCopy:'Bạn có thể kiểm tra lại thông tin trước khi gửi.',
      heroLabel:'Lời mời đang chờ kết nối mạng'
    },
    PERMISSION_DENIED:{
      overline:'THÔNG TIN GIA ĐÌNH ĐƯỢC BẢO VỆ',title:'Bạn chưa thể mời thêm người',
      copy:'Tài khoản đang dùng chưa được phép thay đổi thành viên của gia đình này.',
      tone:'denied',symbol:'!',mode:'blocked',primary:'Quay lại',secondary:'Nhận trợ giúp',
      step:'Chưa gửi',stepCopy:'Không có thay đổi',
      notice:'Không có dữ liệu hoặc quyền nào được thay đổi.',
      noticeCopy:'Chỉ người được phép quản lý mới có thể gửi lời mời.',
      heroLabel:'Thông tin gia đình đang được bảo vệ'
    },
    SESSION_EXPIRED:{
      overline:'CẦN ĐĂNG NHẬP LẠI',title:'Lần đăng nhập đã hết hạn',
      copy:'Đăng nhập lại để bảo vệ thông tin và tiếp tục gửi lời mời.',
      tone:'expired',symbol:'◷',mode:'blocked',primary:'Đăng nhập lại',secondary:'Quay lại',
      step:'Chưa gửi',stepCopy:'Cần đăng nhập lại',
      notice:'Lời mời chưa được gửi.',
      noticeCopy:'Không có dữ liệu hoặc quyền nào được thay đổi.',
      heroLabel:'Lời mời đang được bảo vệ cho đến khi đăng nhập lại'
    },
    CONFIRMATION:{
      overline:'KIỂM TRA TRƯỚC KHI GỬI',title:'Mọi thông tin đã đúng chưa?',
      copy:'Người nhận sẽ thấy cách họ tham gia, hồ sơ và nội dung được chia sẻ.',
      tone:'confirm',symbol:'✓',mode:'review',primary:'Xác nhận và gửi',secondary:'Chỉnh sửa',
      step:'Xem lại',stepCopy:'Bước cuối trước khi gửi',
      notice:'Người được mời chưa có quyền truy cập.',
      noticeCopy:'Quyền chỉ có hiệu lực sau khi họ đồng ý.',
      heroLabel:'Bản xem lại lời mời trước khi gửi'
    },
    REDUCED_MOTION:{
      overline:'MỜI VỚI QUYỀN RÕ RÀNG',title:'Mời một người lớn',
      copy:'Chọn rõ những gì họ được xem trước khi gửi lời mời.',
      tone:'reduced',symbol:'→',mode:'form',primary:'Xem lại lời mời',secondary:'Hủy',
      step:'Thông tin',stepCopy:'Tiếp theo: xem lại',
      notice:'Người nhận sẽ xem những điều này trước khi đồng ý.',
      noticeCopy:'Họ chưa có quyền truy cập ở bước này.',
      heroLabel:'Minh họa tĩnh của một lời mời kết nối với gia đình'
    },
    LARGE_TEXT:{
      overline:'MỜI NGƯỜI LỚN',title:'Kiểm tra quyền trước khi gửi',
      copy:'Người nhận chỉ xem hồ sơ và nội dung bạn chọn.',
      tone:'large',symbol:'→',mode:'large',primary:'Xem lại lời mời',secondary:'Hủy',
      step:'Thông tin',stepCopy:'Tiếp theo: xem lại',
      notice:'Người nhận sẽ xem những điều này trước khi đồng ý.',
      noticeCopy:'Họ chưa có quyền truy cập ở bước này.',
      heroLabel:'Lời mời kết nối với gia đình'
    }
  };
  const view=config[state];
  if(!view){return renderNotReady()}
  document.documentElement.dataset.visualReviewReady='true';
  const stateClass=`invite-state-${state.toLowerCase().replaceAll('_','-')}`;
  const accessRows=`<section class="invite-access" aria-label="Những gì người nhận được xem">
      <div class="invite-access-heading"><span><strong>Những gì họ được xem</strong><small>Bạn có thể thay đổi trước khi gửi</small></span><button type="button">Thay đổi</button></div>
      <div class="invite-access-row"><span class="invite-check" aria-hidden="true">✓</span><span><strong>${inviteFixture.child}</strong><small>Một hồ sơ được chia sẻ</small></span></div>
      <div class="invite-access-row"><span class="invite-check" aria-hidden="true">✓</span><span><strong>Nội dung có thể dùng</strong><small>${inviteFixture.content}</small></span></div>
    </section>`;
  const formContent=`<form class="invite-form-card" aria-label="Thông tin lời mời">
      <label class="invite-field"><span class="invite-field-label">Email người nhận</span><input type="email" value="${inviteFixture.email}" readonly><small>Mỗi người lớn sử dụng tài khoản riêng.</small></label>
      <div class="invite-field"><span class="invite-field-label" id="invite-participation-label">Cách họ tham gia</span><button class="invite-field-button" type="button" aria-labelledby="invite-participation-label">${inviteFixture.participation}<i aria-hidden="true">⌄</i></button><small>${inviteFixture.participationHelp}</small></div>
      ${accessRows}
      <div class="invite-field"><span class="invite-field-label" id="invite-expiry-label">Có thể trả lời đến</span><button class="invite-field-button" type="button" aria-labelledby="invite-expiry-label">${inviteFixture.expiry}<i aria-hidden="true">⌄</i></button><small>Lời mời chỉ được dùng một lần.</small></div>
    </form>`;
  const reviewContent=`<section class="invite-review-card ${view.mode==='large'?'invite-large-summary':''}" aria-label="Thông tin sẽ gửi">
      <div class="invite-review-person"><span aria-hidden="true">MN</span><p><strong>${inviteFixture.email}</strong><small>${inviteFixture.participation}</small></p>${view.mode==='large'?'<button class="invite-review-change" type="button">Thay đổi</button>':''}</div>
      <dl>
        <div><dt>Hồ sơ được xem</dt><dd>${inviteFixture.child}</dd></div>
        <div><dt>Nội dung có thể dùng</dt><dd>Đã chia sẻ với hồ sơ này</dd></div>
        <div><dt>Có thể trả lời đến</dt><dd>${inviteFixture.expiry}</dd></div>
      </dl>
    </section>`;
  const resultContent=`<section class="invite-result-card ${view.tone}" aria-live="polite">
      <span class="invite-result-symbol" aria-hidden="true">${view.symbol}</span>
      <span><strong>${view.notice}</strong><small>${view.noticeCopy}</small></span>
    </section>`;
  const content=['review','result','large'].includes(view.mode)?reviewContent:(view.mode==='blocked'?resultContent:formContent);
  return `<article class="invite-screen ${stateClass}">
    <div class="invite-glow invite-glow-teal" aria-hidden="true"></div>
    <div class="invite-glow invite-glow-blue" aria-hidden="true"></div>
    <header class="invite-header">
      <a class="invite-back" href="#" aria-label="Quay lại">←</a>
      <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
      <a class="invite-help" href="#">Trợ giúp</a>
    </header>
    <section class="invite-progress" aria-label="Tiến trình tạo lời mời">
      <span class="invite-progress-line"><i></i><i class="${view.mode==='review'||view.mode==='result'?'is-active':''}"></i></span>
      <span><strong>${view.step}</strong><small>${view.stepCopy}</small></span>
    </section>
    <section class="invite-stage" aria-label="${view.heroLabel}">
      <span class="invite-stage-family" aria-hidden="true"><i></i><b></b></span>
      <span class="invite-stage-route" aria-hidden="true"></span>
      <span class="invite-stage-envelope" aria-hidden="true"><i></i></span>
      <span class="invite-stage-badge ${view.tone} ${state==='LOADING'?'is-loading':''}" aria-hidden="true">${view.symbol}</span>
    </section>
    <section class="invite-copy">
      <p class="invite-overline">${view.overline}</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
    </section>
    ${content}
    ${view.mode==='blocked'?'':`<section class="invite-assurance ${view.tone}" aria-live="polite">
      <span aria-hidden="true">${view.symbol||'•'}</span>
      <span><strong>${view.notice}</strong><small>${view.noticeCopy}</small></span>
    </section>`}
    <div class="invite-actions">
      <button class="invite-primary ${view.disabled?'is-busy':''}" type="button" ${view.disabled?'disabled aria-disabled="true"':''}>${view.primary}<span aria-hidden="true">${view.disabled?'':'→'}</span></button>
      <a class="invite-secondary" href="#">${view.secondary}</a>
    </div>
    <p class="invite-footnote">Người nhận phải tự đồng ý trước khi có quyền truy cập.</p>
  </article>`;
}
