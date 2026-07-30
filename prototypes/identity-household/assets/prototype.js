/* Deterministic BA prototype. No network or production data. */
const params=new URLSearchParams(location.search);const id=params.get('screen')||'F-001';const state=params.get('state')||'DEFAULT';const variant=params.get('variant')||'spatial';const captureWidth=Number.parseInt(params.get('captureWidth')||'',10);if(Number.isFinite(captureWidth)&&captureWidth>=320&&captureWidth<=1400){document.body.classList.add('capture');document.documentElement.style.setProperty('--capture-width',`${captureWidth}px`)}const item=window.IDENTITY_HOUSEHOLD_SCREENS[id];const app=document.querySelector('#app');
function stateMessage(s){const map={SUCCESS:['Đã hoàn tất','Thay đổi đã được ghi nhận.','success'],ERROR_RECOVERABLE:['Chưa thể hoàn tất','Bạn có thể kiểm tra thông tin và thử lại.','error'],ERROR_BLOCKING:['Chưa thể tiếp tục','Không có thay đổi nào được thực hiện. Bạn có thể quay lại an toàn.','error'],OFFLINE:['Không có kết nối mạng','Các thay đổi chưa được gửi. Hãy kết nối lại để thử tiếp.',''],PERMISSION_REQUIRED:['Cần cho phép trên thiết bị','Bạn có thể xem lý do trước khi quyết định cho phép hoặc từ chối.',''],PERMISSION_DENIED:['Bạn chưa thể thực hiện thao tác này','Tài khoản của bạn chưa được phép thay đổi thông tin này.','error'],SESSION_EXPIRED:['Cần đăng nhập lại','Đăng nhập lại để tiếp tục. Thao tác trước đó chưa được ghi nhận.','error'],READ_ONLY:['Chỉ xem','Bạn có thể xem thông tin nhưng chưa thể thay đổi.',''],CONFIRMATION:['Kiểm tra trước khi tiếp tục','Xem lại người và thông tin bị ảnh hưởng trước khi xác nhận.',''],DESTRUCTIVE_CONFIRMATION:['Kiểm tra kỹ trước khi xác nhận','Hành động này có thể ngừng quyền truy cập của một người hoặc thiết bị.','error'],EMPTY:['Chưa có thông tin','Thông tin sẽ xuất hiện tại đây khi có nội dung phù hợp.','']};return map[s]||null}
function renderF001(){
  document.documentElement.dataset.visualReviewReady='true';
  const msg=stateMessage(state);
  const config={
    DEFAULT:{title:'Mọi thứ đã sẵn sàng',copy:'Ứng dụng đã kiểm tra xong trên thiết bị này. Bạn có thể tiếp tục khi sẵn sàng.',label:'Sẵn sàng trên thiết bị này',detail:'Chưa có thay đổi nào khi bạn chưa chọn tiếp tục',icon:'✓',heroIcon:'',cta:item.primary,secondary:item.secondary,tone:'success'},
    LOADING:{title:'Đang chuẩn bị trải nghiệm',copy:'Chúng tôi đang chuẩn bị để bạn có thể tiếp tục an toàn trên thiết bị này.',label:'Đang kiểm tra để tiếp tục',detail:'Vui lòng chờ trong giây lát',icon:'',heroIcon:'',cta:'Đang kiểm tra…',secondary:'Dừng và quay lại sau',tone:'loading'},
    SUCCESS:{title:'Đã chuẩn bị xong',copy:'Ứng dụng đã sẵn sàng để bạn tiếp tục.',label:'Kiểm tra đã hoàn tất',detail:'Bạn có thể tiếp tục khi sẵn sàng',icon:'✓',heroIcon:'✓',cta:item.primary,secondary:item.secondary,tone:'success'},
    ERROR_RECOVERABLE:{title:'Chưa thể hoàn tất',copy:'Kết nối vừa bị gián đoạn. Bạn có thể thử lại mà không mất thay đổi.',label:'Có thể thử lại',detail:'Chưa có thay đổi nào được thực hiện',icon:'↻',heroIcon:'↻',cta:'Thử lại',secondary:'Dùng ngoại tuyến',tone:'warning'},
    ERROR_BLOCKING:{title:'Chưa thể tiếp tục',copy:'Ứng dụng chưa thể hoàn tất bước kiểm tra trên thiết bị này.',label:'Cần thử lại',detail:'Chưa có thay đổi nào được thực hiện',icon:'!',heroIcon:'!',cta:'Thử lại',secondary:'Quay lại',tone:'error'},
    OFFLINE:{title:'Không có kết nối mạng',copy:'Một số nội dung có thể chưa sẵn sàng cho đến khi thiết bị kết nối lại.',label:'Thiết bị chưa kết nối mạng',detail:'Chưa có thay đổi nào được gửi',icon:'↯',heroIcon:'↯',cta:'Thử kết nối lại',secondary:'Dùng khi không có mạng',tone:'warning'},
    SESSION_EXPIRED:{title:'Bạn cần đăng nhập lại',copy:'Đăng nhập lại để tiếp tục. Thao tác trước đó chưa được ghi nhận.',label:'Cần đăng nhập lại',detail:'Thông tin chưa gửi vẫn chưa được xử lý',icon:'!',heroIcon:'◷',cta:'Đăng nhập lại',secondary:'Quay lại',tone:'error'},
    READ_ONLY:{title:'Đang ở chế độ chỉ xem',copy:'Bạn có thể xem nội dung hiện có nhưng chưa thể thực hiện thay đổi.',label:'Quyền chỉnh sửa chưa khả dụng',detail:'Mọi nội dung hiện có vẫn được giữ nguyên',icon:'i',heroIcon:'◉',cta:'Tiếp tục xem',secondary:'Quay lại',tone:'neutral'},
    REDUCED_MOTION:{title:'Mọi thứ đã sẵn sàng',copy:'Ứng dụng đã kiểm tra xong và giảm các chuyển động không cần thiết.',label:'Đã giảm chuyển động',detail:'Nội dung và thao tác vẫn được giữ nguyên',icon:'✓',heroIcon:'',cta:item.primary,secondary:item.secondary,tone:'success'},
    LARGE_TEXT:{title:'Mọi thứ đã sẵn sàng',copy:'Ứng dụng đã kiểm tra xong trên thiết bị này. Bạn có thể tiếp tục khi sẵn sàng.',label:'Chữ lớn đang được bật',detail:'Nội dung có thể cuộn và không bị cắt',icon:'✓',heroIcon:'',cta:item.primary,secondary:item.secondary,tone:'success'}
  };
  const view=config[state]||{title:msg?.[0]||'Mọi thứ đã sẵn sàng',copy:msg?.[1]||item.purpose,label:'Thông tin cần biết',detail:'Kiểm tra thông tin trước khi tiếp tục',icon:'i',cta:item.primary,secondary:item.secondary,tone:'neutral'};
  const stateClass=`state-${state.toLowerCase().replaceAll('_','-')}`;
  return `<article class="launch-screen ${stateClass}">
    <div class="launch-glow launch-glow-teal" aria-hidden="true"></div>
    <div class="launch-glow launch-glow-blue" aria-hidden="true"></div>
    <header class="launch-header">
      <span class="launch-kicker">ACTIVE PLAYBOOK</span>
      <span class="launch-step"><span class="launch-step-dot"></span> Khởi động an toàn</span>
    </header>
    <div class="launch-layout">
      <section class="portal-stage" aria-label="Active Playbook đang khởi động">
        <span class="spark spark-one" aria-hidden="true"></span>
        <span class="spark spark-two" aria-hidden="true"></span>
        <span class="spark spark-three" aria-hidden="true"></span>
        <div class="portal-card portal-card-back" aria-hidden="true"></div>
        <div class="portal-card portal-card-middle" aria-hidden="true"></div>
        <div class="portal-card portal-card-front">
          <img src="../../design/brand/active-playbook-lockup-vertical.png" alt="Active Playbook">
        </div>
        <div class="portal-orbit" aria-hidden="true"></div>
        ${view.heroIcon?`<span class="portal-state-symbol ${view.tone}" aria-hidden="true">${view.heroIcon}</span>`:''}
      </section>
      <div class="launch-details">
        <section class="launch-copy">
          <p class="launch-overline">CHẠM THẺ. MỞ THẾ GIỚI.</p>
          <h1>${view.title}</h1>
          <p>${view.copy}</p>
        </section>
        <section class="launch-status ${view.tone}" aria-live="polite">
          <span class="status-icon ${view.tone==='loading'?'is-loading':''}" aria-hidden="true">${view.icon}</span>
          <span><strong>${view.label}</strong><small>${view.detail}</small></span>
        </section>
        <div class="launch-actions">
          <a class="button primary ${view.tone==='loading'?'is-busy':''}" href="#" ${view.tone==='loading'?'aria-disabled="true"':''}>${view.cta}</a>
          <a class="launch-text-action" href="#">${view.secondary}</a>
        </div>
        <p class="launch-footnote">Bạn luôn có thể dừng tại đây và quay lại sau.</p>
      </div>
    </div>
  </article>`;
}

