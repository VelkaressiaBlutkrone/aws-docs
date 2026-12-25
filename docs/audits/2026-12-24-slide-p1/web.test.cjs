// From flutter_app: node ../docs/audits/2026-12-24-slide-p1/web.test.cjs [playwright path] [comma-separated task prefixes] [--review]
const { chromium } = require(process.argv[2] || 'playwright');
const { createServer } = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const base = path.resolve('build/slides-p1');
const out = path.resolve('build/p1-images');
fs.mkdirSync(out, { recursive: true });
const server = createServer((req, res) => {
  const pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
  const file = path.resolve(base, '.' + (pathname === '/' ? '/index.html' : pathname));
  if (!file.startsWith(base + path.sep) || !fs.existsSync(file) || !fs.statSync(file).isFile()) {
    return res.writeHead(404).end();
  }
  const types = {'.js':'application/javascript', '.json':'application/json', '.wasm':'application/wasm', '.html':'text/html; charset=utf-8', '.woff2':'font/woff2', '.png':'image/png'};
  res.setHeader('Content-Type', types[path.extname(file)] || 'application/octet-stream');
  fs.createReadStream(file).pipe(res);
});

// Read the published crosswalk, so a wrong link in the audit fails the test.
const rows = ['../2026-12-24-slide-all/README.md', 'README.md'].flatMap(name =>
  fs.readFileSync(path.join(__dirname, name), 'utf8').split(/\r?\n/)
);
const samples = rows.flatMap(line => {
  const cells = line.split('|').map(c => c.trim());
  if (!cells[1]?.match(/^\[[A-Z]{3}-C\d\d\]/)) return [];
  const code = cells[1].slice(1,8);
  const [, title, link] = cells[3].match(/^\[(.+)\]\((.*\.md)\)$/);
  const file = path.resolve(__dirname, link);
  const name = path.basename(file, '.md');
  const task = code === 'CLF-C02' ? 'clf-' + name : name;
  const anchor = cells[4].slice(1,-1);
  const exam = task.split('-')[0];
  assert.equal(file, path.resolve('assets/content', exam, name + '.md'));
  assert.equal(fs.readFileSync(file, 'utf8').split('{#' + anchor + '}').length, 2, task);
  const hasQuiz = code !== 'DVA-C03';
  const bankFile = file.replace(/\.md$/, '.questions.json');
  let correct;
  if (hasQuiz) {
    const id = cells[5].split('`')[1];
    assert.equal(path.resolve(__dirname, cells[5].split('](')[1].slice(0,-1)), bankFile);
    const bank = JSON.parse(fs.readFileSync(bankFile, 'utf8'));
    assert.equal(bank.certCode, code);
    assert.equal(bank.examGuideTaskId, task);
    assert.equal(bank.domain, Number(cells[2]));
    const q = bank.questions.find(q => q.verified && q.id === id && q.section === anchor);
    assert(q && q.options[q.correct], task);
    correct = q.correct;
  } else {
    assert.equal(cells[5], '문서 복습');
    assert(!fs.existsSync(bankFile));
  }
  const meta = path.resolve('assets/audio', exam, task, 'audio_meta.json');
  const approved = fs.existsSync(meta) && JSON.parse(fs.readFileSync(meta, 'utf8')).reviewStatus === 'approved';
  assert.equal(cells[6] || '없음', approved ? '승인' : '없음', task);
  return [[code, task, anchor, title, hasQuiz, approved, path.basename(bankFile), correct]];
});
const tasks = ['saa', 'clf', 'dva', 'mla', 'soa', 'dea', 'aif', 'scs', 'aip'].flatMap(ex =>
  fs.readdirSync(path.resolve('assets/content', ex))
    .filter(file => /^(?:[a-z]+-)?t\d+-\d+\.md$/.test(file))
    .map(file => (ex === 'clf' ? 'clf-' : '') + path.basename(file, '.md'))
);
assert.deepEqual(samples.map(s => s[1]).sort(), tasks.sort(), '문서별 강의 목록 불일치');
const review = process.argv.includes('--review');
const prefix = process.argv[3] === '--review' ? '' : process.argv[3];
const jobs = samples.filter(([,task]) => !prefix || prefix.split(',').some(p => task.startsWith(p)));
assert(jobs.length > 0);

