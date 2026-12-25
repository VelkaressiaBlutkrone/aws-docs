const $ = id => document.getElementById(id);
const buttons = attr => Array.from(document.querySelectorAll('[data-'+attr+']'));
const press = (button,on) => button.setAttribute('aria-pressed',String(on));
const pad = n => String(n).padStart(2,'0');
const chapterAt = n => starts.findLastIndex(start => start<=n);
const hints = {
  b:'문장을 선택하면 해당 설명과 그림으로 이동합니다.',
  c:'장면을 선택하거나 6초 간격으로 설명을 넘겨 보세요.',
  d:'조건을 바꾸고 CNAME을 추가할 수 있는지 예측하세요.'
};
const saved = new Set();
let mode='c', timer=null, onlySaved=false;
const sketches = [
  '<circle cx="16" cy="20" r="10"/><ellipse cx="16" cy="20" rx="4" ry="10"/><path d="M6 20h20m6 0h16m-5-5 5 5-5 5M55 12h19v16H55z"/>',
  '<rect x="10" y="5" width="26" height="30" rx="3"/><rect x="44" y="5" width="26" height="30" rx="3"/><path d="M16 13h14m-14 6h9m25-6h13m-13 6h9"/>',
  '<path d="M10 6h60v28H10zM10 13h60M10 27h60M30 6v28M50 6v28"/><path d="M10 20h60" stroke-width="5"/>',
  '<path d="M30 5h20v9H30zM40 14v6M16 25v-5h48v5M40 20v5M9 25h14v10H9zM33 25h14v10H33zM59 26l10 8m0-8-10 8"/>',
  '<circle cx="12" cy="20" r="6"/><path d="M18 20h14m-5-5 5 5-5 5M39 10h14v20H39zM53 20h9V8h11M62 20v12h11"/>',
  '<circle cx="18" cy="12" r="4"/><circle cx="18" cy="28" r="4"/><path d="M28 12h35M28 28h35M15 27l3 3 7-9"/>'
];
function navigation(id,scene){
  $(id).innerHTML=scenes.map(([name],i)=>
    '<button data-jump="'+starts[i]+'" '+(scene===i?'aria-current="step"':'')+'>'+
    (id==='film'?'<svg aria-hidden="true" viewBox="0 0 80 40">'+sketches[i]+'</svg>':'')+
    '<span><small>'+pad(i+1)+'</small>'+name+'</span></button>').join('');
}
function diagram(scene,k){
  const dns='<rect x="9" y="7" width="46" height="21" rx="4"/><rect x="9" y="36" width="46" height="21" rx="4"/><path d="M17 17h3m6 0h19M17 46h3m6 0h19"/>';
  const solved=scene===4;
  const parts=[
    [icons.domain,'<code>example.com</code>',!solved&&k===0?'접속 주소':'영역 루트'],
    [dns,'Route 53',solved?(k===2?'IP 변경 반영':'A + Alias'):k===2?'어떤 레코드?':'DNS 조회'],
    [icons.target,'ALB',solved&&k>0?'Alias 대상':'연결 대상']
  ];
  const active=(solved?[1,2,1]:[2,0,1])[k];
  return '<div class="schema"><div class="connector"></div>'+parts.map(([icon,title,note],i)=>
    '<div class="part '+(i===active?'lit':'')+'"><svg aria-hidden="true" viewBox="0 0 64 64">'+icon+
    '</svg><strong>'+title+'</strong><small>'+note+'</small></div>').join('')+'</div>';
}

