// Run after tool/slide_voice_gallery.py from flutter_app.
const {chromium} = require(process.argv[2] || 'playwright');
const fs = require('node:fs');
const path = require('node:path');
const {pathToFileURL, fileURLToPath} = require('node:url');
const assert = require('node:assert/strict');
const archive = process.argv[3];
const originals = path.join(__dirname,'audio');
const root = archive ? path.resolve(archive) : originals;
const index = pathToFileURL(path.join(root, 'index.html')).href;
const expected = Object.keys(JSON.parse(fs.readFileSync(path.join(originals,'catalog.json')))).length-1;
(async()=>{
  const browser = await chromium.launch({args:['--mute-audio']});
  try {
    for (const [width,height] of [[1366,820],[390,844],[320,568]]) {
      const page = await browser.newPage({viewport:{width,height},hasTouch:width<500,isMobile:width<500});
      const errors = [];
      page.on('pageerror', e=>errors.push(e.message));
      await page.goto(index);
      await page.evaluate(()=>document.fonts.ready);
      assert((await page.locator('#check').boundingBox()).height < 64);
      const rows = page.locator('details');
      assert.equal(await rows.count(),expected);
      for(const [wav,links,cues] of await rows.evaluateAll(items=>items.map(d=>[
        d.querySelector('audio').src, [...d.querySelectorAll('a')].map(a=>a.href),
        d.querySelectorAll('section button').length]))) {
        assert.deepEqual(links,archive?[wav]:[wav,wav.replace(/wav$/, 'mp3')]);
        assert([12,15].includes(cues));
        assert(links.every(link=>fs.statSync(fileURLToPath(link)).size>0));
      }
      await page.locator('#check').click();
      assert.equal(await page.locator('details:visible').count(),13);
      await page.locator('#q').fill('질의 정의를 공유하면');
      const review = page.locator('#dea-t3-2');
      await review.locator('summary').click();
      await review.locator('.jump').click();
      await page.waitForFunction(()=>{
        const a=document.querySelector('#dea-t3-2 audio');
        const t=Number(document.querySelectorAll('#dea-t3-2 section button')[7].dataset.at);
        return a.readyState>=3 && !a.paused && a.currentTime>=t && a.currentTime<t+3;
      });
      await page.locator('#check').click();
      await page.locator('#q').fill('');
      const target = page.locator('#mla-t1-2');
      await page.locator('#exam').selectOption('MLA-C01');
      await page.locator('#q').fill('mla-t1-2');
      await page.waitForFunction(()=>document.querySelector('#dea-t3-2 audio').paused);
      assert.equal(await page.locator('details:visible').count(),1);
      await target.locator('summary').click();
      await target.locator('section button').nth(2).click();
      await page.waitForFunction(()=>{
        const a=document.querySelector('#mla-t1-2 audio');
        return a.readyState>=3 && !a.paused && a.currentTime>13.8;
      });
      const w = await page.evaluate(()=>document.documentElement.scrollWidth);
      assert(w<=width, [w,width]);
      await page.evaluate(()=>window.scrollTo(0,0));
      await page.screenshot({path:'build/p3-review/gallery-'+(archive?'mp3-':'')+width+'.png'});
      await page.locator('#theme').click();
      await page.locator('#q').fill('zzz');
      await page.waitForFunction(()=>document.querySelector('#mla-t1-2 audio').paused);
      assert.deepEqual(errors,[]);
      console.log('PASS',width,expected);
      await page.close();
    }
  } finally {await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