server.listen(0, '127.0.0.1', async () => {
  let browser;
  try {
    browser = await chromium.launch();
    const root = 'http://127.0.0.1:' + server.address().port;
    async function checkSize([width, height]) {
      const mobile = width < 500;
      const page = await browser.newPage({
        viewport: {width, height}, isMobile: mobile, hasTouch: mobile, locale:'ko-KR', serviceWorkers:'block'
      });
      // CertDetailPage loads the exam's banks together. Later topics reuse rootBundle.
      const errors = [], audio = [], banks = new Set();
      await page.addInitScript(() => {
        window.audioStarts = 0;
        document.addEventListener('play', () => window.audioStarts++, true);
      });
      page.setDefaultTimeout(30000);
      page.on('pageerror', e => errors.push(e.message));
      await page.route('**/*', route => {
        const url = new URL(route.request().url());
        if (url.pathname.endsWith('.mp3')) audio.push(url.pathname);
        if (url.pathname.endsWith('.questions.json')) banks.add(path.basename(url.pathname));
        const sdk = url.origin === 'https://www.gstatic.com' && url.pathname.startsWith('/firebasejs/');
        return url.origin === root || sdk ? route.continue() : route.abort();
      });
      for (const [code, task, anchor, title, hasQuiz, approved, bank, correct] of jobs) {
        const total = task === 'saa-t3-7' ? 18 : hasQuiz ? 15 : 13;
        console.log('OPEN', task, width);
        audio.length = 0;
        const snap = name => page.screenshot({path: path.join(out, task+'-'+width+'-'+name+'.png')});
        const target = '/cert/'+code+'/study/'+task;
        await page.goto(root+'/#'+target+'/slides/'+anchor+'?v=1');
        if (task === jobs[0][1]) {
          await page.waitForSelector('flutter-view canvas', {state:'attached'});
          await page.locator('flt-semantics-placeholder').evaluate(e=>e.click());
        }
        const button = name => page.getByRole('button', {name, exact: typeof name === 'string'});
        const press = async name => {
          const control = button(name);
          await control.waitFor({state: 'visible'});
          if (mobile) await control.tap();
          else await control.click();
        };
        const step = n => page.getByRole('progressbar', {name: new RegExp('\\b' + n + ' / ' + total)}).waitFor({state:'attached'});
        await step(1);
        await page.getByRole('progressbar', {name: title}).waitFor({state:'attached'});
        await button(hasQuiz ? '6 확인 문제' : '6 마무리').waitFor({state:'attached'});
        assert.equal(banks.has(bank), hasQuiz, task);
        if (review) {
          await press(hasQuiz ? '6 확인 문제' : '6 마무리');
          await step(hasQuiz ? total - 2 : total);
          if (hasQuiz) {
            await press(new RegExp('^' + String.fromCharCode(65 + correct) + '[.] '));
            await press('답 확인');
            await step(total - 1);
            await page.getByText('정답입니다.', {exact: true}).first().waitFor({state:'attached'});
            await snap('graded');
            await press('정리');
          }
          await step(total);
          await button('학습 문서로 돌아가기').waitFor({state:'attached'});
          await snap('review');
          await press('처음부터');
          await step(1);
          assert.deepEqual(errors, []);
          assert.equal(await page.evaluate(() => window.audioStarts), 0, task);
          console.log('PASS', task, width);
          continue;
        }
        await snap('start');
        assert.equal(await button('문서 오디오').count(), approved ? 1 : 0, task);
        await press('다음');
        await step(2);
        await press('조건 실험');
        await press(/^2[.] /);
        await press('판단 근거 보기');
        await button('판단 근거 접기').waitFor({state:'attached'});
        await snap('lab');
        await press('강의로 돌아가기');
        await button('판단 근거 접기').waitFor({state:'detached'});
        await step(2);
        await press(/^뒤로/);
        await page.waitForURL(url => url.hash.startsWith('#'+target+'?'));
        const returned = new URL(page.url().split('#')[1], root);
        assert.equal(returned.searchParams.get('at'), anchor);
        await button(/이 절의 슬라이드 강의/).waitFor({state:'attached'});
        await page.getByRole('progressbar', {name:new RegExp('2 / ' + total)}).waitFor({state:'detached'});
        await snap('return');
        // Returning to a document can preload metadata. Requests stay local or are
        // intercepted above. No media may start playing without a user action.
        for (const url of audio) {
          assert(approved && url.includes('/' + task + '/'), task + ' ' + url);
        }
        assert.equal(await page.evaluate(() => window.audioStarts), 0, task);
        assert.deepEqual(errors, []);
        console.log('PASS', task, width);
      }
      await page.close();
    }
    await Promise.all([[1366,820],[390,844],[320,568]].map(checkSize));
    console.log('PASS total', jobs.length * 3);
  } catch(e) {
    console.error(e);
    process.exitCode = 1;
  } finally {
    await browser?.close();
    server.close();
  }
});
