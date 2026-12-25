"""Produce the local review page and a portable set of MP3s (never the Sound state)."""
import html
import shutil
from zipfile import ZipFile, ZIP_DEFLATED, ZIP_STORED

from slide_voice_review import AUDIO, APP, PILOT, REVIEW, load, sha

# 청취 중 불명확했던 발음과 편집 연결부를 대본에서 바로 찾는다.
LISTEN = {
    'aif-t2-3': (5, '앱의 호출과 응답 처리'),
    'aif-t4-1': (4, '입력이나 출력'),
    'aip-t4-1': (12, '차감량과 청구 대상'),
    'saa-t1-1': (12, '실행 역할을 연결해'),
    'saa-t3-7': (1, '에이엘비에 연결하려면'),
    'saa-t3-8': (4, '퍼블릭 브이아이에프'),
    'clf-t2-3': (2, '사용자와 인증 수단'),
    'dea-t3-2': (8, '질의 정의를 공유하면'),
    'dva-t1-2': (1, '시간 초과'),
    'dva-t2-2': (9, '사용할 키'),
    'scs-t3-1': (2, '요청을 검사할지'),
    'scs-t4-1': (7, '격리된 앱과 계정 로그인'),
    'scs-t5-3': (8, '암호화 키와 키 저장소'),
}

HEADER = """<!doctype html>
<html lang="ko"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>구름사다리 · 강의 청취실</title>
<style>
@font-face{font-family:Pretendard;src:url('fonts/PretendardVariable.woff2')}
@font-face{font-family:JetBrains;src:url('fonts/JetBrainsMono-Regular.ttf')}
:root{--bg:#fbfaf8;--panel:#fff;--line:#e7e4de;--ink:#1b2430;--sub:#5c6573;--link:#0b6b61;--pale:#def3ef}
:root[data-theme=dark]{color-scheme:dark;--bg:#14181f;--panel:#1b212b;--line:#3a4350;--ink:#e8eaed;--sub:#9aa4b2;--link:#7de0d3;--pale:#13302d}
*{box-sizing:border-box}
body{background:var(--bg);color:var(--ink);margin:0;font:17px/1.65 Pretendard,sans-serif;word-break:keep-all;overflow-wrap:anywhere}
main{max-width:900px;margin:auto;padding:24px 16px 80px}
header,form,nav,.files{display:flex;flex-wrap:wrap;gap:8px;align-items:center}
header{justify-content:space-between;padding-bottom:16px;border-bottom:1px solid var(--line)}
a,button{color:var(--link)}a{display:inline-flex;align-items:center;min-height:48px;padding-inline:8px;text-underline-offset:4px}
input,button,select{background:var(--panel);min-height:48px;font:inherit;color:inherit;border-radius:8px;border:1px solid var(--line);padding:8px 16px}
button,summary{cursor:pointer}
:focus-visible{outline:3px solid var(--link);outline-offset:3px}
input{flex:1;min-width:180px}
form{margin-top:24px}
h1{font-size:clamp(28px,5vw,40px);line-height:1.25;margin:32px 0 8px}
p{margin:8px 0 16px;color:var(--sub)}
code,time{font:14px JetBrains,monospace;color:var(--link)}
#count{font-size:15px;margin:16px 0}
#check[aria-pressed=true]{background:var(--pale);border-color:var(--link)}
.jump{display:block;margin:4px 0 12px;text-align:left}
details{border-top:1px solid var(--line);padding:0 8px}
details[open]{background:var(--panel);padding-bottom:16px}
summary{min-height:64px;padding:16px 0;font-weight:600}
summary code{margin:0 16px 0 4px}
time{float:right;padding-top:4px}
audio{width:100%;height:54px}
.files{font-size:15px;margin:4px 0 12px}
section button{display:grid;width:100%;grid-template-columns:52px 1fr;gap:12px;text-align:left;align-items:center;font-size:16px;border:0;border-radius:0;border-bottom:1px solid var(--line);padding:12px 8px}
section button[aria-current=true]{background:var(--pale);border-left:3px solid var(--link);font-weight:600}
@media(max-width:550px){main{padding-top:16px}summary code{display:inline-block;margin:0 8px}summary span{display:block;margin-top:4px}time{float:none}form>*{flex:1}details{padding-inline:4px}}
@media(max-width:550px){
 form{display:grid;grid-template-columns:minmax(0,1fr) auto}
 #exam{min-width:0;padding:8px}
 #check{grid-column:2;grid-row:1;font-size:15px;white-space:nowrap;padding:8px}
 #q{grid-column:1/-1;min-width:0}
}
@media(max-width:300px){form{display:flex;flex-direction:column;align-items:stretch}}
</style></head><body><main>
<header><strong>구름사다리 · 슬라이드 강의</strong><button id="theme" type="button">다크 모드</button></header>
<h1>강의 청취실</h1>
<p>한국어 강사 음성 검수본입니다. 강의를 열고 문장을 선택하면 그 구간부터 들을 수 있습니다. 마지막 설명에서 재생이 끝납니다.</p>
<form role="search" onsubmit="return false">
<select aria-label="시험" id="exam"><option value="">전체 시험</option>__EXAMS__</select>
<input id="q" type="search" aria-label="강의 찾기" placeholder="제목·문서 번호·대본 검색">
<button id="check" type="button" aria-pressed="false">발음 확인할 강의만</button>
</form>
<p id="count" role="status"></p>
<div id="lessons">
"""
FOOTER = """</div></main>
<script>
const el=id=>document.getElementById(id), theme=el('theme');
const setTheme=dark=>{
 document.documentElement.dataset.theme=dark?'dark':'light';
 theme.textContent=dark?'라이트 모드':'다크 모드';
};
try{setTheme(localStorage.getItem('awsdocs.theme.v1')==='dark')}catch{}
theme.onclick=()=>{
 setTheme(document.documentElement.dataset.theme!=='dark');
 try{localStorage.setItem('awsdocs.theme.v1',document.documentElement.dataset.theme)}catch{}
};
const all=[...document.querySelectorAll('details')];
const check=el('check');
check.onclick=()=>{
 check.setAttribute('aria-pressed',String(check.getAttribute('aria-pressed')!=='true'));
 filter();
};
function filter(){
 let n=0;
 for(const d of all){
  const skip=(el('exam').value&&el('exam').value!==d.dataset.exam)||
    (check.getAttribute('aria-pressed')==='true'&&!d.querySelector('.jump'))||
    !d.textContent.toLowerCase().includes(el('q').value.toLowerCase().trim());
  d.hidden=skip;if(skip)d.open=false;else n++;
 }
 el('count').textContent=n?'강의 '+n+'편 · 공개 전 검수용':'검색 결과가 없습니다.';
}
el('q').oninput=el('exam').onchange=filter;filter();
for(const d of all){
 const a=d.querySelector('audio'),buttons=[...d.querySelectorAll('section button')];
 const jump=d.querySelector('.jump');
 if(jump)jump.onclick=()=>buttons[Number(jump.dataset.step)-1].click();
 d.ontoggle=()=>{if(!d.open)a.pause()};
 a.onplay=()=>{for(const b of document.querySelectorAll('audio'))if(a!==b&&!b.paused)b.pause()};
 a.ontimeupdate=()=>{
  const i=buttons.findLastIndex(b=>+b.dataset.at<=a.currentTime);
  buttons.forEach((b,j)=>b.setAttribute('aria-current',String(i===j)));
 };
 for(const b of buttons)b.onclick=async()=>{
  try{a.currentTime=+b.dataset.at;await a.play()}
  catch(e){
   if(e.name==='AbortError')return;
   d.querySelector('[role=status]').textContent='음원을 열 수 없습니다. 파일 위치를 확인해 주세요.';
  }
 };
}
</script></body></html>"""


