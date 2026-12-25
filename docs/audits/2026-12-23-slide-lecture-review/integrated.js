const toolsPanel=$('tools');
const resetLab=$('resetLab');
$('dismiss').before(resetLab);
$('lab').querySelector('.between').remove();
function describeCase(){
  if(customTopic)return;
  $('caseNumber').textContent=(root?1:exists?3:2)+' / 3';
  $('another').textContent=!root&&exists?'첫 조건으로':'다음 조건';
}
describeCase();
resetLab.addEventListener('click',()=>{
  $('lab').scrollTop=0;
  describeCase();
});
const compact=matchMedia('(max-width: 960px), (max-height: 540px)');
let panel=null;
const opener=()=>$(panel==='search'?'explore':'experiment');
function layoutTools(){
  if(toolsPanel.open)toolsPanel.close();
  document.body.toggleAttribute('data-docked',!!panel&&!compact.matches);
  if(!panel)return;
  if(compact.matches)toolsPanel.showModal();
  else toolsPanel.show();
  if(panel==='search'){
    search(true);
    if(!compact.matches)$('query').focus({preventScroll:true});
  }
}
function closeTools(restore=true){
  if(!panel)return;
  const button=opener();
  button.setAttribute('aria-expanded','false');
  panel=null;
  layoutTools();
  if(restore&&!button.hidden)button.focus({preventScroll:true});
}
function toggleTools(next){
  const same=panel===next;
  closeTools();
  if(same)return;
  pause();
  panel=next;
  const searching=panel==='search';
  opener().setAttribute('aria-expanded','true');
  $('toolTitle').textContent=searching?'문장 탐색':'조건 실험';
  $('searchPanel').hidden=!searching;
  $('lab').hidden=searching;
  resetLab.hidden=$('caseNumber').hidden=$('another').hidden=searching;
  layoutTools();
  toolsPanel.scrollTop=0;
}
$('explore').onclick=()=>toggleTools('search');
$('experiment').onclick=()=>toggleTools('lab');
$('resume').onclick=$('dismiss').onclick=()=>closeTools();
toolsPanel.oncancel=e=>{e.preventDefault();closeTools();};
toolsPanel.addEventListener('click',e=>{
  if(e.target!==toolsPanel||!compact.matches)return;
  const r=toolsPanel.getBoundingClientRect();
  if(e.clientY<r.top||e.clientX<r.left||e.clientX>r.right)closeTools();
});
compact.addEventListener('change',()=>{if(panel)layoutTools();});
document.addEventListener('keydown',e=>{
  if(!panel)return;
  if(e.key==='Escape'&&!e.isComposing){
    e.preventDefault();
    closeTools();
  }else if(toolsPanel.contains(e.target)&&['ArrowRight','ArrowLeft'].includes(e.key)){
    e.stopImmediatePropagation();
  }
},true);

// 실험은 설명 진행과 독립적이다. 루트 → 비어 있는 www → A가 있는 www 순으로 비교한다.
$('another').onclick=()=>{
  if(root){root=false;exists=false;}
  else if(!exists)exists=true;
  else {root=true;exists=false;}
  lab();
  describeCase();
  $('lab').scrollTop=0;
};
$('lab').addEventListener('click',e=>{
  describeCase();
  if(e.target.closest('[data-guess]'))$('lab').scrollTop=$('lab').scrollHeight;
});
$('desk').addEventListener('stepchange',()=>{
  const chapter=chapterAt(step);
  $('fraction').style.width=100*(step+1)/total+'%';
  $('experiment').hidden=step>=quiz;
  $('experiment').classList.toggle('suggested',chapter===3);
  $('progressLabel').setAttribute('aria-label','장면 내 단계 '+$('progressLabel').textContent);
  $('counter').setAttribute('aria-label','전체 단계 '+$('counter').textContent);
  if(panel==='lab'&&step>=quiz)closeTools(false);
  if(panel==='search')search(true);
});
$('desk').addEventListener('click',e=>{
  if(!compact.matches||panel!=='search'||!e.composedPath().includes($('hits')))return;
  if(!e.target.closest('[data-jump]'))return;
  closeTools(false);
  $('heading').focus({preventScroll:true});
  window.scrollTo(0,0);
});
$('auto').addEventListener('click',()=>closeTools(false));
const themeKey='awsdocs.theme.v1';
try{
  const dark=localStorage.getItem(themeKey)==='dark';
  document.documentElement.classList.toggle('dark',dark);
  press($('theme'),dark);
}catch{}
$('theme').addEventListener('click',()=>{
  try{localStorage.setItem(themeKey,document.documentElement.classList.contains('dark')?'dark':'light');}catch{}
});
if(customTopic)installCases();
if(isPilot){
  $('desk').addEventListener('stepchange',()=>{
    if(step>=quiz&&window.scrollY>0)window.scrollTo(0,0);
  });
}
go(0);