// 검색은 설명과 표의 해당 행을 함께 찾는다. 제출 전 해설은 노출하지 않는다.
function search(follow=false){
  const q=$('query').value.toLowerCase().trim();
  $('saved').textContent='표시한 문장 '+saved.size;
  press($('saved'),onlySaved);
  let html='';
  scenes.forEach(([name,title,notes],i)=>{
    let group='';
    notes.forEach((note,k)=>{
      const n=starts[i]+k;
      if(n>quiz||(onlySaved&&!saved.has(n)))return;
      const line=note.replace(/<\/?b>/g,'');
      const row=i===2?rows[k].join(' '):'';
      if(![name,title,line,row].join(' ').toLowerCase().includes(q))return;
      const pos=q?line.toLowerCase().indexOf(q):-1;
      const rowMatch=q&&row.toLowerCase().includes(q)&&pos<0?'<span class="rowMatch">표 · '+rows[k][0]+'</span>':'';
      const hit=pos<0?line:line.slice(0,pos)+'<mark>'+line.slice(pos,pos+q.length)+'</mark>'+line.slice(pos+q.length);
      group+='<button data-jump="'+n+'" '+(n===step?'aria-current="step"':'')+'><span class="num '+
        (saved.has(n)?'marked':'')+'">'+(saved.has(n)?'★ ': '')+(i+1)+'.'+(k+1)+'</span><span>'+rowMatch+hit+'</span></button>';
    });
    if(group)html+='<h3>'+pad(i+1)+'　'+name+'</h3>'+group;
  });
  const hits=$('hits');
  hits.innerHTML=html||'<p class="empty">일치하는 문장이 없습니다. 검색어나 표시 필터를 확인하세요.</p>';
  if(!follow)hits.scrollTop=0;
  const current=hits.querySelector('[aria-current]');
  if(follow&&current){
    const top=current.getBoundingClientRect().top-hits.getBoundingClientRect().top;
    if(top<0||top+current.offsetHeight>hits.clientHeight)hits.scrollTop+=top-56;
  }
}
function resetSearch(){
  onlySaved=false;
  $('query').value='';
  search(true);
}
$('query').oninput=()=>search();
$('saved').onclick=()=>{onlySaved=!onlySaved;search();};
$('resetSearch').onclick=resetSearch;
$('keep').onclick=()=>{
  if(saved.has(step))saved.delete(step);else saved.add(step);
  press($('keep'),saved.has(step));
  search(true);
};

let root=true, exists=false;
function lab(guess){
  $('fixed').hidden=!root;
  $('options').hidden=root;
  buttons('host').forEach(el=>press(el,(el.dataset.host==='root')===root));
  buttons('exists').forEach(el=>press(el,Number(el.dataset.exists)===Number(exists)));
  buttons('guess').forEach(el=>press(el,guess===el.dataset.guess));
  $('network').innerHTML='<code>'+(root?'':'www.')+'example.com</code>'+
    (root?'<b>NS</b><b>SOA</b>':exists?'<b>A</b>':'')+'<b class="proposal">+ CNAME</b>';
  const response=$('response');
  if(!guess){
    delete response.dataset.ok;
    response.textContent='결과를 선택하면 같은 이름에 어떤 레코드를 함께 둘 수 있는지 설명합니다.';
    return;
  }
  const ok=(guess==='yes')===(!root&&!exists);
  response.dataset.ok=String(ok);
  response.textContent=(ok?'맞습니다. ':'다시 살펴보세요. ')+(root?
    '영역 루트의 NS·SOA와 같은 이름에 CNAME을 추가할 수 없습니다.':
    exists?'www에도 같은 이름의 A 레코드가 있어 CNAME을 추가할 수 없습니다.':
    'www는 영역 루트가 아니고 같은 이름의 레코드도 없어 다른 도메인을 가리키는 CNAME을 만들 수 있습니다.');
}
buttons('host').forEach(el=>el.onclick=()=>{root=el.dataset.host==='root';lab();});
buttons('exists').forEach(el=>el.onclick=()=>{exists=el.dataset.exists==='1';lab();});
buttons('guess').forEach(el=>el.onclick=()=>lab(el.dataset.guess));
$('resetLab').onclick=()=>{root=true;exists=false;lab();};