def clock(ms):
    return f'{ms//60000:02}:{ms//1000%60:02}'


def gallery(archive):
    jobs = load(REVIEW / 'lessons.json')
    index = load(AUDIO / 'catalog.json')
    items = []
    exams = set()
    total = 0
    files = []
    fontdir = AUDIO / 'fonts'
    fontdir.mkdir(exist_ok=True)
    for name in ('PretendardVariable.woff2','JetBrainsMono-Regular.ttf'):
        if not archive:
            shutil.copyfile(APP / 'assets/fonts' / name, fontdir/name)
    for task, job in sorted(jobs.items(), key=lambda row: [
            row[0].split('-')[0], *map(int,row[0].split('t')[-1].split('-'))]):
        if task == PILOT or job['lesson'] not in index:
            continue
        folder = AUDIO / task
        meta = load(folder / 'track.json')
        if (sha(folder / 'track.json') != index[job['lesson']] or
                sha(folder / f'{task}.mp3') != meta['audio'] or
                meta['script'] != job['script']):
            raise ValueError(task)
        exam = job['lesson'].split('/')[2]
        exams.add(exam)
        total += meta['durationMs']
        title = html.escape(job['title'])
        body = [f'<details data-exam="{exam}" id="{task}">',
                f'<summary><code>{exam} · {task}</code><time>{clock(meta["durationMs"])}</time> <span>{title}</span></summary>']
        mp3 = f'{task}/{task}.mp3'
        wav = f'{task}/{task}.wav'
        if not archive and sha(AUDIO / wav) != load(folder / 'measurements.json')['wav']:
            raise ValueError(task)
        body.append(f'<audio controls preload="none" aria-label="{title}" src="{mp3 if archive else wav}"></audio>')
        body.append('<div role="status"></div><div class="files">')
        if not archive:
            body.append(f'<a download href="{wav}">WAV 다운로드</a>')
        body.append(f'<a download href="{mp3}">MP3 다운로드</a></div>')
        if task in LISTEN:
            step, label = LISTEN[task]
            at = clock(meta['startsMs'][step-1])
            body.append(f'<button class="jump" type="button" data-step="{step}">{at} · {html.escape(label)} 듣기</button>')
        body.append('<section aria-label="구간별 대본">')
        for ms, text in zip(meta['startsMs'],job['lines'],strict=True):
            body.append(f'<button data-at="{ms/1000}"><code>{clock(ms)}</code><span>{html.escape(text)}</span></button>')
        items.append('\n'.join(body+['</section></details>']))
        files.extend([AUDIO / mp3, folder / 'track.json'])
    options = ''.join(f'<option>{e}</option>' for e in sorted(exams))
    page = HEADER.replace('__EXAMS__',options)+'\n'.join(items)+FOOTER
    if archive:
        page = '\n'.join(line for line in page.splitlines() if not line.startswith('@font-face'))
        page = page.replace('JetBrains,monospace', '"JetBrains Mono",monospace')
        with ZipFile(AUDIO/'lectures-mp3.zip','w',ZIP_STORED) as z:
            z.writestr('index.html',page,compress_type=ZIP_DEFLATED)
            for f in files:
                z.write(f, f.relative_to(AUDIO).as_posix())
        with ZipFile(AUDIO/'lectures-mp3.zip') as z:
            if z.testzip() is not None:
                raise ValueError('Archive verification failed')
    else:
        (AUDIO/'index.html').write_text(page,encoding='utf-8')
    print(len(items), 'lessons, duration in ms', total)


if __name__ == '__main__':
    gallery(False)
    gallery(True)
