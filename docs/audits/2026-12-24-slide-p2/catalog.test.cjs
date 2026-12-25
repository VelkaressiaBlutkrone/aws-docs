// Run from flutter_app after building the local preview. See README.md.
const { chromium } = require(process.argv[2] || 'playwright');
const { createServer } = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const base = path.resolve('build/slides-p3');
const out = path.resolve('build/p3-images');
fs.mkdirSync(out, { recursive: true });
const server = createServer((req, res) => {
  const pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
  const file = path.resolve(base, '.' + (pathname === '/' ? '/index.html' : pathname));
  if (!file.startsWith(base + path.sep) || !fs.existsSync(file) || !fs.statSync(file).isFile()) {
    return res.writeHead(404).end();
  }
  const types = {'.mp3':'audio/mpeg', '.js':'application/javascript', '.json':'application/json', '.wasm':'application/wasm', '.html':'text/html; charset=utf-8', '.woff2':'font/woff2', '.png':'image/png'};
  res.setHeader('Content-Type', types[path.extname(file)] || 'application/octet-stream');
  const size = fs.statSync(file).size;
  const range = /^bytes=(\d+)-(\d*)$/.exec(req.headers.range || '');
  const start = range ? Number(range[1]) : 0;
  const end = range?.[2] ? Math.min(Number(range[2]), size - 1) : size - 1;
  res.setHeader('Accept-Ranges', 'bytes');
  if (start > end) return res.writeHead(416).end();
  if (range) {
    res.statusCode = 206;
    res.setHeader('Content-Range', 'bytes ' + start + '-' + end + '/' + size);
  }
  res.setHeader('Content-Length', end - start + 1);
  fs.createReadStream(file, {start, end}).pipe(res);
});

const crypto = require('node:crypto');
const read = f => JSON.parse(fs.readFileSync(f, 'utf8'));
const hash = f => crypto.createHash('sha256').update(fs.readFileSync(f)).digest('hex');
const audio = path.join(base, 'assets/slide-voice');
const catalog = read(path.join(audio, 'catalog.json'));
const jobs = read('build/p3-review/lessons.json');
const filter = process.argv[3]?.split(',') || [];
const rate = Number(process.env.REVIEW_RATE || 5);
const resume = process.env.REVIEW_RESUME === '1';
const report = path.resolve('build/p3-review/web');
fs.mkdirSync(report, {recursive: true});
const targets = Object.entries(jobs).filter(([id, job]) =>
  catalog[job.lesson] && (!filter.length || filter.some(p=>id.startsWith(p))));
assert(targets.length);
if (process.env.REVIEW_ALL === '1') assert.equal(targets.length, Object.keys(jobs).length);

