/* Dedicated deterministic BA renderer for F-039. No network or production data. */
function renderF039(){
  const config={
    DEFAULT:{
      overline:'QUYỀN RÕ RÀNG',title:'Quyền của Mai An',
      copy:'Xem người này có thể làm gì và những hồ sơ trẻ được xem trước khi thay đổi.',
      tone:'default',symbol:'✓',mode:'editor',selected:'caregiver',primary:'Lưu thay đổi',secondary:'Quay lại',disabled:true,
      status:'Chưa có thay đổi nào',statusCopy:'Quyền hiện tại của Mai An vẫn được giữ nguyên.',heroLabel:'Quyền hiện tại của Mai An trong gia đình'
    },
    LOADING:{
      overline:'ĐANG MỞ THÔNG TIN',title:'Đang lấy quyền mới nhất',
      copy:'Vui lòng chờ trong khi thông tin của thành viên được cập nhật.',
      tone:'loading',symbol:'',mode:'loading',primary:'Đang cập nhật…',secondary:'Quay lại',disabled:true,
      status:'Chưa thể chỉnh sửa trong lúc này',statusCopy:'Không có thay đổi nào được gửi khi đang chờ.',heroLabel:'Đang chuẩn bị thông tin quyền của thành viên'
    },
    SUCCESS:{
      overline:'THAY ĐỔI ĐÃ ĐƯỢC LƯU',title:'Mai An giờ là Đồng quản lý',
      copy:'Quyền mới đã có hiệu lực. Mai An có thể quản lý thành viên và hồ sơ được chia sẻ.',
      tone:'success',symbol:'✓',mode:'result',selected:'coadmin',primary:'Xong',secondary:'Xem quyền hiện tại',
      status:'Đã ghi nhận thay đổi',statusCopy:'Các lần đăng nhập đang dùng sẽ nhận quyền mới khi được kiểm tra lại.',heroLabel:'Quyền mới của Mai An đã được ghi nhận'
    },
    ERROR_RECOVERABLE:{
      overline:'THÔNG TIN VỪA THAY ĐỔI',title:'Hãy xem bản mới nhất trước',
      copy:'Một người khác vừa cập nhật quyền của Mai An. Tải lại thông tin rồi thực hiện lựa chọn của bạn.',
      tone:'warning',symbol:'↻',mode:'result',selected:'caregiver',primary:'Tải thông tin mới',secondary:'Quay lại',
      status:'Thay đổi của bạn chưa được lưu',statusCopy:'Quyền đã có trước đó vẫn giữ nguyên.',heroLabel:'Thông tin quyền cần được tải lại'
    },
    ERROR_BLOCKING:{
      overline:'ĐÃ DỪNG AN TOÀN',title:'Chưa thể lưu thay đổi',
      copy:'Hệ thống chưa thể ghi nhận đầy đủ việc thay đổi quyền. Bạn có thể quay lại và thử sau.',
      tone:'blocking',symbol:'!',mode:'blocked',primary:'Quay lại',secondary:'Nhận trợ giúp',
      status:'Không có quyền nào được thay đổi',statusCopy:'Mai An vẫn có quyền như trước khi bạn bắt đầu.',heroLabel:'Việc thay đổi quyền đã dừng an toàn'
    },
    OFFLINE:{
      overline:'KHÔNG CÓ KẾT NỐI MẠNG',title:'Đang xem thông tin đã lưu',
      copy:'Bạn có thể xem quyền gần nhất. Hãy kết nối lại trước khi thay đổi hoặc ngừng quyền truy cập.',
      tone:'offline',symbol:'↯',mode:'readonly',selected:'caregiver',primary:'Thử kết nối lại',secondary:'Quay lại',
      status:'Chưa thể gửi thay đổi',statusCopy:'Thông tin bên dưới có thể chưa phản ánh cập nhật mới.',heroLabel:'Quyền gần nhất được lưu trên thiết bị'
    },
    PERMISSION_REQUIRED:{
      overline:'BẢO VỆ THAY ĐỔI QUAN TRỌNG',title:'Xác nhận lại để tiếp tục',
      copy:'Thay đổi quyền có thể ảnh hưởng đến thông tin gia đình. Hãy xác nhận lại là bạn trước khi tiếp tục.',
      tone:'verify',symbol:'◇',mode:'verify',primary:'Xác nhận lại',secondary:'Hủy thay đổi',
      status:'Thay đổi đang được giữ lại',statusCopy:'Chưa có quyền nào được thay đổi trước khi bạn xác nhận.',heroLabel:'Bước xác nhận trước khi thay đổi quyền'
    },
    PERMISSION_DENIED:{
      overline:'THÔNG TIN ĐƯỢC BẢO VỆ',title:'Bạn chưa thể quản lý thành viên này',
      copy:'Tài khoản đang dùng không được phép xem hoặc thay đổi quyền của người này.',
      tone:'denied',symbol:'!',mode:'blocked',primary:'Quay lại',secondary:'Nhận trợ giúp',
      status:'Thông tin thành viên không được hiển thị',statusCopy:'Không có dữ liệu hoặc quyền nào được thay đổi.',heroLabel:'Thông tin thành viên đang được bảo vệ'
    },
    SESSION_EXPIRED:{
      overline:'CẦN ĐĂNG NHẬP LẠI',title:'Lần đăng nhập đã hết hạn',
      copy:'Đăng nhập lại để bảo vệ thông tin và tiếp tục quản lý quyền của thành viên.',
      tone:'expired',symbol:'◷',mode:'blocked',primary:'Đăng nhập lại',secondary:'Quay lại',
      status:'Thông tin thành viên đã được ẩn',statusCopy:'Không có thay đổi nào được ghi nhận.',heroLabel:'Thông tin thành viên đang được bảo vệ'
    },
    READ_ONLY:{
      overline:'QUYỀN CỦA BẠN',title:'Bạn chỉ có thể xem thông tin này',
      copy:'Quyền hiện tại của Mai An được hiển thị bên dưới, nhưng tài khoản đang dùng chưa thể thay đổi.',
      tone:'readonly',symbol:'i',mode:'readonly',selected:'caregiver',primary:'Quay lại',secondary:'Nhận trợ giúp',
      status:'Đang xem ở chế độ chỉ đọc',statusCopy:'Không có điều khiển thay đổi hoặc thu hồi trên màn này.',heroLabel:'Thông tin quyền chỉ được phép xem'
    },
    CONFIRMATION:{
      overline:'XEM LẠI TRƯỚC KHI LƯU',title:'Đổi thành Đồng quản lý?',
      copy:'Mai An sẽ có thể quản lý thành viên và hồ sơ trong gia đình. Quyền sở hữu không thay đổi.',
      tone:'confirm',symbol:'→',mode:'confirm',selected:'coadmin',primary:'Xác nhận thay đổi',secondary:'Quay lại chỉnh sửa',
      status:'Từ Người chăm sóc sang Đồng quản lý',statusCopy:'Hồ sơ trẻ đang được xem vẫn giữ nguyên.',heroLabel:'So sánh quyền trước và sau khi thay đổi'
    },
    DESTRUCTIVE_CONFIRMATION:{
      overline:'XÁC NHẬN NGỪNG TRUY CẬP',title:'Ngừng quyền của Mai An?',
      copy:'Mai An sẽ không thể mở nội dung gia đình hoặc xem hồ sơ trẻ đã được chia sẻ.',
      tone:'destructive',symbol:'!',mode:'destructive',selected:'caregiver',primary:'Ngừng quyền truy cập',secondary:'Giữ nguyên quyền',
      status:'Thay đổi chỉ xảy ra sau khi bạn xác nhận',statusCopy:'Tài khoản của Mai An không bị xóa và dữ liệu gia đình vẫn được giữ nguyên.',heroLabel:'Tác động của việc ngừng quyền truy cập'
    },
    REDUCED_MOTION:{
      overline:'QUYỀN RÕ RÀNG',title:'Quyền của Mai An',
      copy:'Xem người này có thể làm gì và những hồ sơ trẻ được xem trước khi thay đổi.',
      tone:'reduced',symbol:'✓',mode:'editor',selected:'caregiver',primary:'Lưu thay đổi',secondary:'Quay lại',disabled:true,
      status:'Đã giảm chuyển động',statusCopy:'Nội dung, quyền và các hành động vẫn được giữ nguyên.',heroLabel:'Quyền hiện tại của Mai An trong gia đình'
    },
    LARGE_TEXT:{
      overline:'QUYỀN CỦA THÀNH VIÊN',title:'Quyền của Mai An',
      copy:'Xem việc Mai An có thể làm và hồ sơ trẻ được xem trước khi thay đổi.',
      tone:'large',symbol:'✓',mode:'editor',selected:'caregiver',primary:'Lưu thay đổi',secondary:'Quay lại',disabled:true,
      status:'Chưa có thay đổi nào',statusCopy:'Cuộn để xem đầy đủ. Quyền hiện tại vẫn được giữ nguyên.',heroLabel:'Quyền hiện tại của Mai An trong gia đình'
    }
  };
  const view=config[state];
  if(!view){return renderNotReady()}
  document.documentElement.dataset.visualReviewReady='true';
  const stateClass=`member-detail-state-${state.toLowerCase().replaceAll('_','-')}`;
  const memberSummary=`<section class="member-detail-person" aria-label="Thông tin thành viên">
    <span class="member-detail-avatar" aria-hidden="true">MA</span>
    <span><strong>Mai An</strong><small>${view.selected==='coadmin'?'Đồng quản lý':'Người chăm sóc'} · Đang tham gia</small></span>
  </section>`;
  const option=(key,title,detail)=>`<label class="member-detail-option ${view.selected===key?'is-selected':''}">
    <input type="radio" name="member-access" ${view.selected===key?'checked':''} ${view.mode!=='editor'?'disabled':''}>
    <span class="member-detail-radio" aria-hidden="true"></span>
    <span><strong>${title}</strong><small>${detail}</small></span>
  </label>`;
  const editor=`${memberSummary}<section class="member-detail-card" aria-label="Chọn quyền trong gia đình">
    <div class="member-detail-section-heading"><span><small>Quyền trong gia đình</small><strong>Chọn một mức phù hợp</strong></span><em>1 lựa chọn</em></div>
    ${option('caregiver','Người chăm sóc','Dùng nội dung và xem những hồ sơ được chia sẻ.')}
    ${option('coadmin','Đồng quản lý','Quản lý thành viên và hồ sơ, không đổi quyền sở hữu.')}
    <a class="member-detail-scope" href="#" aria-label="Điều chỉnh những hồ sơ trẻ Mai An được xem">
      <span aria-hidden="true">◎</span><span><strong>Hồ sơ trẻ được xem</strong><small>1 hồ sơ đã được chia sẻ</small></span><b>Điều chỉnh</b>
    </a>
  </section>`;
  const result=`${memberSummary}<section class="member-detail-impact ${view.tone}" aria-live="polite">
    <span class="member-detail-impact-symbol" aria-hidden="true">${view.symbol}</span>
    <span><strong>${view.status}</strong><small>${view.statusCopy}</small></span>
  </section>`;
  const confirm=`${memberSummary}<section class="member-detail-comparison" aria-label="Quyền trước và sau khi thay đổi">
    <div><small>Trước</small><strong>Người chăm sóc</strong><span>Dùng nội dung được chia sẻ</span></div>
    <i aria-hidden="true">→</i>
    <div><small>Sau</small><strong>Đồng quản lý</strong><span>Quản lý thành viên và hồ sơ</span></div>
  </section>`;
  const destructive=`${memberSummary}<section class="member-detail-danger" aria-label="Điều sẽ xảy ra nếu ngừng quyền truy cập">
    <div><span aria-hidden="true">×</span><p><strong>Dừng quyền ngay sau khi xác nhận</strong><small>Mai An không thể tiếp tục mở nội dung gia đình.</small></p></div>
    <div><span aria-hidden="true">✓</span><p><strong>Dữ liệu gia đình vẫn được giữ nguyên</strong><small>Hồ sơ trẻ và nội dung đã sở hữu không bị xóa.</small></p></div>
  </section>`;
  const loading=`<section class="member-detail-loading" aria-label="Đang lấy thông tin thành viên">
    <span></span><p><i></i><b></b></p>
    ${[1,2,3].map(()=>`<div><i></i><p><b></b><em></em></p></div>`).join('')}
  </section>`;
  const blocked=`<section class="member-detail-blocked ${view.tone}" aria-live="polite">
    <span aria-hidden="true">${view.symbol}</span><p><strong>${view.status}</strong><small>${view.statusCopy}</small></p>
  </section>`;
  const content=view.mode==='loading'?loading:
    view.mode==='blocked'||view.mode==='verify'?blocked:
    view.mode==='confirm'?confirm:
    view.mode==='destructive'?destructive:
    view.mode==='result'?result:editor;
  const showAssurance=!['loading','blocked','verify','result','confirm','destructive'].includes(view.mode);
  return `<article class="member-detail-screen ${stateClass}">
    <div class="member-detail-glow member-detail-glow-teal" aria-hidden="true"></div>
    <div class="member-detail-glow member-detail-glow-blue" aria-hidden="true"></div>
    <header class="member-detail-header">
      <a class="member-detail-back" href="#" aria-label="Quay lại danh sách thành viên">←</a>
      <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
      <a class="member-detail-help" href="#">Trợ giúp</a>
    </header>
    <section class="member-detail-stage" aria-label="${view.heroLabel}">
      <span class="member-detail-orbit member-detail-orbit-outer" aria-hidden="true"></span>
      <span class="member-detail-orbit member-detail-orbit-inner" aria-hidden="true"></span>
      <span class="member-detail-node member-detail-node-left" aria-hidden="true"><i>1</i><b>hồ sơ</b></span>
      <span class="member-detail-node member-detail-node-right" aria-hidden="true"><i>2</i><b>lựa chọn</b></span>
      <span class="member-detail-portrait" aria-hidden="true"><i></i><b></b><em>MA</em></span>
      <span class="member-detail-stage-symbol ${view.tone} ${state==='LOADING'?'is-loading':''}" aria-hidden="true">${view.symbol}</span>
    </section>
    <section class="member-detail-copy">
      <p class="member-detail-overline">${view.overline}</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
    </section>
    ${content}
    ${showAssurance?`<section class="member-detail-assurance ${view.tone}" aria-live="polite"><span aria-hidden="true">${view.symbol}</span><span><strong>${view.status}</strong><small>${view.statusCopy}</small></span></section>`:''}
    <div class="member-detail-actions">
      <button class="member-detail-primary ${view.disabled?'is-disabled':''} ${view.mode==='destructive'?'is-destructive':''}" type="button" ${view.disabled?'disabled aria-disabled="true"':''}>${view.primary}<span aria-hidden="true">${view.disabled?'':'→'}</span></button>
      <a class="member-detail-secondary" href="#">${view.secondary}</a>
    </div>
    <p class="member-detail-footnote">Bạn luôn được xem lại trước khi một thay đổi được ghi nhận.</p>
  </article>`;
}
