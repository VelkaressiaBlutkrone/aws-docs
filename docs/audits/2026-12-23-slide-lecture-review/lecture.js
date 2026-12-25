// 음성 없이 장면과 설명 단계를 함께 검토한다. 외부 입력이나 저장소를 쓰지 않는다.
const $ = id => document.getElementById(id);
const contents = document.querySelector('dialog');
function syncAction(){
  $('next').disabled=step===quiz&&answer===null;
  $('action').textContent=step===total-1?'처음부터':step===quiz?'정답 확인':starts.includes(step+1)?'다음 장':'다음 단계';
}
function go(n){
  if(n<0||n>=total||(n>quiz&&answer===null))return;
  if(n<=quiz)answer=null;
  step=n;
  const s=starts.findLastIndex(v=>v<=step),k=step-starts[s];
  const [name,title,notes]=scenes[s];
  $('label').textContent='Route 53　/　'+name;
  $('index').textContent=String(s+1).padStart(2,'0')+' / 06';
  $('title').textContent=title;
  $('diagram').innerHTML=visual(s,k);
  $('note').innerHTML=s===5&&k===1?(answer===1?'정답입니다. ':'정답은 A 레코드 + Alias입니다. ')+'CloudFront는 Alias 지원 대상이고 루트에 CNAME을 만들 수 없습니다.':notes[k];
  $('position').textContent=(k+1)+' / '+notes.length+' 단계';
  $('progress').style.width=100*(step+1)/total+'%';
  $('prev').disabled=!step;
  syncAction();
  document.querySelectorAll('[data-scene]').forEach(btn=>{
    if(Number(btn.dataset.scene)===s)btn.setAttribute('aria-current','step');
    else btn.removeAttribute('aria-current');
  });
  window.scrollTo(0,0);
}
document.querySelectorAll('nav').forEach(nav=>scenes.forEach(([label],i)=>{
  const btn=document.createElement('button');
  btn.dataset.scene=i;
  btn.innerHTML='<span>0'+(i+1)+'</span>'+label;
  btn.onclick=()=>{contents.close();go(starts[i])};
  nav.append(btn);
}));
$('diagram').onclick=e=>{
  const choice=e.target.closest('[data-answer]');
  if(!choice||step!==quiz)return;
  answer=Number(choice.dataset.answer);
  document.querySelectorAll('[data-answer]').forEach(btn=>btn.setAttribute('aria-pressed',String(btn===choice)));
  syncAction();
};
$('theme').onclick=()=> $('theme').setAttribute('aria-pressed',String(document.documentElement.classList.toggle('dark')));
$('toc').onclick=()=>contents.showModal();
$('close').onclick=()=>contents.close();
$('next').onclick=()=>go((step+1)%total);
$('prev').onclick=()=>go(step-1);
document.addEventListener('keydown',e=>{
  if(contents.open||e.altKey||e.ctrlKey||e.metaKey||e.repeat)return;
  if(e.key==='ArrowRight'||e.key==='ArrowLeft'){
    e.preventDefault();
    go(step+(e.key==='ArrowRight'?1:-1));
  }
});
go(0);
