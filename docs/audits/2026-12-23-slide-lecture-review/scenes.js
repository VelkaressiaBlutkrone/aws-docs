const baseScenes = [
  ['연결할 주소', '루트 도메인을 ALB에 연결하려면?', [
    '사용자가 <b>example.com</b>을 입력하면 애플리케이션 로드 밸런서(ALB)에 도달해야 합니다.',
    '이 호스팅 영역의 루트는 <b>example.com</b>입니다. www.example.com과 구분해 주세요.',
    '<b>루트에서 쓸 수 있나요? ALB를 지정할 수 있나요?</b> 두 조건을 확인합니다.'
  ]],
  ['두 레코드의 역할', '무엇을 가리키나요?', [
    '<b>CNAME</b>은 다른 도메인 이름을 가리킵니다. 예를 들어 www.example.com을 서비스의 호스트 이름에 연결할 수 있습니다.',
    '<b>Alias</b>는 Route 53의 확장 기능입니다. ALB 같은 지원 대상이나 같은 호스팅 영역의 적합한 레코드를 가리킵니다.'
  ]],
  ['조건별 비교', '어떤 조건이 결정적일까요?', [
    '먼저 대상입니다. <b>ALB</b>는 Route 53이 지원하는 Alias 대상입니다.',
    '이번 문제의 결정 조건은 <b>루트 도메인</b>입니다. 이 위치에서는 CNAME을 만들 수 없습니다.',
    'Route 53에서 <b>ALB를 직접 가리키는 Alias</b> 쿼리는 무료입니다. 모든 Alias에 적용되는 규칙은 아닙니다.',
    'CNAME의 대상은 <b>이름</b>입니다. 대상의 IP가 바뀔 때마다 CNAME을 수정할 필요는 없습니다.'
  ]],
  ['루트의 제약', '루트에서 CNAME을 쓸 수 없는 이유', [
    '호스팅 영역의 루트에는 <b>NS와 SOA</b> 레코드가 있습니다.',
    'CNAME은 같은 이름의 <b>NS 또는 SOA</b> 레코드와 함께 둘 수 없습니다.',
    '이름이 같은 자리에 CNAME을 추가할 수 없습니다. <b>루트에 있는 기존 레코드</b>가 그 이유입니다.'
  ]],
  ['Alias로 연결', 'Route 53은 어떤 값을 돌려줄까요?', [
    'IPv4 예시입니다. <b>example.com</b>에 A 레코드를 만들고 Alias를 켭니다.',
    '대상에 <b>ALB</b>를 지정하면 Route 53이 해당 로드 밸런서의 IP 주소로 응답합니다.',
    'ALB의 IP가 바뀌면 Route 53이 변경을 반영합니다. <b>루트 사용 가능 여부와 지원 대상</b>을 함께 보세요.'
  ]],
  ['확인 문제', '루트 도메인을 CloudFront에 연결한다면?', [
    'example.com을 배포의 대체 도메인 이름으로 등록했습니다. Route 53에 만들 레코드를 선택하세요.',
    '',
    '다음에도 <b>루트 도메인인지</b> 먼저 확인하고, 그다음 <b>Alias가 지원하는 대상인지</b> 확인하세요.'
  ]]
];
const isPilot=typeof configureExam==='function'&&Boolean(topic);
const customTopic=isPilot&&!topic.useDns;
const hasQuiz=!isPilot||Boolean(exam.quiz);
const scenes=isPilot?configureExam(baseScenes):baseScenes;
const rightAnswer=isPilot?exam.quiz?.correct:1;
const icons = {
  domain:'<circle cx="32" cy="32" r="26"/><ellipse cx="32" cy="32" rx="12" ry="26"/><path d="M6 32h52M11 17q21 8 42 0M11 47q21-8 42 0"/>',
  target:'<rect x="22" y="5" width="20" height="13" rx="2"/><path d="M32 18v13M10 43V31h44v12M32 31v12"/><g fill="var(--weak)" stroke="var(--a)"><rect x="3" y="43" width="14" height="14" rx="2"/><rect x="25" y="43" width="14" height="14" rx="2"/><rect x="47" y="43" width="14" height="14" rx="2"/></g>'
};
function flow(s,k){
  const solution=s===4;
  const middle=solution?'A · Alias':k===2?'어떤 레코드?':'Route 53';
  return '<div class="flow"><div class="node"><svg aria-hidden="true" viewBox="0 0 64 64">'+icons.domain+'</svg><code>example.com</code><small>'+(k===0&&!solution?'접속 주소':'루트 도메인')+'</small></div>'+
    '<div class="wire"><b>'+middle+'</b><small>'+(solution&&k>0?'ALB 지정':'연결 설정')+'</small></div>'+
    '<div class="node"><svg aria-hidden="true" viewBox="0 0 64 64">'+icons.target+'</svg><b>ALB</b><small>연결 대상</small></div></div>';
}
const rows=customTopic?topic.cases:[
  ['대상','ALB 등 지원 대상','다른 도메인 이름'],
  ['영역 루트','가능','불가'],
  ['쿼리 비용','ALB 대상 무료','일반 과금'],
  ['DNS 응답','ALB의 IP 주소','대상 이름']
];
function visual(s,k){
  if(s===0||s===4)return flow(s,k);
  if(s===1)return '<div class="pair">'+['다른 이름을 참조합니다.','지원되는 대상을 지정합니다.'].map((v,i)=>'<div class="'+(i===k?'active':'')+'"><b>'+['CNAME','Alias'][i]+'</b>'+v+'</div>').join('')+'</div>';
  if(s===2)return '<table><thead><tr><th>기준</th><th>Alias</th><th>CNAME</th></tr></thead><tbody>'+rows.map(([label,a,b],i)=>'<tr '+(k===i?'class="active" aria-current="step"':'')+'><th scope="row">'+label+'</th><td>'+a+'</td><td>'+b+'</td></tr>').join('')+'</tbody></table>';
  if(s===3)return '<div class="zone"><code>example.com</code>　영역 루트<div class="records"><code>NS</code><code>SOA</code>'+(k?'<code class="conflict">CNAME</code>':'')+'</div>'+(k===2?'<p>같은 이름에 추가할 수 없습니다.</p>':'')+'</div>';
  return '<div class="answers">'+['CNAME','A 레코드 + Alias'].map((v,i)=>'<button data-answer="'+i+'" aria-pressed="'+(answer===i)+'" '+(k?'disabled':'')+'>'+v+'</button>').join('')+'</div>';
}
const starts=scenes.map((_,i)=>scenes.slice(0,i).reduce((n,v)=>n+v[2].length,0));
const total=starts.at(-1)+scenes.at(-1)[2].length;
const quiz=starts.at(-1);
let step=0,answer=null;
