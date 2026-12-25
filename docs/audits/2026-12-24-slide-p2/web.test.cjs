// Run from flutter_app after building the local preview. See README.md.
const { chromium } = require(process.argv[2] || 'playwright');
const { createServer } = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const ordinary = process.argv.includes('--ordinary');
const damaged = process.argv.includes('--damaged');
assert(!(ordinary && damaged));
const base = path.resolve(ordinary ? 'build/slides-p2-ordinary' : 'build/slides-p2');
const out = path.resolve('build/p2-images');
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

server.listen(0, '127.0.0.1', async () => {
  let browser;
  try {
    browser = await chromium.launch({args: ['--mute-audio']});
    const root = 'http://127.0.0.1:' + server.address().port;
    async function checkSize([width, height]) {
      const mobile = width < 500;
      const page = await browser.newPage({
        viewport: {width, height}, isMobile: mobile, hasTouch: mobile,
        locale: 'ko-KR', serviceWorkers: 'block'
      });
      const errors = [], requests = [];
      page.setDefaultTimeout(16000);
      page.on('pageerror', e => errors.push(e.message));
      await page.addInitScript(() => {
        // Includes the slide player's detached HTMLAudioElement.
        const play = HTMLMediaElement.prototype.play;
        window.starts = [];
        HTMLMediaElement.prototype.play = function(...args) {
          window.starts.push(this.currentTime);
          window.lastMedia = this;
          return play.apply(this, args);
        };
      });
      await page.route('**/*', route => {
        const url = new URL(route.request().url());
        if (url.pathname.includes('/slide-voice/')) requests.push(url.pathname);
        if (damaged && url.pathname.endsWith('.mp3')) {
          return route.fulfill({contentType:'audio/mpeg', body: Buffer.from('wrong file')});
        }
        const sdk = url.origin === 'https://www.gstatic.com' && url.pathname.startsWith('/firebasejs/');
        return url.origin === root || sdk ? route.continue() : route.abort();
      });
      const snap = name => page.screenshot({path: path.join(out, 'mla-t1-1-'+width+'-'+name+'.png')});
      const button = name => page.getByRole('button', {name, exact: typeof name === 'string'});
      const press = async name => mobile ? button(name).tap() : button(name).click();
      const step = n => page.getByRole('progressbar', {name: new RegExp('\\b' + n + ' / 15')}).waitFor({state:'attached'});
      const stopped = async () => assert(await page.evaluate(() => window.lastMedia.paused));
      try {
        const checked = damaged ? page.waitForResponse(r=>r.url().endsWith('.mp3')) : null;
        await page.goto(root+'/#/cert/MLA-C01/study/mla-t1-1/slides/formats?v=1');
        await page.waitForSelector('flutter-view canvas', {state:'attached'});
        await page.locator('flt-semantics-placeholder').evaluate(e=>e.click());
        await step(1);
        if (ordinary || damaged) {
          if (checked) await (await checked).finished();
          await press('6초 자동 넘김');
          await step(2);
          await press('자동 넘김 정지');
          await press('다음');
          await step(3);
          assert.equal(await button('검수 음성').count(), 0);
          assert.deepEqual(await page.evaluate(() => window.starts), []);
          assert.equal(requests.filter(p => p.endsWith('.mp3')).length, damaged ? 1 : 0);
          if (ordinary) assert.deepEqual(requests, []);
          assert.deepEqual(errors, []);
          console.log('PASS', ordinary ? 'ordinary' : 'damaged', width);
          return;
        }
        await button('검수 음성').waitFor({state:'visible'});
        assert.deepEqual(await page.evaluate(() => window.starts), []);
        assert(requests.some(p=>p.endsWith('.mp3')));
        await snap('ready');
        await press('검수 음성');
        await step(2);
        await press('음성 일시정지');
        await stopped();
        const pausedAt = await page.evaluate(() => window.lastMedia.currentTime);
        await press('검수 음성');
        assert(Math.abs((await page.evaluate(() => window.starts.at(-1))) - pausedAt) < 0.15);
        await press('다음');
        await step(3);
        await stopped();
        await press('검수 음성');
        assert(Math.abs((await page.evaluate(() => window.starts.at(-1))) - 18.68) < 0.15);
        await press('조건 실험');
        await stopped();
        await press('강의로 돌아가기');
        await press('1 시작 상황');
        await step(1);
        await press('검수 음성');
        console.log('PLAY', width);
        for (let n = 2; n <= 13; n++) {
          await step(n);
          if (n === 5 || n === 10 || n === 13) await snap('step-'+n);
          console.log('STEP', width, n);
        }
        await stopped();
        assert(await page.evaluate(() => window.lastMedia.ended));
        assert(await button('답 확인').isDisabled());
        assert.equal(await button('음성 일시정지').count(), 0);
        assert.deepEqual(errors, []);
        console.log('PASS', width);
      } catch (e) {
        console.error(width, errors, requests.slice(-4), (await page.locator('body').ariaSnapshot()).slice(-1050));
        throw e;
      } finally {
        await page.close();
      }
    }
    await Promise.all([[1366,820],[390,844],[320,568]].map(checkSize));
  } catch (e) {
    console.error(e);
    process.exitCode = 1;
  } finally {
    await browser?.close();
    server.close();
  }
});
