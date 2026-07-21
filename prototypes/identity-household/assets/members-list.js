/* Dedicated deterministic BA renderer for F-037. No network or production data. */
function renderF037(){
  const memberFixture=[
    {initials:'B',name:'Bạn',access:'Chủ gia đình',detail:'Quản lý không gian và thành viên',status:'Đang tham gia'},
    {initials:'MA',name:'Mai An',access:'Đồng quản lý',detail:'Quản lý thành viên và hồ sơ',status:'Đang tham gia'}
  ];
  const inviteFixture={initials:'MN',name:'min***@example.test',access:'Người chăm sóc',detail:'Có thể trả lời trước 20:00, 20/07/2026',status:'Đang chờ'};
  const config={
    DEFAULT:{
      overline:'VÒNG CHĂM SÓC RÕ RÀNG',title:'Ai đang ở trong gia đình?',
      copy:'Mỗi người lớn dùng tài khoản riêng. Bạn có thể xem ai đang tham gia và lời mời nào còn chờ.',
      tone:'default',symbol:'✓',mode:'list',primary:'Mời người lớn',secondary:'Quay lại',
      status:'Đã cập nhật lúc 17:30 hôm nay',statusCopy:'Mọi thay đổi đều cần đúng quyền trước khi được ghi nhận.',
      heroLabel:'Minh họa những người lớn trong gia đình'
    },
    LOADING:{
      overline:'ĐANG MỞ DANH SÁCH',title:'Đang lấy thông tin mới nhất',
      copy:'Vui lòng chờ trong khi danh sách thành viên và lời mời được cập nhật.',
      tone:'loading',symbol:'',mode:'loading',primary:'Đang cập nhật…',secondary:'Quay lại',disabled:true,
      status:'Chưa thể thao tác trong lúc này',statusCopy:'Không có thay đổi nào được thực hiện khi đang chờ.',
      heroLabel:'Đang chuẩn bị danh sách gia đình'
    },
    EMPTY:{
      overline:'MỌI NGƯỜI ĐÃ Ở ĐÂY',title:'Chưa có lời mời đang chờ',
      copy:'Những người đang tham gia vẫn hiển thị bên dưới. Bạn có thể mời thêm người lớn khi cần.',
      tone:'empty',symbol:'○',mode:'empty',primary:'Mời người lớn',secondary:'Quay lại',
      status:'Không có lời mời nào đang chờ',statusCopy:'Quyền của các thành viên hiện có không thay đổi.',
      heroLabel:'Những người lớn đang tham gia gia đình'
    },
    SUCCESS:{
      overline:'DANH SÁCH ĐÃ CẬP NHẬT',title:'Lời mời đã được gửi',
      copy:'Lời mời tới min***@example.test đang chờ người nhận trả lời.',
      tone:'success',symbol:'✓',mode:'list',primary:'Mời người khác',secondary:'Quay lại',
      status:'Đã thêm lời mời vào danh sách',statusCopy:'Người được mời chưa có quyền cho đến khi họ chấp nhận.',
      heroLabel:'Lời mời mới đã được thêm vào vòng chăm sóc'
    },
    ERROR_RECOVERABLE:{
      overline:'THÔNG TIN CÓ THỂ CHƯA MỚI',title:'Chưa thể cập nhật danh sách',
      copy:'Kết nối vừa bị gián đoạn. Bạn có thể xem bản đã lưu gần nhất hoặc thử lại.',
      tone:'warning',symbol:'↻',mode:'last-known',primary:'Thử lại',secondary:'Quay lại',
      status:'Đang hiển thị bản lúc 17:30 hôm nay',statusCopy:'Chưa có thay đổi nào được gửi trong lần thử vừa rồi.',
      heroLabel:'Danh sách gia đình đang chờ được cập nhật'
    },
    ERROR_BLOCKING:{
      overline:'ĐÃ DỪNG AN TOÀN',title:'Tạm thời chưa thể mở danh sách',
      copy:'Chúng tôi chưa thể xác nhận thông tin của gia đình này nên không hiển thị dữ liệu.',
      tone:'blocking',symbol:'!',mode:'blocked',primary:'Quay lại',secondary:'Nhận trợ giúp',
      status:'Không có thay đổi nào được thực hiện',statusCopy:'Bạn có thể quay lại sau hoặc mở phần trợ giúp.',
      heroLabel:'Danh sách gia đình đang tạm dừng'
    },
    OFFLINE:{
      overline:'KHÔNG CÓ KẾT NỐI MẠNG',title:'Đang xem thông tin đã lưu gần nhất',
      copy:'Bạn có thể xem bản lúc 17:30 hôm nay. Hãy kết nối lại trước khi quản lý thành viên.',
      tone:'offline',symbol:'↯',mode:'last-known',primary:'Thử kết nối lại',secondary:'Quay lại',
      status:'Chưa thể gửi thay đổi',statusCopy:'Thông tin bên dưới có thể chưa phản ánh cập nhật mới.',
      heroLabel:'Danh sách gia đình chưa kết nối mạng'
    },
    PERMISSION_DENIED:{
      overline:'THÔNG TIN ĐƯỢC BẢO VỆ',title:'Bạn chưa thể xem danh sách này',
      copy:'Tài khoản đang dùng chưa được phép xem các thành viên hoặc lời mời của gia đình này.',
      tone:'denied',symbol:'!',mode:'blocked',primary:'Quay lại',secondary:'Nhận trợ giúp',
      status:'Không có thông tin gia đình nào được hiển thị',statusCopy:'Không có quyền hoặc dữ liệu nào được thay đổi.',
      heroLabel:'Thông tin gia đình đang được bảo vệ'
    },
    SESSION_EXPIRED:{
      overline:'CẦN ĐĂNG NHẬP LẠI',title:'Lần đăng nhập đã hết hạn',
      copy:'Đăng nhập lại để bảo vệ thông tin và tiếp tục xem danh sách gia đình.',
      tone:'expired',symbol:'◷',mode:'blocked',primary:'Đăng nhập lại',secondary:'Quay lại',
      status:'Danh sách đã được ẩn',statusCopy:'Không có thay đổi nào được ghi nhận trước khi bạn đăng nhập lại.',
      heroLabel:'Danh sách gia đình đang được bảo vệ'
    },
    READ_ONLY:{
      overline:'QUYỀN CỦA BẠN',title:'Thông tin bạn được xem',
      copy:'Bạn có thể xem quyền của chính mình nhưng chưa thể xem hoặc quản lý người khác.',
      tone:'readonly',symbol:'i',mode:'self',primary:'Quay lại',secondary:'Nhận trợ giúp',
      status:'Bạn đang xem thông tin của mình',statusCopy:'Không có quyền nào được thay đổi trên màn này.',
      heroLabel:'Thông tin của bạn trong gia đình'
    },
    REDUCED_MOTION:{
      overline:'VÒNG CHĂM SÓC RÕ RÀNG',title:'Ai đang ở trong gia đình?',
      copy:'Mỗi người lớn dùng tài khoản riêng. Bạn có thể xem ai đang tham gia và lời mời nào còn chờ.',
      tone:'reduced',symbol:'✓',mode:'list',primary:'Mời người lớn',secondary:'Quay lại',
      status:'Đã giảm chuyển động',statusCopy:'Nội dung, quyền và các hành động vẫn được giữ nguyên.',
      heroLabel:'Những người lớn trong gia đình'
    },
    LARGE_TEXT:{
      overline:'THÀNH VIÊN GIA ĐÌNH',title:'Ai đang tham gia?',
      copy:'Mỗi người lớn dùng tài khoản riêng. Xem người đang tham gia và lời mời đang chờ.',
      tone:'large',symbol:'✓',mode:'list',primary:'Mời người lớn',secondary:'Quay lại',
      status:'Đã cập nhật lúc 17:30 hôm nay',statusCopy:'Cuộn để xem đầy đủ mà không mất hành động.',
      heroLabel:'Những người lớn trong gia đình'
    }
  };
  const view=config[state];
  if(!view){return renderNotReady()}
  document.documentElement.dataset.visualReviewReady='true';
  const stateClass=`members-state-${state.toLowerCase().replaceAll('_','-')}`;
  const memberRow=(member,readonly=false)=>`<article class="members-person-row">
      <span class="members-avatar" aria-hidden="true">${member.initials}</span>
      <span class="members-person-copy"><strong>${member.name}</strong><small>${member.access} · ${member.detail}</small></span>
      <span class="members-person-side"><small><i aria-hidden="true"></i>${member.status}</small>${readonly?'':`<a href="#" aria-label="Xem chi tiết của ${member.name}">Xem</a>`}</span>
    </article>`;
  const inviteRow=`<article class="members-person-row members-invite-row">
      <span class="members-avatar" aria-hidden="true">${inviteFixture.initials}</span>
      <span class="members-person-copy"><strong>${inviteFixture.name}</strong><small>${inviteFixture.access} · ${inviteFixture.detail}</small></span>
      <span class="members-person-side"><small><i aria-hidden="true"></i>${inviteFixture.status}</small><a href="#" aria-label="Xem lời mời đang chờ">Xem</a></span>
    </article>`;
  const listContent=`<section class="members-list-card ${view.mode==='last-known'?'is-readonly':''}" aria-label="Danh sách người lớn và lời mời">
      <div class="members-group-heading"><span><strong>Đang tham gia</strong><small>${memberFixture.length} người lớn</small></span></div>
      ${memberFixture.map(member=>memberRow(member,view.mode==='last-known')).join('')}
      <div class="members-group-heading members-invite-heading"><span><strong>Lời mời đang chờ</strong><small>${view.mode==='empty'?'Không có':'1 lời mời'}</small></span></div>
      ${view.mode==='empty'?`<div class="members-empty-invite"><span aria-hidden="true">+</span><p><strong>Chưa có lời mời đang chờ</strong><small>Bạn có thể mời thêm người lớn khi cần.</small></p></div>`:inviteRow}
    </section>`;
  const loadingContent=`<section class="members-list-card members-loading-card" aria-label="Đang lấy danh sách gia đình">
      ${[1,2,3].map(()=>`<div class="members-skeleton-row"><span></span><p><i></i><b></b></p><em></em></div>`).join('')}
    </section>`;
  const blockedContent=`<section class="members-result-card ${view.tone}" aria-live="polite">
      <span class="members-result-symbol" aria-hidden="true">${view.symbol}</span>
      <span><strong>${view.status}</strong><small>${view.statusCopy}</small></span>
    </section>`;
  const selfContent=`<section class="members-list-card members-self-card" aria-label="Quyền của bạn trong gia đình">
      ${memberRow({initials:'B',name:'Bạn',access:'Người chăm sóc',detail:'Có thể xem 1 hồ sơ được chia sẻ',status:'Đang tham gia'},true)}
      <p class="members-self-note">Những người khác và lời mời của gia đình không hiển thị trong chế độ này.</p>
    </section>`;
  const content=view.mode==='loading'?loadingContent:(view.mode==='blocked'?blockedContent:(view.mode==='self'?selfContent:listContent));
  return `<article class="members-screen ${stateClass}">
    <div class="members-glow members-glow-teal" aria-hidden="true"></div>
    <div class="members-glow members-glow-blue" aria-hidden="true"></div>
    <header class="members-header">
      <a class="members-back" href="#" aria-label="Quay lại">←</a>
      <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
      <a class="members-help" href="#">Trợ giúp</a>
    </header>
    <section class="members-stage" aria-label="${view.heroLabel}">
      <span class="members-orbit members-orbit-outer" aria-hidden="true"></span>
      <span class="members-orbit members-orbit-inner" aria-hidden="true"></span>
      <span class="members-stage-link members-stage-link-left" aria-hidden="true"></span>
      <span class="members-stage-link members-stage-link-right" aria-hidden="true"></span>
      <span class="members-stage-person members-stage-owner" aria-hidden="true"><i></i><b></b></span>
      <span class="members-stage-person members-stage-admin" aria-hidden="true"><i></i><b></b></span>
      <span class="members-stage-person members-stage-caregiver" aria-hidden="true"><i></i><b></b></span>
      <span class="members-stage-invite" aria-hidden="true">+</span>
      <span class="members-stage-symbol ${view.tone} ${state==='LOADING'?'is-loading':''}" aria-hidden="true">${view.symbol}</span>
    </section>
    <section class="members-copy">
      <p class="members-overline">${view.overline}</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
    </section>
    ${content}
    ${view.mode==='blocked'?'' : `<section class="members-assurance ${view.tone}" aria-live="polite">
      <span aria-hidden="true">${view.symbol||'•'}</span>
      <span><strong>${view.status}</strong><small>${view.statusCopy}</small></span>
    </section>`}
    <div class="members-actions">
      <button class="members-primary ${view.disabled?'is-busy':''}" type="button" ${view.disabled?'disabled aria-disabled="true"':''}>${view.primary}<span aria-hidden="true">${view.disabled?'':'→'}</span></button>
      <a class="members-secondary" href="#">${view.secondary}</a>
    </div>
    <p class="members-footnote">Mỗi người lớn sử dụng tài khoản riêng.</p>
  </article>`;
}