function playback(){
  press($('auto'),timer!==null);
  $('auto').innerHTML='<svg aria-hidden="true" viewBox="0 0 24 24">'+
    (timer===null?'<path d="M6 4l14 8-14 8z"/>':'<path d="M8 5v14m8-14v14"/>')+'</svg>'+
    (timer===null?'6초 자동':'일시정지');
}
function pause(){
  clearInterval(timer);
  timer=null;
  playback();
}
$('auto').onclick=()=>{
  if(timer!==null)return pause();
  timer=setInterval(()=>go(step+1,true),6000);
  playback();
};
document.addEventListener('visibilitychange',()=>{if(document.hidden)pause();});
function go(n,automatic=false){
  if(!automatic||n>=quiz)pause();
  if(n<0||n>=total||(n>quiz&&answer===null))return;
  step=n;
  if(step<quiz)answer=null;
  const i=chapterAt(step),k=step-starts[i];
  const [name,title,notes]=scenes[i];
  document.body.toggleAttribute('data-end',step>=quiz);
  $('chapter').textContent=pad(i+1)+'　'+name;
  $('heading').textContent=title;
  $('progressLabel').textContent=(k+1)+' / '+notes.length;
  $('counter').textContent=pad(step+1)+' / '+total;
  const bankQuestion=isPilot&&hasQuiz&&i===5;
  document.body.toggleAttribute('data-question',bankQuestion);
  document.body.toggleAttribute('data-feedback',bankQuestion&&k>0);
  if(bankQuestion&&k>0)$('heading').textContent=k===1?'정답과 해설':'핵심 정리';
  $('art').innerHTML=customTopic||bankQuestion?examArt(i,k):mode==='c'&&(i===0||i===4)?diagram(i,k):visual(i,k);
  $('caption').innerHTML=bankQuestion?examCaption(k):notes[k]||((answer===1?'<b>정답입니다.</b> ':'<b>다시 살펴보세요.</b> ')+
    '영역 루트에는 CNAME을 만들 수 없습니다. A 레코드에서 Alias를 켜고 CloudFront 배포를 지정합니다.');
  if(step>quiz)buttons('answer').forEach(el=>{if(Number(el.dataset.answer)===rightAnswer)el.classList.add('correct');else if(Number(el.dataset.answer)===answer)el.classList.add('miss');});
  $('back').disabled=step===0;
  $('advance').disabled=hasQuiz&&step===quiz&&answer===null;
  $('advance').textContent=hasQuiz&&step===quiz?'답 확인':step===total-1?'처음부터':step===quiz+1?'정리':'다음';
  $('auto').hidden=step>=quiz;
  $('keep').hidden=step>quiz;
  press($('keep'),saved.has(step));
  if(mode==='b')search(true);
  if(mode==='c')navigation('film',i);
  if(mode==='d')navigation('labNav',i);
  $('desk').dispatchEvent(new Event('stepchange'));
}
function change(next){
  mode=Object.hasOwn(hints,next)?next:'c';
  document.body.className=mode;
  $('purpose').textContent=hints[mode];
  $('shortcut').textContent=mode==='b'?'검색':'실험';
  buttons('mode').forEach(el=>press(el,mode===el.dataset.mode));
  go(step);
}
buttons('mode').forEach(el=>el.onclick=()=>{
  change(el.dataset.mode);
  location.hash=mode;
});
if($('purpose'))window.onhashchange=()=>{if(location.hash.slice(1)!==mode)change(location.hash.slice(1));};
$('theme').onclick=()=>press($('theme'),document.documentElement.classList.toggle('dark'));
if($('shortcut'))$('shortcut').onclick=()=>{
  const target=$(mode==='b'?'query':'lab');
  target.focus({preventScroll:true});
  target.scrollIntoView({block:'start'});
};
$('back').onclick=()=>go(step-1);
$('advance').onclick=()=>go((step+1)%total);
$('desk').onclick=e=>{
  const el=e.target.closest('button');
  if(!el)return;
  if(el.hasAttribute('data-answer')&&step===quiz){
    answer=Number(el.dataset.answer);
    buttons('answer').forEach(btn=>press(btn,btn===el));
    $('advance').disabled=false;
  }
  if(el.hasAttribute('data-jump')){
    go(Number(el.dataset.jump));
    $('heading').focus({preventScroll:true});
    if($('lesson').getBoundingClientRect().top<52)window.scrollTo(0,0);
  }
};
document.onkeydown=e=>{
  if(e.defaultPrevented||e.target.tagName==='INPUT'||e.altKey||e.ctrlKey||e.metaKey)return;
  if(e.key==='ArrowLeft')$('back').click();
  if(e.key==='ArrowRight')$('advance').click();
};
lab();
if($('purpose'))change(location.hash.slice(1));
