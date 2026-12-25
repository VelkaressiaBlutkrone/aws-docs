// 시험 코드를 명시한 진입만 실제 등록 문항을 사용한다. 기존 화면 비교 시안은 별도로 유지한다.
const requested=new URLSearchParams(location.search).get('exam');
const exam=exams.find(item=>item.code===requested&&item.docs>0);
const topic=exam?topics[exam.code]:null;
if(requested!==null&&!topic){
  document.body.hidden=true;
  location.replace('exams.html#unavailable');
}
function escapeText(s){
  return s.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;');
}
function configureExam(base){
  if(!topic)return base;
  document.body.classList.add('pilot');
  document.title=exam.code+' · '+topic.title;
  document.querySelector('.bar a').href='exams.html';
  document.querySelector('.bar a').setAttribute('aria-label','시험 목록으로');
  document.querySelector('.bar a span').textContent='시험 목록';
  document.querySelector('.bar .context').textContent=exam.code+'　/';
  document.querySelector('.bar b').textContent=topic.title;
  document.querySelector('.bar small').textContent='무음 시안';
  const links=document.querySelectorAll('footer a');
  links[0].href=links[0].href.split('#')[0]+'#/cert/'+exam.code+'/study/'+topic.task+'?at='+topic.section;
  links[1].href=exam.source;
  document.querySelector('footer small').textContent=exam.code+' · '+topic.task+' · '+(exam.quiz?'검증 문항 1개':'채점 없음');
  const result=topic.useDns?base.slice(0,5):[
    ['시작 상황',topic.heading,topic.intro],
    ['개념 구분','두 개념은 어떻게 다를까요?',topic.pair.map(p=>p[1])],
    ['조건별 비교','어떤 단서가 결정을 바꿀까요?',topic.cases.map(c=>c[3])],
    ['조건 실험','조건을 바꾸면 어떤 차이가 생길까요?',topic.cases.map(c=>c[0]+' → '+c[2])],
    ['판단 순서','어떤 순서로 판단할까요?',[topic.intro[1],topic.summary]]
  ];
  result.push(exam.quiz?
    ['확인 문제','배운 내용을 적용해 보세요',[escapeText(exam.quiz.stem),'',topic.summary||base[5][2][2]]]:
    ['마무리','한 문장으로 정리해 보세요',[topic.summary]]);
  return result;
}
function examArt(i,k){
  const q=exam.quiz;
  if(i===5&&q){
    const options=q.options.map((text,index)=>
      '<button data-answer="'+index+'" aria-pressed="'+(answer===index)+'" '+(k?'disabled':'')+'>'+
      '<span>'+String.fromCharCode(65+index)+'. '+escapeText(text)+'</span></button>').join('');
    return '<p class="question">'+escapeText(q.stem)+'</p><div class="answers">'+options+'</div>';
  }
  if(i===0||i===4){
    return '<ol class="sequence">'+topic.path.map((v,n)=>'<li class="'+(n===(i===0?k:k+1)?'lit':'')+'"><small>0'+(n+1)+'</small><strong>'+v+'</strong></li>').join('')+'</ol>';
  }
  if(i===1)return '<div class="pair">'+topic.pair.map(([label,detail],n)=>'<div class="'+(k===n?'active':'')+'"><b>'+label+'</b>'+detail+'</div>').join('')+'</div>';
  if(i===2)return '<table><thead><tr><th>상황</th><th>단서</th><th>판단</th></tr></thead><tbody>'+
    topic.cases.map(([s,key,value],n)=>'<tr '+(k===n?'class="active" aria-current="step"':'')+'><th scope="row">'+s+'</th><td>'+escapeText(key)+'</td><td>'+value+'</td></tr>').join('')+'</tbody></table>';
  if(i===3)return '<div class="decision"><small>조건 '+(k+1)+' / 3</small><h2>'+topic.cases[k][0]+'</h2><p>'+topic.cases[k][3]+'</p></div>';
  return '<div class="decision"><h2>문서 복습</h2><p>아직 검증 문항이 없습니다. 동기와 비동기에서 호출자가 각각 무엇을 받는지 떠올려 보세요.</p></div>';
}
function examCaption(k){
  const q=exam.quiz;
  if(!k)return '검증 문항 · '+q.id+'　보기를 하나 선택하세요.';
  if(k===1)return '<b>'+(answer===q.correct?'정답입니다. ':'다시 살펴보세요. ')+'</b>'+escapeText(q.why)+
    (topic.useDns?' 이 문항의 무료 쿼리 설명은 ALB를 직접 가리키는 Alias에 해당합니다.':'');
  return scenes[5][2][2];
}
function installCases(){
  const labPanel=$('lab');
  labPanel.innerHTML='<h2>'+topic.title+'</h2><p class="muted">상황을 선택하고 판단 기준을 떠올린 뒤 설명을 펼쳐 보세요.</p>'+
    '<div class="caseList">'+topic.cases.map(([name],i)=>'<button data-case="'+i+'">'+(i+1)+'. '+name+'</button>').join('')+'</div>'+
    '<button id="reveal" aria-expanded="false" aria-controls="reason">판단 근거 보기</button><div id="reason" aria-live="polite"></div>';
  let current=0;
  function select(n){
    current=n;
    buttons('case').forEach((b,i)=>press(b,i===n));
    $('caseNumber').textContent=(n+1)+' / '+topic.cases.length;
    $('another').textContent=n===topic.cases.length-1?'첫 조건으로':'다음 조건';
    $('reveal').setAttribute('aria-expanded','false');
    $('reveal').textContent='판단 근거 보기';
    $('reason').replaceChildren();
    labPanel.scrollTop=0;
  }
  buttons('case').forEach((b,i)=>b.onclick=()=>select(i));
  $('reveal').onclick=()=>{
    if($('reason').textContent){select(current);return;}
    const [,key,value,why]=topic.cases[current];
    $('reason').innerHTML='<b>'+escapeText(key)+' → '+value+'</b><p>'+why+'</p>';
    $('reveal').textContent='판단 근거 접기';
    $('reveal').setAttribute('aria-expanded','true');
    labPanel.scrollTop=labPanel.scrollHeight;
  };
  $('resetLab').onclick=()=>select(0);
  $('another').onclick=()=>select((current+1)%topic.cases.length);
  select(0);
}
