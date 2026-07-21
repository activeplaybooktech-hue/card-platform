/* Dedicated deterministic BA renderer for F-009. No network or production data. */
function renderF009(){
  const invite={family:'Gia đình Hoa Nắng',inviter:'Lan Anh',access:['Hồ sơ Bé Mây','Bộ thẻ Khu vườn nhỏ'],expires:'20:00, 20/07/2026'};
  const config={
    DEFAULT:{overline:'LỜI MỜI VÀO GIA ĐÌNH',title:'Lan Anh mời bạn tham gia',copy:'Xem rõ những hồ sơ và bộ thẻ bạn có thể dùng trước khi lựa chọn.',tone:'default',symbol:'→',mode:'invite',status:'Chưa có thay đổi nào',statusCopy:'Bạn có thể chấp nhận, từ chối hoặc quay lại.',primary:'Chấp nhận lời mời',secondary:'Từ chối',footnote:'Bạn đang trả lời bằng tài khoản an***@example.test.'},
    LOADING:{overline:'ĐANG KIỂM TRA LỜI MỜI',title:'Đang mở thông tin mới nhất',copy:'Vui lòng chờ trong khi lời mời được kiểm tra.',tone:'loading',symbol:'',mode:'loading',status:'Chưa thể lựa chọn trong lúc này',statusCopy:'Không có thay đổi nào được thực hiện khi đang chờ.',primary:'Đang kiểm tra…',secondary:'Quay lại',footnote:'Lời mời chỉ được dùng một lần.',disabled:true},
    SUCCESS:{overline:'ĐÃ THAM GIA GIA ĐÌNH',title:'Chào mừng bạn đến với Hoa Nắng',copy:'Bạn đã được thêm với những quyền đã xem trước đó.',tone:'success',symbol:'✓',mode:'result',status:'Quyền của bạn đã được cập nhật',statusCopy:'Bạn có thể xem hồ sơ Bé Mây và dùng bộ thẻ Khu vườn nhỏ.',primary:'Vào không gian gia đình',secondary:'Để sau',footnote:'Lời mời này đã được dùng và không thể dùng lại.'},
    ERROR_RECOVERABLE:{overline:'CÓ THỂ THỬ LẠI',title:'Chưa thể trả lời lời mời',copy:'Kết nối với hệ thống vừa bị gián đoạn. Bạn có thể thử lại an toàn.',tone:'warning',symbol:'↻',mode:'result',status:'Bạn chưa được thêm vào gia đình',statusCopy:'Lời mời vẫn chưa được sử dụng.',primary:'Thử lại',secondary:'Quay lại',footnote:'Thử lại không tạo thêm thành viên trùng lặp.'},
    ERROR_BLOCKING:{overline:'CHƯA THỂ THAM GIA',title:'Gia đình chưa thể thêm thành viên',copy:'Gia đình đã đạt số người chăm sóc hiện được phép.',tone:'blocking',symbol:'!',mode:'result',status:'Bạn chưa được thêm vào gia đình',statusCopy:'Người mời có thể kiểm tra lại các thành viên hiện có.',primary:'Đóng',secondary:'Nhận trợ giúp',footnote:'Không có quyền nào của bạn được thay đổi.'},
    OFFLINE:{overline:'KHÔNG CÓ KẾT NỐI MẠNG',title:'Kết nối để kiểm tra lời mời',copy:'Bạn cần kết nối mạng trước khi xem thông tin mới nhất và trả lời.',tone:'offline',symbol:'↯',mode:'result',status:'Chưa có câu trả lời nào được gửi',statusCopy:'Lời mời và quyền của bạn chưa thay đổi.',primary:'Thử kết nối lại',secondary:'Quay lại',footnote:'Ứng dụng không trả lời lời mời khi chưa có kết nối.'},
    PERMISSION_DENIED:{overline:'KHÔNG THỂ MỞ LỜI MỜI',title:'Tài khoản này chưa thể tiếp tục',copy:'Lời mời không thể được xác nhận bằng tài khoản đang dùng.',tone:'denied',symbol:'!',mode:'result',status:'Bạn chưa được thêm vào gia đình',statusCopy:'Đăng nhập bằng tài khoản đã nhận lời mời hoặc quay lại.',primary:'Đăng nhập tài khoản khác',secondary:'Quay lại',footnote:'Thông tin gia đình không được hiển thị thêm.'},
    SESSION_EXPIRED:{overline:'CẦN ĐĂNG NHẬP LẠI',title:'Lần đăng nhập đã hết hạn',copy:'Đăng nhập lại để bảo vệ thông tin và tiếp tục xem lời mời.',tone:'expired',symbol:'◷',mode:'result',status:'Câu trả lời chưa được ghi nhận',statusCopy:'Bạn sẽ được xem lại đầy đủ trước khi lựa chọn.',primary:'Đăng nhập lại',secondary:'Quay lại',footnote:'Lời mời chưa được sử dụng.'},
    READ_ONLY:{overline:'LỜI MỜI KHÔNG CÒN HIỆU LỰC',title:'Lời mời này đã hết hạn',copy:'Bạn không thể dùng lời mời này để tham gia Gia đình Hoa Nắng.',tone:'readonly',symbol:'i',mode:'readonly',status:'Bạn chưa được thêm vào gia đình',statusCopy:'Hãy liên hệ Lan Anh nếu bạn vẫn muốn tham gia.',primary:'Đóng',secondary:'Nhận trợ giúp',footnote:'Không có quyền nào của bạn được thay đổi.'},
    CONFIRMATION:{overline:'KIỂM TRA TRƯỚC KHI THAM GIA',title:'Bạn muốn tham gia Hoa Nắng?',copy:'Xác nhận để nhận đúng những quyền được liệt kê dưới đây.',tone:'confirmation',symbol:'✓',mode:'confirmation',status:'Chỉ thay đổi sau khi bạn xác nhận',statusCopy:'Bạn vẫn có thể quay lại và xem lại lời mời.',primary:'Xác nhận tham gia',secondary:'Xem lại lời mời',footnote:'Lời mời sẽ được dùng sau khi hoàn tất.'},
    REDUCED_MOTION:{overline:'LỜI MỜI VÀO GIA ĐÌNH',title:'Lan Anh mời bạn tham gia',copy:'Xem rõ những hồ sơ và bộ thẻ bạn có thể dùng trước khi lựa chọn.',tone:'reduced',symbol:'→',mode:'invite',status:'Đã giảm chuyển động',statusCopy:'Nội dung và các lựa chọn vẫn được giữ nguyên.',primary:'Chấp nhận lời mời',secondary:'Từ chối',footnote:'Bạn đang trả lời bằng tài khoản an***@example.test.'},
    LARGE_TEXT:{overline:'LỜI MỜI VÀO GIA ĐÌNH',title:'Lan Anh mời bạn tham gia',copy:'Xem rõ quyền của bạn trước khi lựa chọn.',tone:'large',symbol:'→',mode:'invite',status:'Chưa có thay đổi nào',statusCopy:'Bạn có thể chấp nhận, từ chối hoặc quay lại.',primary:'Chấp nhận lời mời',secondary:'Từ chối',footnote:'Đang dùng tài khoản an***@example.test.'}
  };
  const view=config[state];
  if(!view){return renderNotReady()}
  document.documentElement.dataset.visualReviewReady='true';
  const stateClass=`invite-state-${state.toLowerCase().replaceAll('_','-')}`;
  const invitationDetails=`<section class="invite-summary" aria-label="Thông tin lời mời">
      <div class="invite-family-row">
        <span class="invite-family-mark" aria-hidden="true"><i></i><b></b></span>
        <span><small>Gia đình</small><strong>${invite.family}</strong></span>
        <span class="invite-access-badge">Người chăm sóc</span>
      </div>
      <div class="invite-divider"></div>
      <div class="invite-by"><span>Người mời</span><strong>${invite.inviter}</strong></div>
      <div class="invite-access" aria-label="Những gì bạn được sử dụng">
        ${invite.access.map((value,index)=>`<span><i aria-hidden="true">${index===0?'◉':'◇'}</i>${value}</span>`).join('')}
      </div>
      <div class="invite-expiry"><span aria-hidden="true">◷</span><span>Có thể trả lời trước <strong>${invite.expires}</strong></span></div>
    </section>`;
  const loadingDetails=`<section class="invite-loading-card" aria-label="Đang kiểm tra thông tin">
      <span class="invite-skeleton invite-skeleton-title"></span>
      <span class="invite-skeleton invite-skeleton-line"></span>
      <span class="invite-skeleton invite-skeleton-line short"></span>
      <span class="invite-skeleton invite-skeleton-action"></span>
    </section>`;
  const resultDetails=`<section class="invite-result-card ${view.tone}" aria-live="polite">
      <span class="invite-result-symbol" aria-hidden="true">${view.symbol}</span>
      <span><strong>${view.status}</strong><small>${view.statusCopy}</small></span>
    </section>`;
  const content=view.mode==='loading'?loadingDetails:(view.mode==='invite'||view.mode==='confirmation'?invitationDetails:resultDetails);
  return `<article class="invite-screen ${stateClass}">
    <div class="invite-glow invite-glow-teal" aria-hidden="true"></div>
    <div class="invite-glow invite-glow-blue" aria-hidden="true"></div>
    <header class="invite-header">
      <a class="invite-back" href="#" aria-label="Quay lại">←</a>
      <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
      <a class="invite-help" href="#">Trợ giúp</a>
    </header>
    <section class="invite-hero" aria-label="Lời mời tham gia Gia đình Hoa Nắng">
      <span class="invite-orbit invite-orbit-a" aria-hidden="true"></span>
      <span class="invite-orbit invite-orbit-b" aria-hidden="true"></span>
      <div class="invite-person" aria-hidden="true"><span></span><i></i></div>
      <span class="invite-link" aria-hidden="true"><i></i><i></i><i></i></span>
      <div class="invite-home" aria-hidden="true"><span></span><i></i><b></b></div>
      <span class="invite-state-symbol ${view.tone} ${state==='LOADING'?'is-loading':''}" aria-hidden="true">${view.symbol}</span>
    </section>
    <section class="invite-copy">
      <p class="invite-overline">${view.overline}</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
    </section>
    ${content}
    ${(view.mode==='invite'||view.mode==='confirmation'||view.mode==='loading')?`<section class="invite-assurance" aria-live="polite">
      <span aria-hidden="true">${view.symbol||'•'}</span>
      <span><strong>${view.status}</strong><small>${view.statusCopy}</small></span>
    </section>`:''}
    <div class="invite-actions">
      <button class="invite-primary ${view.disabled?'is-busy':''}" type="button" ${view.disabled?'disabled aria-disabled="true"':''}>${view.primary}<span aria-hidden="true">${view.disabled?'':'→'}</span></button>
      <a class="invite-secondary" href="#">${view.secondary}</a>
    </div>
    <p class="invite-footnote">${view.footnote}</p>
  </article>`;
}