function renderF003(){
  document.documentElement.dataset.visualReviewReady='true';
  const allowedVariants=new Set(['spatial','editorial','portal']);
  const selectedVariant=allowedVariants.has(variant)?variant:'spatial';
  const config={
    DEFAULT:{title:'Chào mừng bạn',copy:'Đăng nhập để tiếp tục với không gian gia đình của bạn.',button:'Tiếp tục bằng khóa truy cập',note:'Email giúp ứng dụng chuẩn bị đúng bước xác minh tiếp theo.',tone:'default',key:'✓',form:true},
    LOADING:{title:'Đang chuẩn bị bước tiếp theo',copy:'Vui lòng chờ trong giây lát.',button:'Đang tiếp tục…',note:'Email giúp ứng dụng chuẩn bị đúng bước xác minh tiếp theo.',tone:'loading',key:'',form:true},
    SUCCESS:{title:'Thiết bị đã sẵn sàng',copy:'Bạn có thể tiếp tục với hướng dẫn xác minh trên thiết bị.',button:'Quay lại',note:'Bước tiếp theo chỉ bắt đầu khi bạn chọn tiếp tục trên thiết bị.',tone:'success',key:'✓',form:false},
    ERROR_RECOVERABLE:{title:'Chưa thể tiếp tục',copy:'Kết nối vừa bị gián đoạn. Email của bạn vẫn được giữ để thử lại.',button:'Thử lại',note:'Chưa có yêu cầu nào được hoàn tất.',tone:'warning',key:'↻',form:true,warning:'Chưa có yêu cầu nào được hoàn tất.'},
    ERROR_BLOCKING:{title:'Tạm thời chưa thể tiếp tục',copy:'Yêu cầu đang bị giới hạn. Hãy quay lại sau hoặc chọn trợ giúp.',button:'Quay lại',note:'Không có thay đổi nào được thực hiện.',tone:'error',key:'!',form:false},
    OFFLINE:{title:'Không có kết nối mạng',copy:'Hãy kết nối mạng để tiếp tục đăng nhập hoặc tạo tài khoản.',button:'Thử lại',note:'Chưa có yêu cầu nào được gửi.',tone:'warning',key:'↯',form:false},
    REDUCED_MOTION:{title:'Chào mừng bạn',copy:'Đăng nhập để tiếp tục với không gian gia đình của bạn.',button:'Tiếp tục bằng khóa truy cập',note:'Email giúp ứng dụng chuẩn bị đúng bước xác minh tiếp theo.',tone:'reduced',key:'✓',form:true},
    LARGE_TEXT:{title:'Chào mừng bạn',copy:'Đăng nhập để tiếp tục với không gian gia đình của bạn.',button:'Tiếp tục bằng khóa truy cập',note:'Email giúp ứng dụng chuẩn bị đúng bước xác minh tiếp theo.',tone:'large',key:'✓',form:true}
  };
  const view=config[state]||config.DEFAULT;
  const stateClass=`auth-state-${state.toLowerCase().replaceAll('_','-')}`;
  const loading=view.tone==='loading';
  const formContent=view.form?`<form class="auth-form ${view.tone}" action="#" novalidate>
      <label for="adult-email">Email của bạn</label>
      <div class="auth-input-wrap">
        <span class="auth-input-icon" aria-hidden="true">@</span>
        <input id="adult-email" name="email" type="email" inputmode="email" autocomplete="email" placeholder="ten@example.com" ${loading?'disabled':''}>
      </div>
      <p class="auth-field-note">${view.note}</p>
      <a class="auth-mode-switch" href="#">Chưa có tài khoản? Tạo tài khoản</a>
      <button class="auth-primary ${loading?'is-busy':''}" type="button" ${loading?'disabled':''}>${view.button}</button>
      <p class="auth-passkey-note">Khóa truy cập giúp thiết bị xác minh bạn mà không cần mật khẩu.</p>
      <button class="auth-secondary" type="button" ${loading?'disabled':''}>Dùng mã gửi qua email</button>
      ${view.warning?`<p class="auth-inline-note">${view.warning}</p>`:''}
    </form>`:`<section class="auth-result ${view.tone}">
      <span class="auth-result-icon" aria-hidden="true">${view.key}</span>
      <p>${view.note}</p>
      <button class="auth-primary" type="button">${view.button}</button>
    </section>`;
  return `<article class="auth-screen variant-${selectedVariant} ${stateClass}">
    <div class="auth-glow auth-glow-top" aria-hidden="true"></div>
    <div class="auth-glow auth-glow-bottom" aria-hidden="true"></div>
    <header class="auth-header">
      <a class="auth-back" href="#" aria-label="Quay lại">←</a>
      <img src="../../design/brand/active-playbook-lockup-horizontal.png" alt="Active Playbook">
      <span class="auth-header-space" aria-hidden="true"></span>
    </header>
    <section class="identity-stage" aria-label="Tài khoản người lớn">
      <div class="identity-orbit" aria-hidden="true"></div>
      <div class="identity-card identity-card-left" aria-hidden="true"><span></span></div>
      <div class="identity-card identity-card-right" aria-hidden="true"><span></span></div>
      <div class="identity-core" aria-hidden="true">
        <span class="identity-head"></span>
        <span class="identity-body"></span>
        <span class="identity-key ${view.tone}">${view.key}</span>
      </div>
      <span class="identity-spark identity-spark-a" aria-hidden="true"></span>
      <span class="identity-spark identity-spark-b" aria-hidden="true"></span>
    </section>
    <section class="auth-copy">
      <p class="auth-overline">DÀNH CHO NGƯỜI LỚN</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
    </section>
    ${formContent}
    <a class="auth-help" href="#">Tôi cần trợ giúp</a>
    <p class="auth-footnote">Bạn có thể dừng ở đây và quay lại sau.</p>
  </article>`;
}
function renderF004(){
  const config={
    DEFAULT:{title:'Tiếp tục bằng khóa truy cập',copy:'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn mà không cần nhập mật khẩu. Bạn luôn có thể hủy.',overline:'XÁC MINH TRÊN THIẾT BỊ',tone:'default',symbol:'✓',mode:'guide',first:'Chạm Tiếp tục',firstNote:'Chưa có thay đổi nào được thực hiện.',second:'Làm theo hướng dẫn của thiết bị',secondNote:'Thiết bị sẽ cho biết cách tiếp tục hoặc hủy.',primary:'Tiếp tục bằng khóa truy cập',secondary:'Dùng cách khác'},
    LOADING:{title:'Đang mở hướng dẫn trên thiết bị',copy:'Vui lòng làm theo hướng dẫn đang hiển thị trên thiết bị.',overline:'ĐANG CHỜ THIẾT BỊ',tone:'loading',symbol:'',mode:'status',status:'Thiết bị đang kiểm tra',statusNote:'Bạn có thể hủy ngay trên hướng dẫn của thiết bị.',primary:'Đang chờ thiết bị…',secondary:'Hủy'},
    SUCCESS:{title:'Bạn đã xác minh xong',copy:'Thiết bị đã xác nhận. Bạn có thể tiếp tục khi sẵn sàng.',overline:'ĐÃ XÁC NHẬN',tone:'success',symbol:'✓',mode:'status',status:'Đã hoàn tất trên thiết bị này',statusNote:'Ứng dụng không hiển thị hoặc lưu thông tin dùng để xác minh.',primary:'Tiếp tục',secondary:'Quay lại'},
    ERROR_RECOVERABLE:{title:'Chưa thể xác minh',copy:'Bước vừa rồi đã bị hủy hoặc gián đoạn. Bạn có thể thử lại.',overline:'CÓ THỂ THỬ LẠI',tone:'warning',symbol:'↻',mode:'status',status:'Chưa có thay đổi nào được thực hiện',statusNote:'Thử lại hoặc chọn một cách khác để tiếp tục.',primary:'Thử lại',secondary:'Dùng cách khác'},
    ERROR_BLOCKING:{title:'Khóa truy cập chưa dùng được',copy:'Thiết bị này hiện chưa thể xác minh bằng khóa truy cập.',overline:'CHƯA THỂ TIẾP TỤC',tone:'error',symbol:'!',mode:'status',status:'Bước xác minh đã dừng an toàn',statusNote:'Không có thay đổi nào được thực hiện.',primary:'Dùng cách khác',secondary:'Quay lại'},
    OFFLINE:{title:'Cần kết nối mạng',copy:'Hãy kết nối lại để bắt đầu xác minh.',overline:'KHÔNG CÓ KẾT NỐI MẠNG',tone:'offline',symbol:'↯',mode:'status',status:'Chưa có yêu cầu nào được gửi',statusNote:'Kết nối lại hoặc quay lại để chọn bước khác.',primary:'Thử kết nối lại',secondary:'Dùng cách khác'},
    PERMISSION_REQUIRED:{title:'Thiết bị cần bạn xác nhận',copy:'Ở bước tiếp theo, thiết bị sẽ cho bạn chọn tiếp tục hoặc hủy.',overline:'TRƯỚC KHI TIẾP TỤC',tone:'permission',symbol:'i',mode:'guide',first:'Mở hướng dẫn của thiết bị',firstNote:'Chỉ bắt đầu khi bạn chọn tiếp tục.',second:'Bạn luôn có thể hủy',secondNote:'Hủy sẽ không xác minh bạn.',primary:'Mở bước xác minh',secondary:'Để sau'},
    PERMISSION_DENIED:{title:'Thiết bị chưa cho phép tiếp tục',copy:'Bước xác minh đã bị từ chối hoặc đóng trước khi hoàn tất.',overline:'ĐÃ DỪNG AN TOÀN',tone:'denied',symbol:'!',mode:'status',status:'Không có thay đổi nào được thực hiện',statusNote:'Bạn có thể thử lại hoặc dùng cách khác.',primary:'Thử lại',secondary:'Dùng cách khác'},
    SESSION_EXPIRED:{title:'Bạn cần đăng nhập lại',copy:'Đăng nhập lại để bắt đầu một lần xác minh mới.',overline:'CẦN ĐĂNG NHẬP LẠI',tone:'expired',symbol:'◷',mode:'status',status:'Bước cũ sẽ không tiếp tục',statusNote:'Thao tác trước đó chưa được ghi nhận.',primary:'Đăng nhập lại',secondary:'Quay lại'},
    CONFIRMATION:{title:'Kiểm tra trước khi tiếp tục',copy:'Hãy chắc chắn đây là thiết bị bạn muốn dùng để xác minh.',overline:'KIỂM TRA TRƯỚC KHI MỞ',tone:'confirmation',symbol:'✓',mode:'guide',first:'Tiếp tục trên thiết bị này',firstNote:'Thiết bị sẽ hiển thị hướng dẫn tiếp theo.',second:'Chưa lưu thay đổi',secondNote:'Bạn vẫn có thể quay lại trước khi hoàn tất.',primary:'Xác nhận và tiếp tục',secondary:'Quay lại'},
    REDUCED_MOTION:{title:'Tiếp tục bằng khóa truy cập',copy:'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn; các chuyển động không cần thiết đã được giảm.',overline:'XÁC MINH TRÊN THIẾT BỊ',tone:'reduced',symbol:'✓',mode:'guide',first:'Chạm Tiếp tục',firstNote:'Chưa có thay đổi nào được thực hiện.',second:'Làm theo hướng dẫn của thiết bị',secondNote:'Nội dung và hành động vẫn được giữ nguyên.',primary:'Tiếp tục bằng khóa truy cập',secondary:'Dùng cách khác'},
    LARGE_TEXT:{title:'Tiếp tục bằng khóa truy cập',copy:'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn. Bạn có thể hủy và quay lại.',overline:'XÁC MINH TRÊN THIẾT BỊ',tone:'large',symbol:'✓',mode:'guide',first:'Chạm Tiếp tục',firstNote:'Chưa có thay đổi nào được thực hiện.',second:'Theo hướng dẫn của thiết bị',secondNote:'Bạn có thể tiếp tục hoặc hủy.',primary:'Tiếp tục bằng khóa truy cập',secondary:'Dùng cách khác'}
  };
  const view=config[state]||config.DEFAULT;
  const stateClass=`passkey-state-${state.toLowerCase().replaceAll('_','-')}`;
  const guide=view.mode==='guide'?`<section class="passkey-guide ${view.tone}" aria-label="Các bước tiếp theo">
      <div class="passkey-guide-row">
        <span class="passkey-guide-number">1</span>
        <span><strong>${view.first}</strong><small>${view.firstNote}</small></span>
      </div>
      <span class="passkey-guide-line" aria-hidden="true"></span>
      <div class="passkey-guide-row">
        <span class="passkey-guide-number">2</span>
        <span><strong>${view.second}</strong><small>${view.secondNote}</small></span>
      </div>
    </section>`:`<section class="passkey-status ${view.tone}" aria-live="polite">
      <span class="passkey-status-symbol" aria-hidden="true">${view.symbol}</span>
      <span><strong>${view.status}</strong><small>${view.statusNote}</small></span>
    </section>`;
  return `<article class="passkey-screen ${stateClass}">
    <div class="passkey-glow passkey-glow-top" aria-hidden="true"></div>
    <div class="passkey-glow passkey-glow-bottom" aria-hidden="true"></div>
    <header class="passkey-header">
      <a class="passkey-back" href="#" aria-label="Quay lại">←</a>
      <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
      <a class="passkey-help" href="#">Trợ giúp</a>
    </header>
    <section class="passkey-hero" aria-label="Xác minh bằng khóa truy cập trên thiết bị">
      <span class="passkey-orbit passkey-orbit-a" aria-hidden="true"></span>
      <span class="passkey-orbit passkey-orbit-b" aria-hidden="true"></span>
      <span class="passkey-spark passkey-spark-a" aria-hidden="true"></span>
      <span class="passkey-spark passkey-spark-b" aria-hidden="true"></span>
      <div class="passkey-device" aria-hidden="true">
        <span class="passkey-device-speaker"></span>
        <span class="passkey-device-wave wave-one"></span>
        <span class="passkey-device-wave wave-two"></span>
        <span class="passkey-device-wave wave-three"></span>
        <span class="passkey-keyhole"><i></i></span>
        <span class="passkey-device-home"></span>
      </div>
      <span class="passkey-check ${view.tone}" aria-hidden="true">${view.symbol}</span>
    </section>
    <section class="passkey-copy">
      <p class="passkey-overline">${view.overline}</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
    </section>
    ${guide}
    <div class="passkey-actions">
      <button class="passkey-primary ${view.tone==='loading'?'is-busy':''}" type="button" ${view.tone==='loading'?'disabled':''}>${view.primary} <span aria-hidden="true">${view.tone==='loading'?'':'→'}</span></button>
      <a class="passkey-secondary" href="#">${view.secondary}</a>
    </div>
  </article>`;
}
function renderF005(){
  const config={
    DEFAULT:{title:'Nhập mã trong email',copy:'Mã xác minh đã được gửi tới',overline:'XÁC MINH EMAIL',tone:'default',symbol:'@',mode:'form',fieldNote:'Mã chỉ dùng một lần.',primary:'Xác minh',primaryDisabled:true,footer:'timer'},
    LOADING:{title:'Đang xác minh mã',copy:'Vui lòng chờ trong khi yêu cầu được kiểm tra.',overline:'ĐANG XỬ LÝ',tone:'loading',symbol:'',mode:'status',status:'Yêu cầu đang được xác minh',statusNote:'Không đóng ứng dụng trong lúc xử lý.',primary:'Đang xác minh…',primaryDisabled:true,footer:'cancel'},
    SUCCESS:{title:'Email đã được xác minh',copy:'Mã đã được xác nhận. Bạn có thể tiếp tục khi sẵn sàng.',overline:'ĐÃ HOÀN TẤT',tone:'success',symbol:'✓',mode:'status',status:'Bước xác minh đã hoàn tất',statusNote:'Mã cũ không thể được dùng lại.',primary:'Tiếp tục',primaryDisabled:false,footer:'none'},
    ERROR_RECOVERABLE:{title:'Mã chưa hợp lệ',copy:'Mã có thể chưa đúng hoặc không còn hiệu lực. Hãy thử lại.',overline:'CÓ THỂ THỬ LẠI',tone:'warning',symbol:'↻',mode:'form',fieldNote:'Lần thử này chưa đăng nhập bạn vào ứng dụng.',primary:'Xác minh lại',primaryDisabled:true,footer:'resend'},
    ERROR_BLOCKING:{title:'Tạm thời chưa thể tiếp tục',copy:'Bạn đã thử quá nhiều lần. Hãy quay lại sau hoặc chọn trợ giúp.',overline:'TẠM DỪNG XÁC MINH',tone:'error',symbol:'!',mode:'status',status:'Bạn chưa được đăng nhập',statusNote:'Vui lòng chờ trước khi yêu cầu mã mới.',primary:'Quay lại',primaryDisabled:false,footer:'help'},
    OFFLINE:{title:'Cần kết nối mạng',copy:'Kết nối lại để gửi mã xác minh và tiếp tục.',overline:'KHÔNG CÓ KẾT NỐI MẠNG',tone:'offline',symbol:'↯',mode:'status',status:'Chưa có yêu cầu nào được gửi',statusNote:'Mã chưa được xác minh trên thiết bị này.',primary:'Thử kết nối lại',primaryDisabled:false,footer:'change'},
    REDUCED_MOTION:{title:'Nhập mã trong email',copy:'Mã xác minh đã được gửi tới',overline:'XÁC MINH EMAIL',tone:'reduced',symbol:'@',mode:'form',fieldNote:'Chuyển động đã giảm; nội dung và thao tác vẫn giữ nguyên.',primary:'Xác minh',primaryDisabled:true,footer:'timer'},
    LARGE_TEXT:{title:'Nhập mã trong email',copy:'Mã xác minh đã được gửi tới',overline:'XÁC MINH EMAIL',tone:'large',symbol:'@',mode:'form',fieldNote:'Mã chỉ dùng một lần.',primary:'Xác minh',primaryDisabled:true,footer:'timer'}
  };
  const view=config[state]||config.DEFAULT;
  const stateClass=`otp-state-${state.toLowerCase().replaceAll('_','-')}`;
  const content=view.mode==='form'?`<form class="otp-form ${view.tone}" action="#" novalidate>
      <label for="verification-code">Mã xác minh</label>
      <div class="otp-input-wrap">
        <span class="otp-input-icon" aria-hidden="true">•••</span>
        <input id="verification-code" name="verification-code" type="text" inputmode="numeric" autocomplete="one-time-code" aria-describedby="otp-note" placeholder="Nhập mã xác minh">
      </div>
      <p id="otp-note" class="otp-field-note"><span aria-hidden="true">${view.tone==='warning'?'!':'✓'}</span> ${view.fieldNote}</p>
      <button class="otp-primary" type="button" ${view.primaryDisabled?'disabled':''}>${view.primary} <span aria-hidden="true">→</span></button>
    </form>`:`<section class="otp-result ${view.tone}" aria-live="polite">
      <span class="otp-result-symbol" aria-hidden="true">${view.symbol}</span>
      <span><strong>${view.status}</strong><small>${view.statusNote}</small></span>
      <button class="otp-primary ${view.tone==='loading'?'is-busy':''}" type="button" ${view.primaryDisabled?'disabled':''}>${view.primary} <span aria-hidden="true">${view.tone==='loading'?'':'→'}</span></button>
    </section>`;
  const footer={
    timer:`<div class="otp-resend" aria-live="polite"><span>Chưa nhận được mã?</span><button type="button" disabled>Gửi lại sau <strong>01:48</strong></button></div>`,
    cancel:`<div class="otp-resend"><span>Yêu cầu đang được xử lý.</span><button type="button">Hủy</button></div>`,
    resend:`<div class="otp-resend"><span>Cần một mã mới?</span><button type="button">Gửi lại mã</button></div>`,
    help:`<div class="otp-resend"><span>Cần thêm trợ giúp?</span><button type="button">Tôi cần trợ giúp</button></div>`,
    change:`<div class="otp-resend"><span>Chưa gửi yêu cầu.</span><button type="button">Đổi email</button></div>`,
    none:''
  }[view.footer];
  return `<article class="otp-screen ${stateClass}">
    <div class="otp-glow otp-glow-top" aria-hidden="true"></div>
    <div class="otp-glow otp-glow-bottom" aria-hidden="true"></div>
    <header class="otp-header">
      <a class="otp-back" href="#" aria-label="Quay lại">←</a>
      <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
      <a class="otp-help" href="#">Trợ giúp</a>
    </header>
    <section class="otp-hero" aria-label="Mã xác minh được gửi qua email">
      <span class="otp-orbit otp-orbit-a" aria-hidden="true"></span>
      <span class="otp-orbit otp-orbit-b" aria-hidden="true"></span>
      <span class="otp-spark otp-spark-a" aria-hidden="true"></span>
      <span class="otp-spark otp-spark-b" aria-hidden="true"></span>
      <div class="otp-envelope" aria-hidden="true">
        <span class="otp-envelope-flap"></span>
        <span class="otp-letter">
          <i></i><i></i><i></i>
        </span>
        <span class="otp-seal ${view.tone}">${view.symbol}</span>
      </div>
      <span class="otp-signal otp-signal-one" aria-hidden="true"></span>
      <span class="otp-signal otp-signal-two" aria-hidden="true"></span>
      <span class="otp-signal otp-signal-three" aria-hidden="true"></span>
    </section>
    <section class="otp-copy">
      <p class="otp-overline">${view.overline}</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
      <div class="otp-recipient">
        <span>an***@example.test</span>
        ${view.tone==='loading'?'<span class="otp-recipient-wait">Đang kiểm tra</span>':'<a href="#">Đổi email</a>'}
      </div>
    </section>
    ${content}
    ${footer}
  </article>`;
}
function renderF006(){
  const config={
    DEFAULT:{overline:'LẤY LẠI QUYỀN TRUY CẬP',title:'Cùng tìm cách để bạn quay lại',copy:'Chúng tôi sẽ kiểm tra thông tin và hướng dẫn từng bước. Chưa có thay đổi nào khi bạn mới bắt đầu.',assuranceLabel:'Điều cần biết trước khi bắt đầu',assuranceTitle:'Bạn luôn kiểm soát',assuranceCopy:'Bạn sẽ biết điều cần làm ở mỗi bước và có thể dừng bất cứ lúc nào.',symbol:'✓',tone:'default',primary:'Bắt đầu',secondary:'Quay lại đăng nhập',footnote:'Bắt đầu ở đây chưa làm thay đổi thông tin tài khoản.',heroLabel:'Đường dẫn an toàn để quay lại tài khoản'},
    LOADING:{overline:'ĐANG CHUẨN BỊ',title:'Đang chuẩn bị bước tiếp theo',copy:'Vui lòng chờ trong giây lát. Thông tin tài khoản của bạn chưa thay đổi.',assuranceLabel:'Thông tin trong lúc chờ',assuranceTitle:'Chưa có thay đổi',assuranceCopy:'Bạn có thể quay lại đăng nhập nếu không muốn tiếp tục chờ.',symbol:'',tone:'loading',primary:'Đang chuẩn bị…',secondary:'Quay lại đăng nhập',footnote:'Bạn vẫn có thể rời màn hình trong lúc chờ.',heroLabel:'Đang chuẩn bị đường dẫn để quay lại tài khoản',disabled:true},
    SUCCESS:{overline:'ĐÃ HOÀN TẤT',title:'Bạn đã có thể quay lại',copy:'Bước xác minh đã hoàn tất. Bạn có thể tiếp tục vào ứng dụng khi sẵn sàng.',assuranceLabel:'Kết quả vừa hoàn tất',assuranceTitle:'Quyền truy cập đã sẵn sàng',assuranceCopy:'Nếu bạn không nhận ra thay đổi này, hãy chọn Trợ giúp trước khi tiếp tục.',symbol:'✓',tone:'success',primary:'Tiếp tục',secondary:'Trợ giúp',footnote:'Bạn luôn có thể dừng tại đây và kiểm tra lại.',heroLabel:'Đường dẫn quay lại tài khoản đã sẵn sàng'},
    ERROR_RECOVERABLE:{overline:'CÓ THỂ THỬ LẠI',title:'Chưa thể kiểm tra xong',copy:'Bước vừa rồi bị gián đoạn. Bạn có thể thử lại khi sẵn sàng.',assuranceLabel:'Kết quả lần thử vừa rồi',assuranceTitle:'Chưa có thay đổi',assuranceCopy:'Lần thử vừa rồi chưa làm thay đổi thông tin tài khoản.',symbol:'↻',tone:'warning',primary:'Thử lại',secondary:'Quay lại đăng nhập',footnote:'Bạn có thể dừng và quay lại sau.',heroLabel:'Đường dẫn quay lại đang chờ thử lại'},
    ERROR_BLOCKING:{overline:'TẠM DỪNG AN TOÀN',title:'Tạm thời chưa thể tiếp tục',copy:'Để bảo vệ thông tin, bước này đã dừng. Không có thay đổi nào được thực hiện.',assuranceLabel:'Điều bạn có thể làm tiếp',assuranceTitle:'Bạn có thể rời màn hình',assuranceCopy:'Quay lại đăng nhập hoặc chọn Trợ giúp nếu bạn cần hỗ trợ.',symbol:'!',tone:'error',primary:'Quay lại đăng nhập',secondary:'Trợ giúp',footnote:'Bạn có thể quay lại khi sẵn sàng.',heroLabel:'Đường dẫn quay lại đã dừng an toàn'},
    OFFLINE:{overline:'KHÔNG CÓ KẾT NỐI MẠNG',title:'Cần kết nối mạng để tiếp tục',copy:'Hãy kết nối lại rồi thử tiếp. Chưa có yêu cầu nào được gửi từ màn hình này.',assuranceLabel:'Thông tin khi mất kết nối',assuranceTitle:'Tài khoản vẫn được giữ nguyên',assuranceCopy:'Kết nối lại hoặc quay lại đăng nhập; bạn không cần thao tác liên tục.',symbol:'↯',tone:'offline',primary:'Thử kết nối lại',secondary:'Quay lại đăng nhập',footnote:'Bạn có thể quay lại sau khi thiết bị có mạng.',heroLabel:'Đường dẫn quay lại đang chờ kết nối mạng'},
    READ_ONLY:{overline:'CHỈ XEM HƯỚNG DẪN',title:'Hiện bạn chưa thể bắt đầu',copy:'Bạn có thể xem hướng dẫn, nhưng chưa thể thay đổi thông tin từ màn hình này.',assuranceLabel:'Phạm vi có thể thực hiện',assuranceTitle:'Thông tin vẫn được giữ nguyên',assuranceCopy:'Không có thao tác thay đổi nào đang được thực hiện.',symbol:'i',tone:'readonly',primary:'Quay lại đăng nhập',secondary:'Trợ giúp',footnote:'Trợ giúp có thể hướng dẫn bước an toàn tiếp theo.',heroLabel:'Đường dẫn quay lại hiện chỉ có thể xem'},
    CONFIRMATION:{overline:'KIỂM TRA TRƯỚC KHI TIẾP TỤC',title:'Bạn muốn tiếp tục tìm cách quay lại?',copy:'Bước tiếp theo sẽ hướng dẫn bạn xác minh thông tin. Tài khoản chưa thay đổi ở thời điểm này.',assuranceLabel:'Trước khi bạn quyết định',assuranceTitle:'Bạn vẫn có thể quay lại',assuranceCopy:'Chỉ tiếp tục khi bạn nhận ra yêu cầu này.',symbol:'→',tone:'confirmation',primary:'Tiếp tục',secondary:'Quay lại',footnote:'Chưa có thay đổi nào khi bạn chưa hoàn tất xác minh.',heroLabel:'Đường dẫn quay lại đang chờ bạn xác nhận'},
    REDUCED_MOTION:{overline:'LẤY LẠI QUYỀN TRUY CẬP',title:'Cùng tìm cách để bạn quay lại',copy:'Chúng tôi sẽ hướng dẫn từng bước với các chuyển động không cần thiết đã được giảm.',assuranceLabel:'Điều cần biết trước khi bắt đầu',assuranceTitle:'Nội dung và hành động vẫn giữ nguyên',assuranceCopy:'Bạn có thể dừng hoặc quay lại bất cứ lúc nào.',symbol:'✓',tone:'reduced',primary:'Bắt đầu',secondary:'Quay lại đăng nhập',footnote:'Bắt đầu ở đây chưa làm thay đổi thông tin tài khoản.',heroLabel:'Đường dẫn tĩnh để quay lại tài khoản'},
    LARGE_TEXT:{overline:'LẤY LẠI QUYỀN TRUY CẬP',title:'Cùng tìm cách để bạn quay lại',copy:'Chúng tôi sẽ kiểm tra thông tin và hướng dẫn từng bước.',assuranceLabel:'Điều cần biết trước khi bắt đầu',assuranceTitle:'Bạn luôn kiểm soát',assuranceCopy:'Bạn có thể dừng hoặc quay lại bất cứ lúc nào.',symbol:'✓',tone:'large',primary:'Bắt đầu',secondary:'Quay lại đăng nhập',footnote:'Chưa có thay đổi nào khi bạn mới bắt đầu.',heroLabel:'Đường dẫn an toàn để quay lại tài khoản'}
  };
  const view=config[state];
  if(!view){return renderNotReady()}
  const stateClass=`access-state-${state.toLowerCase().replaceAll('_','-')}`;
  return `<article class="access-screen ${stateClass} access-tone-${view.tone}" ${view.tone==='loading'?'aria-busy="true"':''}>
    <div class="access-glow access-glow-teal" aria-hidden="true"></div>
    <div class="access-glow access-glow-blue" aria-hidden="true"></div>
    <header class="access-header">
      <a class="access-back" href="#" aria-label="Quay lại đăng nhập">←</a>
      <img src="../../design/brand/active-playbook-lockup-horizontal.png" alt="Active Playbook">
      <a class="access-help" href="#">Trợ giúp</a>
    </header>

    <section class="access-hero" aria-label="${view.heroLabel}">
      <div class="access-horizon" aria-hidden="true"></div>
      <span class="access-orbit access-orbit-outer" aria-hidden="true"></span>
      <span class="access-orbit access-orbit-inner" aria-hidden="true"></span>
      <span class="access-waypoint access-waypoint-one" aria-hidden="true"></span>
      <span class="access-waypoint access-waypoint-two" aria-hidden="true"></span>
      <span class="access-waypoint access-waypoint-three" aria-hidden="true"></span>
      <span class="access-route access-route-one" aria-hidden="true"></span>
      <span class="access-route access-route-two" aria-hidden="true"></span>
      <div class="access-door" aria-hidden="true">
        <span class="access-door-light"></span>
        <span class="access-door-path"></span>
        <span class="access-door-step"></span>
      </div>
      <span class="access-arrival ${view.tone==='loading'?'is-loading':''}" aria-hidden="true">${view.symbol}</span>
      <span class="access-spark access-spark-one" aria-hidden="true"></span>
      <span class="access-spark access-spark-two" aria-hidden="true"></span>
    </section>

    <section class="access-copy">
      <p class="access-overline">${view.overline}</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
    </section>

    <section class="access-assurance" aria-label="${view.assuranceLabel}" ${state==='DEFAULT'||state==='REDUCED_MOTION'||state==='LARGE_TEXT'?'':'aria-live="polite"'}>
      <span class="access-assurance-icon" aria-hidden="true">${view.symbol||'•'}</span>
      <span>
        <strong>${view.assuranceTitle}</strong>
        <small>${view.assuranceCopy}</small>
      </span>
    </section>

    <div class="access-actions">
      <button class="access-primary ${view.disabled?'is-busy':''}" type="button" ${view.disabled?'disabled':''}>${view.primary} <span aria-hidden="true">${view.disabled?'':'→'}</span></button>
      <a class="access-secondary" href="#">${view.secondary}</a>
    </div>
    <p class="access-footnote">${view.footnote}</p>
  </article>`;
}
function renderF007(){
  const principles=[
    ['Chỉ điều cần thiết','Tên gọi là tùy chọn; nhóm tuổi và ngôn ngữ giúp điều chỉnh nội dung.'],
    ['Không dữ liệu nhạy cảm','Không yêu cầu ngày sinh chính xác, ảnh hoặc giọng nói.'],
    ['Không quảng cáo hành vi','Thông tin trong hồ sơ trẻ không được dùng để nhắm quảng cáo.']
  ];
  const config={
    DEFAULT:{
      overline:'MINH BẠCH NGAY TỪ ĐẦU',title:'Bạn luôn biết điều gì được dùng',
      copy:'Mỗi thông tin đều có mục đích rõ ràng. Bạn được xem trước khi đưa ra lựa chọn.',
      core:['Bạn','quyết định'],nodes:['Mục đích rõ','Vừa đủ','Xem lại'],details:principles,
      symbol:'✓',status:'Màn này chưa lưu thay đổi',primary:'Xem các lựa chọn',secondary:'Quay lại',
      footnote:'Bạn sẽ được xem mục đích trước khi quyết định.'
    },
    LOADING:{
      overline:'ĐANG CHUẨN BỊ',title:'Đang mở phần giải thích',
      copy:'Chúng tôi đang kiểm tra để bạn luôn xem đúng nội dung mới nhất.',
      core:['Đang','chuẩn bị'],nodes:['Đang mở','Đang kiểm tra','Chưa thay đổi'],
      details:[
        ['Đang lấy nội dung','Có thể mất vài giây.'],
        ['Chưa có lựa chọn nào','Không có thay đổi nào được ghi nhận trong lúc chờ.'],
        ['Bạn vẫn kiểm soát','Chỉ tiếp tục sau khi thông tin đã sẵn sàng.']
      ],
      symbol:'',status:'Đang chuẩn bị thông tin',primary:'Đang chuẩn bị',secondary:'Quay lại',disabled:true,
      footnote:'Không có lựa chọn nào được ghi nhận trong lúc chờ.'
    },
    SUCCESS:{
      overline:'THÔNG TIN ĐÃ SẴN SÀNG',title:'Bạn có thể xem từng lựa chọn',
      copy:'Mục đích của từng thông tin sẽ được giải thích trước khi bạn quyết định.',
      core:['Bạn','chọn sau'],nodes:['Đã sẵn sàng','Mục đích rõ','Chưa lưu'],details:principles,
      symbol:'✓',status:'Phần giải thích đã tải xong',primary:'Xem các lựa chọn',secondary:'Quay lại',
      footnote:'Chưa có lựa chọn nào được ghi nhận.'
    },
    ERROR_RECOVERABLE:{
      overline:'CHƯA TẢI ĐỦ THÔNG TIN',title:'Mình thử lại nhé?',
      copy:'Một phần giải thích chưa tải xong. Không có lựa chọn nào được ghi nhận.',
      core:['Chưa','thay đổi'],nodes:['Chưa tải đủ','Thử lại','Chưa gửi'],
      details:[
        ['Điều gì xảy ra','Kết nối bị gián đoạn khi đang lấy thông tin.'],
        ['Thông tin của bạn','Không có lựa chọn nào được gửi.'],
        ['Bạn có thể làm gì','Thử lại hoặc quay lại một cách an toàn.']
      ],
      symbol:'↻',status:'Có thể thử lại an toàn',primary:'Thử lại',secondary:'Quay lại',
      footnote:'Thử lại không làm thay đổi lựa chọn của bạn.'
    },
    ERROR_BLOCKING:{
      overline:'TẠM THỜI CHƯA THỂ MỞ',title:'Phần này chưa sẵn sàng',
      copy:'Chúng tôi đã dừng tại đây để không hiển thị thông tin thiếu hoặc cũ.',
      core:['Tạm','dừng'],nodes:['Chưa sẵn sàng','Quay lại','Trợ giúp'],
      details:[
        ['Không có thay đổi','Không có lựa chọn nào được ghi nhận.'],
        ['Bạn có thể quay lại','Các phần khác của ứng dụng vẫn giữ nguyên.'],
        ['Nếu cần hỗ trợ','Mở Trợ giúp để xem cách liên hệ.']
      ],
      symbol:'!',status:'Đã dừng an toàn',primary:'Quay lại',secondary:'Nhận trợ giúp',
      footnote:'Bạn có thể quay lại sau mà không mất lựa chọn.'
    },
    OFFLINE:{
      overline:'CẦN KẾT NỐI MẠNG',title:'Kết nối để xem thông tin mới nhất',
      copy:'Phần giải thích cần được cập nhật trước khi bạn xem các lựa chọn.',
      core:['Chưa','kết nối'],nodes:['Chưa kết nối','Chưa gửi','Thử lại'],
      details:[
        ['Không có gì được gửi','Màn này chưa ghi nhận lựa chọn.'],
        ['Vì sao cần kết nối','Bạn cần được xem đúng nội dung mới nhất.'],
        ['Khi mạng trở lại','Thử kết nối lại để tiếp tục.']
      ],
      symbol:'↯',status:'Đang chờ kết nối mạng',primary:'Thử kết nối lại',secondary:'Quay lại',
      footnote:'Không có lựa chọn nào được lưu khi chưa kết nối.'
    },
    SESSION_EXPIRED:{
      overline:'ĐĂNG NHẬP LẠI ĐỂ TIẾP TỤC',title:'Lần đăng nhập đã hết hạn',
      copy:'Đăng nhập lại để bảo vệ thông tin và tiếp tục từ bước xem giải thích.',
      core:['Cần','đăng nhập'],nodes:['Đã tạm dừng','Chưa lưu','Quay lại'],
      details:[
        ['Lựa chọn chưa được ghi nhận','Không có thay đổi nào được gửi.'],
        ['Thông tin vẫn được bảo vệ','Màn này đã dừng tại điểm an toàn.'],
        ['Cách tiếp tục','Đăng nhập lại rồi xem thông tin trước khi chọn.']
      ],
      symbol:'◷',status:'Đã tạm dừng an toàn',primary:'Đăng nhập lại',secondary:'Quay lại',
      footnote:'Sau khi đăng nhập, bạn vẫn được xem lại trước khi quyết định.'
    },
    READ_ONLY:{
      overline:'CHỈ XEM TRONG LÚC NÀY',title:'Bạn vẫn có thể đọc thông tin',
      copy:'Các nguyên tắc vẫn hiển thị đầy đủ, nhưng hiện chưa thể thay đổi lựa chọn.',
      core:['Chỉ','xem'],nodes:['Mục đích rõ','Không thay đổi','Xem lại'],details:principles,
      symbol:'i',status:'Chưa thể thay đổi trong lúc này',primary:'Tiếp tục xem',secondary:'Quay lại',
      footnote:'Xem thông tin không làm thay đổi lựa chọn hiện có.'
    },
    CONFIRMATION:{
      overline:'TRƯỚC KHI MỞ LỰA CHỌN',title:'Bạn muốn xem từng lựa chọn?',
      copy:'Màn tiếp theo sẽ giải thích mục đích của từng thông tin. Chưa có gì được lưu.',
      core:['Bạn','quyết định'],nodes:['Xem trước','Chọn sau','Chưa lưu'],
      details:[
        ['Bạn sắp làm gì','Mở phần giải thích chi tiết.'],
        ['Điều chưa xảy ra','Chưa có lựa chọn nào được ghi nhận.'],
        ['Bạn có thể dừng','Quay lại bất cứ lúc nào trước khi quyết định.']
      ],
      symbol:'→',status:'Chỉ chuyển sang bước xem thông tin',primary:'Mở phần lựa chọn',secondary:'Ở lại đây',
      footnote:'Mở phần tiếp theo không đồng nghĩa với chấp thuận.'
    },
    REDUCED_MOTION:{
      overline:'MINH BẠCH NGAY TỪ ĐẦU',title:'Bạn luôn biết điều gì được dùng',
      copy:'Mỗi thông tin đều có mục đích rõ ràng. Bạn được xem trước khi đưa ra lựa chọn.',
      core:['Bạn','quyết định'],nodes:['Mục đích rõ','Vừa đủ','Xem lại'],details:principles,
      symbol:'✓',status:'Màn này chưa lưu thay đổi',primary:'Xem các lựa chọn',secondary:'Quay lại',
      footnote:'Bạn sẽ được xem mục đích trước khi quyết định.'
    },
    LARGE_TEXT:{
      overline:'MINH BẠCH NGAY TỪ ĐẦU',title:'Bạn biết điều gì được dùng',
      copy:'Xem mục đích trước khi đưa ra lựa chọn.',
      core:['Bạn','quyết định'],nodes:['Mục đích rõ','Vừa đủ','Xem lại'],
      details:[
        ['Chỉ điều cần thiết','Tên gọi là tùy chọn.'],
        ['Không dữ liệu nhạy cảm','Không cần ngày sinh chính xác, ảnh hoặc giọng nói.'],
        ['Không quảng cáo hành vi','Hồ sơ trẻ không dùng để nhắm quảng cáo.']
      ],
      symbol:'✓',status:'Màn này chưa lưu thay đổi',primary:'Xem các lựa chọn',secondary:'Quay lại',
      footnote:'Bạn xem mục đích trước khi quyết định.'
    }
  };
  const view=config[state];
  if(!view){return renderNotReady()}
  document.documentElement.dataset.visualReviewReady='true';
  const stateClass=`consent-state-${state.toLowerCase().replaceAll('_','-')}`;
  return `<article class="consent-screen ${stateClass}">
    <div class="consent-glow consent-glow-teal" aria-hidden="true"></div>
    <div class="consent-glow consent-glow-blue" aria-hidden="true"></div>

    <header class="consent-header">
      <a class="consent-back" href="#" aria-label="Quay lại">←</a>
      <img src="../../design/brand/active-playbook-lockup-horizontal.png" alt="Active Playbook">
      <a class="consent-help" href="#">Trợ giúp</a>
    </header>

    <section class="consent-map" aria-label="Sơ đồ giúp bạn kiểm soát thông tin">
      <span class="consent-grid" aria-hidden="true"></span>
      <span class="consent-orbit consent-orbit-outer" aria-hidden="true"></span>
      <span class="consent-orbit consent-orbit-inner" aria-hidden="true"></span>
      <span class="consent-link consent-link-left" aria-hidden="true"></span>
      <span class="consent-link consent-link-right" aria-hidden="true"></span>
      <span class="consent-link consent-link-bottom" aria-hidden="true"></span>

      <div class="consent-core" aria-hidden="true">
        <span class="consent-core-ring"></span>
        <span class="consent-core-dot"></span>
        <strong>${view.core[0]}</strong>
        <small>${view.core[1]}</small>
      </div>

      <span class="consent-node consent-node-left" aria-hidden="true"><i>01</i><b>${view.nodes[0]}</b></span>
      <span class="consent-node consent-node-right" aria-hidden="true"><i>02</i><b>${view.nodes[1]}</b></span>
      <span class="consent-node consent-node-bottom" aria-hidden="true"><i>03</i><b>${view.nodes[2]}</b></span>
      <span class="consent-spark consent-spark-orange" aria-hidden="true"></span>
      <span class="consent-spark consent-spark-purple" aria-hidden="true"></span>
    </section>

    <section class="consent-copy">
      <p class="consent-overline">${view.overline}</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
    </section>

    <section class="consent-principles" aria-label="Thông tin cần biết trước khi tiếp tục">
      ${view.details.map((detail,index)=>`<div class="consent-principle">
        <span class="consent-principle-number" aria-hidden="true">${String(index+1).padStart(2,'0')}</span>
        <span><strong>${detail[0]}</strong><small>${detail[1]}</small></span>
      </div>`).join('')}
    </section>

    <div class="consent-status" aria-live="polite">
      <span class="${state==='LOADING'?'is-loading':''}" aria-hidden="true">${view.symbol}</span>
      <strong>${view.status}</strong>
    </div>

    <div class="consent-actions">
      <button class="consent-primary ${view.disabled?'is-busy':''}" type="button" ${view.disabled?'disabled aria-disabled="true"':''}>${view.primary} <span aria-hidden="true">${view.disabled?'':'→'}</span></button>
      <a class="consent-secondary" href="#">${view.secondary}</a>
    </div>
    <p class="consent-footnote">${view.footnote}</p>
  </article>`;
}
function renderF008(){
  if(state!=='DEFAULT'){return renderNotReady()}
  document.documentElement.dataset.visualReviewReady='true';
  return `<article class="household-screen">
    <div class="household-glow household-glow-teal" aria-hidden="true"></div>
    <div class="household-glow household-glow-blue" aria-hidden="true"></div>

    <header class="household-header">
      <a class="household-back" href="#" aria-label="Quay lại phần giải thích dữ liệu">←</a>
      <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
      <a class="household-help" href="#">Trợ giúp</a>
    </header>

    <section class="household-stage" aria-label="Minh họa một không gian chung cho gia đình">
      <span class="household-grid" aria-hidden="true"></span>
      <span class="household-orbit" aria-hidden="true"></span>
      <span class="household-link household-link-left" aria-hidden="true"></span>
      <span class="household-link household-link-right" aria-hidden="true"></span>
      <span class="household-member household-member-left" aria-hidden="true"><i></i></span>
      <span class="household-member household-member-right" aria-hidden="true"><i></i></span>
      <div class="household-home" aria-hidden="true">
        <span class="household-roof"></span>
        <span class="household-door"></span>
        <span class="household-window household-window-left"></span>
        <span class="household-window household-window-right"></span>
      </div>
      <span class="household-spark household-spark-orange" aria-hidden="true"></span>
      <span class="household-spark household-spark-purple" aria-hidden="true"></span>
    </section>

    <section class="household-copy">
      <p class="household-overline">BẮT ĐẦU GỌN GÀNG</p>
      <h1>Tạo không gian cho gia đình</h1>
      <p>Một nơi chung để người lớn quản lý thẻ và hồ sơ. Bước này chưa tạo hồ sơ cho bé.</p>
    </section>

    <form class="household-form" aria-label="Thông tin cho không gian gia đình">
      <div class="household-field-heading">
        <label for="household-name">Tên hiển thị</label>
        <span>Không bắt buộc</span>
      </div>
      <div class="household-input-wrap">
        <span aria-hidden="true">⌂</span>
        <input id="household-name" name="household-name" type="text" placeholder="Ví dụ: Nhà Hoa Nắng" autocomplete="off">
      </div>

      <div class="household-settings" role="group" aria-label="Khu vực và ngôn ngữ">
        <div class="household-setting">
          <span aria-hidden="true">◎</span>
          <span><small>Khu vực</small><strong>Việt Nam</strong></span>
        </div>
        <div class="household-setting">
          <span aria-hidden="true">A</span>
          <span><small>Ngôn ngữ</small><strong>Tiếng Việt</strong></span>
        </div>
      </div>
    </form>

    <section class="household-assurance" aria-label="Điều sẽ xảy ra khi tiếp tục">
      <span class="household-assurance-icon" aria-hidden="true">✓</span>
      <span>
        <strong>Bạn sẽ quản lý không gian này trước tiên</strong>
        <small>Chưa có hồ sơ trẻ hoặc lời mời nào được tạo ở bước này.</small>
      </span>
    </section>

    <div class="household-actions">
      <button class="household-primary" type="button">Tạo không gian gia đình <span aria-hidden="true">→</span></button>
      <a class="household-secondary" href="#">Quay lại</a>
    </div>
  </article>`;
}
function renderNotReady(){document.documentElement.dataset.visualReviewReady='false';return `<main class="user-copy-blocked" role="status">
  <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
  <p class="user-copy-blocked-kicker">BẢN THIẾT KẾ ĐANG ĐƯỢC HOÀN THIỆN</p>
  <h1>Nội dung này chưa sẵn sàng để xem</h1>
  <p>Hướng dẫn sẽ xuất hiện khi bản thiết kế riêng của màn hình được hoàn thành.</p>
</main>`}
if(!item){app.innerHTML=renderNotReady()}else{document.body.classList.toggle('large-text',state==='LARGE_TEXT');document.body.classList.toggle('reduced-motion',state==='REDUCED_MOTION');if(id==='F-001'){app.innerHTML=renderF001()}else if(id==='F-003'){app.innerHTML=renderF003()}else if(id==='F-004'){app.innerHTML=renderF004()}else if(id==='F-005'){app.innerHTML=renderF005()}else if(id==='F-006'){app.innerHTML=renderF006()}else if(id==='F-007'){app.innerHTML=renderF007()}else if(id==='F-008'){app.innerHTML=renderF008()}else if(id==='F-009'){app.innerHTML=renderF009()}else if(id==='F-010'){app.innerHTML=window.renderF010(state,item)}else if(id==='F-037'){app.innerHTML=renderF037()}else if(id==='F-038'){app.innerHTML=renderF038()}else if(id==='F-039'){app.innerHTML=renderF039()}else if(id==='F-040'){app.innerHTML=window.renderF040(state,item)}else if(id==='F-041'){app.innerHTML=window.renderF041(state,item)}else if(id==='F-042'){app.innerHTML=window.renderF042()}else if(id==='F-043'){app.innerHTML=window.renderF043()}else if(id==='F-044'){app.innerHTML=window.renderF044()}else if(id==='F-051'){app.innerHTML=window.renderF051()}else{app.innerHTML=renderNotReady()}}
