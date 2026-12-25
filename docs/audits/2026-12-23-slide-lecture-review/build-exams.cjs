// node build-exams.cjs [--check] · No AWS calls. Read the actual Flutter index and banks.
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const topics=require('./topics.js');
const app=path.resolve(__dirname,'../../../flutter_app');
const read=name=>fs.readFileSync(path.join(app,name),'utf8').replaceAll('\r','');
const codes=Array.from(read('lib/data/site_data.dart').matchAll(/^\s*code: '([^']+)'/gm),m=>m[1]);
const index=read('lib/data/content_index.dart').split(' kContentIndex = {')[1].split('\n};')[0].replace(/\s*\/\/.*$/gm,'');
const entries=Array.from(index.matchAll(/ContentEntry\(\s*certCode:\s*'([^']+)',\s*taskId:\s*'([^']+)'[^]*?mdAsset:\s*'([^']+)',\s*questionsAsset:\s*'([^']+)',\s*questionCount:\s*(\d+)([^)]*)\)/g),
  ([,code,task,md,bank,n,tail])=>({code,task,md,bank,n:Number(n),audio:/audioApproved:\s*true/.test(tail)}));
assert.equal(entries.length,(index.match(/ContentEntry\(/g)||[]).length);
assert.equal(new Set(entries.map(e=>e.task)).size,entries.length);
assert.ok(entries.length>0);
for(const e of entries)assert.ok(codes.includes(e.code),e.code);
const listed=fs.readdirSync(path.join(app,'assets/content'),{recursive:true})
  .filter(p=>p.endsWith('.md')).map(p=>'assets/content/'+p.replaceAll('\\','/'));
assert.deepEqual(new Set(listed),new Set(entries.map(e=>e.md)));
// The HTML pilot and the Flutter app have different ranges. Read the actual
// Flutter anchors rather than treating the old candidate list as completed.
const lessons=new Map();
const registry=read('lib/data/slide_lesson.dart');
const parts=Array.from(registry.matchAll(/^part '(slide_topics\/\w+\.dart)';/gm), m=>m[1]);
for(const source of [registry,...parts.map(file=>read('lib/data/'+file))]){
  for(const [,code,task,anchor,details] of source.matchAll(/(?:SlideLesson|_topic)\(\s*code: '([^']+)',\s*task: '([^']+)',\s*anchor: '([^']+)',([^]*?)\n    path:/g)){
    assert(!lessons.has(task),task);
    assert(entries.some(e=>e.code===code && e.task===task),task);
    const title=details.match(/title: '([^']+)'/)?.[1];
    const n=details.match(/question: (\d+)/)?.[1];
    const question=n?task+'-q'+n:details.match(/questionId: '([^']+)'/)?.[1];
    assert.ok(title,task);
    lessons.set(task,{anchor,title,question});
  }
}
// A different verified question from the same section is still a stale link.
if(process.argv.includes('--check')){
  const remaining=new Map(lessons);
  for(const report of ['2026-12-24-slide-p1','2026-12-24-slide-all']){
    const rows=fs.readFileSync(path.join(__dirname,'..',report,'README.md'),'utf8').split(/\r?\n/);
    for(const line of rows){
      if(!/^\| \[[A-Z]{3}-C\d\d\]/.test(line))continue;
      const cells=line.split('|').map(s=>s.trim());
      const [,title,md]=cells[3].match(/^\[(.+)\]\(\.\.\/\.\.\/\.\.\/flutter_app\/(.+\.md)\)$/);
      const e=entries.find(item=>item.md===md);
      assert.ok(e && cells[1].startsWith('['+e.code+']'),md);
      const question=cells[5].split('`')[1];
      assert.deepEqual(remaining.get(e.task),{title,anchor:cells[4].slice(1,-1),question},e.task);
      remaining.delete(e.task);
    }
  }
  assert.equal(remaining.size,0,'Missing audit rows: '+[...remaining.keys()].join(', '));
}
const exams=[];
let md='# 시험별 문서 적용 목록\n\n[적용 계획과 테스트 결과](../../plans/2026-12-23-slide-exams.md) · [시안 목록](exams.html)\n\n';
md+='로컬 Flutter 강의 적용 **'+lessons.size+' / '+entries.length+'편** · 미적용 '+(entries.length-lessons.size)+'편 · [P0 내부 테스트](../2026-12-24-slide-flutter/README.md) · [P1 절과 문항 검증표](../2026-12-24-slide-p1/README.md) · [전체 확대와 PC·모바일 검증](../2026-12-24-slide-all/README.md)\n\n';
md+='적용 행은 Flutter에 등록한 절을 표시한다. 미적용 문서는 HTML 시범 절 또는 검증 문항이 가장 많이 연결된 절을 후보로 표시한다. 문항이 없으면 첫 앵커를 쓴다. 승인 음성은 기존 문서 오디오에 대한 값이다.\n\n';
for(const code of codes){
  const guide=JSON.parse(read('assets/exam_guides/'+code+'.json'));
  assert.equal(guide.code,code);
  const guideIds=new Set(guide.domains.flatMap(domain=>domain.tasks.map(t=>t.no)));
  const covered=new Set();
  const docs=entries.filter(e=>e.code===code), topic=topics[code];
  assert.equal(Boolean(topic),docs.length>0,code);
  const exam={code,docs:docs.length,questions:docs.reduce((sum,e)=>sum+e.n,0),audio:docs.filter(e=>e.audio).length};
  exams.push(exam);
  md+='## '+code+'\n\n';
  md+='[저장소 시험 가이드](../../../flutter_app/assets/exam_guides/'+code+'.json) · 작업 '+guideIds.size+'개 · 문서 '+docs.length+'편 · 검증 문항 '+exam.questions+'개 · 승인 음성 '+exam.audio+'편\n\n';
  if(!docs.length){md+='학습 문서 미등록. 시안 진입을 제공하지 않는다.\n\n';continue;}
  md+='| 가이드 작업 | 문서 | 적용 절 또는 후보 | 검증 문항 | 승인 음성 | Flutter 현황 |\n|---|---|---|---:|---|---|\n';
  for(const e of docs){
    const body=read(e.md);
    const audioFile='assets/audio/'+e.task.split('-')[0]+'/'+e.task+'/audio_meta.json';
    const approved=fs.existsSync(path.join(app,audioFile))&&JSON.parse(read(audioFile)).reviewStatus==='approved';
    assert.equal(e.audio,approved,e.task+' audio');
    const meta=key=>body.match(new RegExp('^'+key+': (.+)$','m'))?.[1]?.trim().replace(/^["']|["']$/g,'');
    assert.equal(meta('certCode'),code,e.md);
    assert.equal(meta('examGuideTaskId'),e.task,e.md);
    const tasks=body.split('coversTasks:')[1].split(/\n\w/)[0].match(/\b\d+\.\d+\b/g);
    for(const task of tasks){assert.ok(guideIds.has(task),e.task);covered.add(task);}
    const sections=[...body.matchAll(/^#+ .+?\{#([^}]+)\}\s*$/gm)].map(m=>m[1]);
    assert.ok(sections.length,e.task);
    const banks=e.n?JSON.parse(read(e.bank)):null;
    if(banks){
      assert.equal(banks.certCode,code);
      assert.equal(banks.examGuideTaskId,e.task);
    }
    const questions=banks?.questions.filter(q=>q.verified===true)??[];
    assert.equal(questions.length,e.n,e.task);
    const counts=new Map();
    for(const q of questions){
      assert.equal(q.examGuideTaskId,e.task);
      assert.ok(sections.includes(q.section),q.id+' '+q.section);
      counts.set(q.section,(counts.get(q.section)??0)+1);
    }
    const pilot=topic.task===e.task;
    let anchor=pilot?topic.section:[...counts].sort((a,b)=>b[1]-a[1])[0]?.[0]??sections[0];
    if(pilot){
      assert.ok(sections.includes(anchor),anchor);
      exam.source=body.match(/^\s+url:\s*["']?(https:\/\/[^"'\s]+)/m)?.[1];
      if(topic.source) {assert.ok(body.includes(topic.source));exam.source=topic.source;}
      if(topic.question){
        const q=questions.find(q=>q.id===topic.question);
        assert.equal(q?.section,anchor,topic.question);
        assert.ok(q.stem&&q.explanation&&q.options.length>=2&&q.options[q.correct]);
        assert.ok(q.sources[0].url.startsWith('https://'));
        exam.source=q.sources[0].url;
        exam.quiz={id:q.id,stem:q.stem,options:q.options,correct:q.correct,why:q.explanation};
      }else assert.equal(e.n,0);
      assert.ok(exam.source);
    }
    const lesson=lessons.get(e.task), applied=lesson?.anchor;
    if(lesson){
      assert(sections.includes(applied),e.task);
      if(e.n) assert(questions.some(q=>q.id===lesson.question && q.section===applied),e.task);
      else assert.equal(lesson.question,undefined,e.task);
    }
    const status=applied?(e.n?'적용 · 확인 문제':'적용 · 문서 복습'):
      (pilot?'HTML 시안만 있음':e.n?'후보 · 장면 작성':'후보 · 문항 대기');
    md+='| '+tasks.join(', ')+' | ['+e.task+'](../../../flutter_app/'+e.md+') | '+(applied??anchor)+' | '+e.n+' | '+(e.audio?'승인':'없음')+' | '+status+' |\n';
  }
  assert.deepEqual(covered,guideIds,code);
  assert.ok(exam.source,code);
  md+='\n';
}
function output(name,text){
  const dest=path.join(__dirname,name);
  if(process.argv.includes('--check')){
    assert.ok(fs.readFileSync(dest,'utf8').replaceAll('\r','')===text,name+' needs regeneration');
  }else fs.writeFileSync(dest,text);
}
output('exam-data.js','// Generated by build-exams.cjs from the local verified question banks.\nconst exams = '+JSON.stringify(exams,null,2)+';\n');
output('coverage.md',md.trimEnd()+'\n');
console.log(exams.map(e=>[e.code,e.docs,e.questions,e.audio].join(' ')).join('\n'));