server.listen(0, '127.0.0.1', async () => {
  let browser;
  const root = 'http://127.0.0.1:' + server.address().port;
  const failures = [];
  let pass = 0, reused = 0;
  try {
    browser = await chromium.launch({args: ['--mute-audio']});
    async function run([width, height], entries) {
      const mobile = width < 500;
      let page;
      const errors = [], requests = [];
      async function open() {
        page = await browser.newPage({
          viewport: {width, height}, isMobile: mobile, hasTouch: mobile,
          locale: 'ko-KR', serviceWorkers: 'block'
        });
        page.setDefaultTimeout(18000);
        page.on('pageerror', e => errors.push(e.message));
        await page.addInitScript(speed => {
          const play = HTMLMediaElement.prototype.play;
          window.starts = [];
          HTMLMediaElement.prototype.play = function(...args) {
            window.starts.push(this.currentTime);
            window.media = this;
            this.playbackRate = speed;
            return play.apply(this, args);
          };
        }, rate);
        await page.route('**/*', r => {
          const u = new URL(r.request().url());
          if (u.pathname.endsWith('.mp3')) requests.push(u.pathname);
          return u.origin === root || (u.origin === 'https://www.gstatic.com' && u.pathname.startsWith('/firebasejs/'))
            ? r.continue() : r.abort();
        });
      }
      for (const [id, job] of entries) {
        const key = id+'-'+width;
        const saved = path.join(report, key+'.json');
        const digest = catalog[job.lesson];
        if (resume && fs.existsSync(saved) && read(saved).digest === digest) {reused++;continue}
        errors.length = requests.length = 0;
        const first = !page;
        if (first) await open();
        const lines = job.lines.length, total = lines + (job.quiz ? 3 : 1);
        const button = name => page.getByRole('button', {name, exact:true});
        const press = async name => mobile ? button(name).tap() : button(name).click();
        // Playwright's default polling interval can exceed a short slide at
        // accelerated speed. Observe the accessible label without backoff.
        const step = async n => {
          const label = page.getByRole('progressbar', {name: new RegExp('\\b'+n+' / '+total)});
          const deadline = Date.now()+25000;
          while (Date.now()<deadline) {
            if (await label.count()) return;
            await page.waitForTimeout(65);
          }
          throw Error('Missing step '+n+' / '+total);
        };
        const snap = suffix => page.screenshot({path:path.join(out, key+'-'+suffix+'.png')});
        try {
          const addr = new URL(job.lesson, root);
          const parts = addr.pathname.split('/');
          const dir = path.join(audio, parts[2], parts[4], parts[6], addr.searchParams.get('v'));
          const meta = read(path.join(dir,'track.json'));
          assert.equal(hash(path.join(dir,'track.json')),digest);
          assert.equal(hash(path.join(dir,meta.audio+'.mp3')),meta.audio);
          assert.equal(meta.startsMs.length,lines);
          await page.evaluate(()=>{window.starts=[];});
          await page.goto(root+'/#'+job.lesson);
          if (first) {
            await page.waitForSelector('flutter-view canvas',{state:'attached'});
            await page.locator('flt-semantics-placeholder').evaluate(e=>e.click());
          }
          await step(1);
          await button('검수 음성').waitFor({state:'visible'});
          assert.deepEqual(await page.evaluate(()=>window.starts), []);
          assert(requests.some(p=>p.endsWith(meta.audio+'.mp3')));
          await press('검수 음성');
          await button('음성 일시정지').waitFor({state:'visible'});
          await press('음성 일시정지');
          const pause = await page.evaluate(()=>[window.media.paused, window.media.currentTime]);
          assert(pause[0]);
          await press('검수 음성');
          assert(Math.abs((await page.evaluate(()=>window.starts.at(-1)))-pause[1])<0.15);
          for (let n=2;n<=lines+1;n++) {
            await step(n);
            if (n===5 && (id.endsWith('t1-1') || id==='saa-t3-7')) await snap('compare');
          }
          const end = await page.evaluate(()=>[window.media.ended, window.media.paused, window.media.duration]);
          assert(end[0] && end[1]);
          assert(Math.abs(end[2]*1000-meta.durationMs)<=150);
          if (job.quiz) assert(await button('답 확인').isDisabled());
          else await button('학습 문서로 돌아가기').waitFor({state:'attached'});
          assert.equal(await button('음성 일시정지').count(),0);
          assert.deepEqual(errors,[]);
          if (id.endsWith('t1-1') || id==='saa-t3-7') await snap('finish');
          fs.writeFileSync(saved,JSON.stringify({id,width,height,rate,digest,lines,durationMs:meta.durationMs,quiz:job.quiz}));
          console.log('PASS',key,++pass);
        } catch(e) {
          failures.push(key);
          console.error('FAIL',key,String(e).slice(0,250),errors.slice(-1), (await page.locator('body').ariaSnapshot()).slice(0,120));
          await snap('failure').catch(()=>{});
          await page.close(); page = undefined;
          if(failures.length>=6) break;
        }
      }
      await page?.close();
    }
    const pieces = Number(process.env.REVIEW_WORKERS || 1);
    await Promise.all([[1366,820],[390,844],[320,568]].flatMap(size =>
      Array.from({length:pieces},(_,i)=>run(size,targets.filter((_,j)=>j%pieces===i)))));
    console.log(JSON.stringify({pass,reused,failures}));
    assert.equal(pass+reused,targets.length*3);
  } catch (e) {
    console.error(e);
    process.exitCode=1;
  } finally {
    await browser?.close();
    server.close();
  }
});
