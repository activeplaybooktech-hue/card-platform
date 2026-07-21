/* Dedicated deterministic BA renderer for F-040. No network or production data. */
window.renderF040=function renderF040(currentState){
  const children=[
    {id:'may',initial:'M',name:'Bé Mây',detail:'Nhóm tuổi 3–4 · Tiếng Việt',selected:true},
    {id:'nang',initial:'N',name:'Bé Nắng',detail:'Nhóm tuổi 4–5 · Tiếng Việt',selected:false},
    {id:'soc',initial:'S',name:'Bé Sóc',detail:'Nhóm tuổi 2–3 · Tiếng Việt',selected:false}
  ];
  const config={
    DEFAULT:{
      eyebrow:'CHIA SẺ CÓ CHỦ ĐÍCH',title:'Mai An được xem hồ sơ nào?',
      copy:'Chọn từng hồ sơ trẻ phù hợp. Những hồ sơ không được chọn vẫn giữ riêng tư.',
      tone:'default',symbol:'✓',mode:'edit',primary:'Lưu thay đổi',secondary:'Hủy',
      notice:'Đang chọn 1 trong 3 hồ sơ',noticeCopy:'Chỉ những lựa chọn bạn lưu mới có hiệu lực.',
      heroLabel:'Mai An được kết nối với một hồ sơ trẻ'
    },
    LOADING:{
      eyebrow:'ĐANG MỞ DANH SÁCH',title:'Đang lấy hồ sơ mới nhất',
      copy:'Vui lòng chờ trong khi những hồ sơ có thể chia sẻ được cập nhật.',
      tone:'loading',symbol:'',mode:'loading',primary:'Đang cập nhật…',secondary:'Hủy',disabled:true,
      notice:'Chưa thể thay đổi lúc này',noticeCopy:'Không có lựa chọn nào được gửi trong khi đang chờ.',
      heroLabel:'Đang chuẩn bị danh sách hồ sơ trẻ'
    },
    EMPTY:{
      eyebrow:'CHƯA CÓ HỒ SƠ TRẺ',title:'Chưa có hồ sơ để chia sẻ',
      copy:'Bạn có thể tạo hồ sơ tối thiểu cho bé trước, rồi quay lại chọn người được xem.',
      tone:'empty',symbol:'+',mode:'empty',primary:'Tạo hồ sơ cho bé',secondary:'Quay lại',
      notice:'Mai An chưa được xem hồ sơ nào',noticeCopy:'Không có quyền nào thay đổi trên màn hình này.',
      heroLabel:'Chưa có hồ sơ trẻ để kết nối với Mai An'
    },
    SUCCESS:{
      eyebrow:'ĐÃ LƯU THAY ĐỔI',title:'Mai An được xem 2 hồ sơ',
      copy:'Bé Mây và Bé Nắng hiện nằm trong danh sách được chia sẻ với Mai An.',
      tone:'success',symbol:'✓',mode:'success',primary:'Xong',secondary:'Xem lại',
      notice:'Thay đổi đã được ghi nhận',noticeCopy:'Bé Sóc vẫn không được chia sẻ với Mai An.',
      heroLabel:'Mai An được kết nối với hai hồ sơ trẻ'
    },
    ERROR_RECOVERABLE:{
      eyebrow:'CHƯA THỂ LƯU',title:'Danh sách vừa thay đổi',
      copy:'Có thông tin mới hơn trong gia đình. Hãy tải lại danh sách rồi chọn lại nếu cần.',
      tone:'warning',symbol:'↻',mode:'readonly',primary:'Tải lại danh sách',secondary:'Hủy',
      notice:'Lựa chọn vừa rồi chưa được lưu',noticeCopy:'Quyền hiện tại của Mai An vẫn giữ nguyên.',
      heroLabel:'Danh sách hồ sơ cần được tải lại'
    },
    ERROR_BLOCKING:{
      eyebrow:'ĐÃ DỪNG AN TOÀN',title:'Tạm thời chưa thể mở hồ sơ',
      copy:'Chúng tôi chưa thể xác nhận thông tin gia đình nên không hiển thị danh sách.',
      tone:'blocking',symbol:'!',mode:'blocked',primary:'Quay lại',secondary:'Nhận trợ giúp',
      notice:'Không có thay đổi nào được thực hiện',noticeCopy:'Bạn có thể quay lại sau hoặc mở phần trợ giúp.',
      heroLabel:'Danh sách hồ sơ đang được bảo vệ'
    },
    OFFLINE:{
      eyebrow:'KHÔNG CÓ KẾT NỐI MẠNG',title:'Đang xem lựa chọn đã lưu',
      copy:'Bạn có thể xem danh sách gần nhất. Hãy kết nối lại trước khi thay đổi hồ sơ được chia sẻ.',
      tone:'offline',symbol:'↯',mode:'readonly',primary:'Thử kết nối lại',secondary:'Quay lại',
      notice:'Chưa thể gửi thay đổi',noticeCopy:'Mai An vẫn chỉ được xem Bé Mây.',
      heroLabel:'Danh sách hồ sơ chưa kết nối mạng'
    },
    PERMISSION_DENIED:{
      eyebrow:'THÔNG TIN ĐƯỢC BẢO VỆ',title:'Bạn chưa thể quản lý danh sách này',
      copy:'Tài khoản đang dùng chưa được phép xem hoặc thay đổi hồ sơ chia sẻ với Mai An.',
      tone:'denied',symbol:'!',mode:'blocked',primary:'Quay lại',secondary:'Nhận trợ giúp',
      notice:'Danh sách hồ sơ đã được ẩn',noticeCopy:'Không có quyền hoặc dữ liệu nào được thay đổi.',
      heroLabel:'Danh sách hồ sơ đang được bảo vệ'
    },
    SESSION_EXPIRED:{
      eyebrow:'CẦN ĐĂNG NHẬP LẠI',title:'Lần đăng nhập đã hết hạn',
      copy:'Đăng nhập lại để bảo vệ thông tin và tiếp tục quản lý hồ sơ được chia sẻ.',
      tone:'expired',symbol:'◷',mode:'blocked',primary:'Đăng nhập lại',secondary:'Quay lại',
      notice:'Danh sách hồ sơ đã được ẩn',noticeCopy:'Lựa chọn chưa lưu đã được bỏ và quyền hiện tại vẫn giữ nguyên.',
      heroLabel:'Danh sách hồ sơ đang chờ đăng nhập lại'
    },
    READ_ONLY:{
      eyebrow:'QUYỀN CỦA BẠN',title:'Bạn có thể xem danh sách này',
      copy:'Mai An đang được xem Bé Mây. Tài khoản của bạn chưa thể thay đổi lựa chọn.',
      tone:'readonly',symbol:'i',mode:'readonly',primary:'Quay lại',secondary:'Nhận trợ giúp',
      notice:'Danh sách đang ở chế độ chỉ xem',noticeCopy:'Không có quyền nào được thay đổi trên màn hình này.',
      heroLabel:'Mai An được kết nối với một hồ sơ trẻ'
    },
    CONFIRMATION:{
      eyebrow:'KIỂM TRA TRƯỚC KHI LƯU',title:'Chia sẻ thêm Bé Nắng?',
      copy:'Xem lại thay đổi để chắc chắn Mai An chỉ thấy những hồ sơ bạn đã chọn.',
      tone:'confirm',symbol:'✓',mode:'confirm',primary:'Xác nhận và lưu',secondary:'Chỉnh lại',
      notice:'Bé Mây vẫn được chia sẻ',noticeCopy:'Bé Sóc vẫn giữ riêng tư và không có thay đổi.',
      heroLabel:'Xác nhận hai hồ sơ được chia sẻ với Mai An'
    },
    REDUCED_MOTION:{
      eyebrow:'CHIA SẺ CÓ CHỦ ĐÍCH',title:'Mai An được xem hồ sơ nào?',
      copy:'Chọn từng hồ sơ trẻ phù hợp. Những hồ sơ không được chọn vẫn giữ riêng tư.',
      tone:'reduced',symbol:'✓',mode:'edit',primary:'Lưu thay đổi',secondary:'Hủy',
      notice:'Đang chọn 1 trong 3 hồ sơ',noticeCopy:'Hiệu ứng đã được giảm; nội dung và lựa chọn không đổi.',
      heroLabel:'Mai An được kết nối với một hồ sơ trẻ'
    },
    LARGE_TEXT:{
      eyebrow:'HỒ SƠ ĐƯỢC CHIA SẺ',title:'Mai An được xem hồ sơ nào?',
      copy:'Chọn từng hồ sơ. Hồ sơ không được chọn vẫn giữ riêng tư.',
      tone:'large',symbol:'✓',mode:'edit',primary:'Lưu thay đổi',secondary:'Hủy',
      notice:'Đang chọn 1 trong 3 hồ sơ',noticeCopy:'Cuộn để xem đầy đủ nội dung và hành động.',
      heroLabel:'Mai An được kết nối với một hồ sơ trẻ'
    }
  };
  const view=config[currentState];
  if(!view){return renderNotReady()}
  document.documentElement.dataset.visualReviewReady='true';
  const stateClass=`child-access-state-${currentState.toLowerCase().replaceAll('_','-')}`;
  const profileRow=(child,options={})=>{
    const checked=options.success?child.id!=='soc':child.selected;
    const disabled=options.readonly?'disabled aria-disabled="true"':'';
    return `<label class="child-access-profile ${checked?'is-selected':''} ${options.readonly?'is-readonly':''}" for="child-access-${child.id}">
      <input id="child-access-${child.id}" name="shared-child" type="checkbox" ${checked?'checked':''} ${disabled}>
      <span class="child-access-avatar" aria-hidden="true">${child.initial}</span>
      <span class="child-access-profile-copy"><strong>${child.name}</strong><small>${child.detail}</small></span>
      <span class="child-access-check" aria-hidden="true">${checked?'✓':''}</span>
    </label>`;
  };
  const listContent=(options={})=>`<section class="child-access-list-card" aria-labelledby="child-access-list-heading">
    <div class="child-access-list-heading">
      <span><strong id="child-access-list-heading">Hồ sơ trẻ</strong><small>${options.success?'2 được chia sẻ':'1 đang được chia sẻ'}</small></span>
    </div>
    <div class="child-access-profile-list">${children.map(child=>profileRow(child,options)).join('')}</div>
  </section>`;
  const loadingContent=`<section class="child-access-list-card child-access-loading-card" aria-label="Đang lấy danh sách hồ sơ">
    ${[1,2,3].map(()=>`<div class="child-access-skeleton"><span></span><p><i></i><b></b></p><em></em></div>`).join('')}
  </section>`;
  const emptyContent=`<section class="child-access-empty-card" aria-live="polite">
    <span aria-hidden="true">+</span><div><strong>Chưa có hồ sơ trẻ</strong><small>Tạo hồ sơ tối thiểu rồi quay lại màn hình này.</small></div>
  </section>`;
  const blockedContent=`<section class="child-access-result-card ${view.tone}" aria-live="polite">
    <span class="child-access-result-symbol" aria-hidden="true">${view.symbol}</span>
    <span><strong>${view.notice}</strong><small>${view.noticeCopy}</small></span>
  </section>`;
  const confirmationContent=`<section class="child-access-confirm-card" aria-labelledby="child-access-confirm-heading">
    <div class="child-access-confirm-person"><span aria-hidden="true">MA</span><div><small>Người chăm sóc</small><strong>Mai An</strong></div></div>
    <div class="child-access-confirm-change"><span aria-hidden="true">+</span><div><strong id="child-access-confirm-heading">Thêm Bé Nắng</strong><small>Mai An sẽ được xem thêm hồ sơ này sau khi bạn lưu.</small></div></div>
  </section>`;
  let content;
  if(view.mode==='loading') content=loadingContent;
  else if(view.mode==='empty') content=emptyContent;
  else if(view.mode==='blocked') content=blockedContent;
  else if(view.mode==='confirm') content=confirmationContent;
  else content=listContent({readonly:view.mode==='readonly',success:view.mode==='success'});
  const showPerson=!['blocked','empty','loading'].includes(view.mode);
  const assurance=view.mode==='blocked'?'':`<section class="child-access-assurance ${view.tone}" aria-live="polite">
    <span aria-hidden="true">${view.symbol||'•'}</span>
    <span><strong>${view.notice}</strong><small>${view.noticeCopy}</small></span>
  </section>`;
  return `<article class="child-access-screen ${stateClass}">
    <div class="child-access-glow child-access-glow-teal" aria-hidden="true"></div>
    <div class="child-access-glow child-access-glow-blue" aria-hidden="true"></div>
    <header class="child-access-header">
      <a class="child-access-back" href="#" aria-label="Quay lại">←</a>
      <img src="../../design/brand/active-playbook-mark.png" alt="Active Playbook">
      <a class="child-access-help" href="#">Trợ giúp</a>
    </header>
    <section class="child-access-stage" aria-label="${view.heroLabel}">
      <span class="child-access-orbit child-access-orbit-one" aria-hidden="true"></span>
      <span class="child-access-orbit child-access-orbit-two" aria-hidden="true"></span>
      <span class="child-access-link child-access-link-left" aria-hidden="true"></span>
      <span class="child-access-link child-access-link-right" aria-hidden="true"></span>
      <span class="child-access-person" aria-hidden="true"><i>MA</i></span>
      <span class="child-access-child child-access-child-left ${currentState==='SUCCESS'||currentState==='CONFIRMATION'?'is-active':''}" aria-hidden="true">N</span>
      <span class="child-access-child child-access-child-right" aria-hidden="true">M</span>
      <span class="child-access-stage-symbol ${view.tone} ${currentState==='LOADING'?'is-loading':''}" aria-hidden="true">${view.symbol}</span>
    </section>
    <section class="child-access-copy">
      <p class="child-access-eyebrow">${view.eyebrow}</p>
      <h1>${view.title}</h1>
      <p>${view.copy}</p>
    </section>
    ${showPerson?`<section class="child-access-person-card" aria-label="Người đang được chọn">
      <span aria-hidden="true">MA</span><div><small>Người chăm sóc</small><strong>Mai An</strong></div><em>Đang tham gia</em>
    </section>`:''}
    ${content}
    ${assurance}
    <div class="child-access-actions">
      <button class="child-access-primary ${view.disabled?'is-busy':''}" type="button" ${view.disabled?'disabled aria-disabled="true"':''}>${view.primary}<span aria-hidden="true">${view.disabled?'':'→'}</span></button>
      <a class="child-access-secondary" href="#">${view.secondary}</a>
    </div>
    <p class="child-access-footnote">Bạn có thể thay đổi lựa chọn này sau.</p>
  </article>`;
};
