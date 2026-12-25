// node exams.test.cjs [Playwright module path] [optional screenshot directory]
const {chromium}=require(process.argv[2]||'playwright');
const {pathToFileURL}=require('node:url');
const path=require('node:path');
const assert=require('node:assert/strict');
const topics=require('./topics.js');
const catalog=pathToFileURL(path.join(__dirname,'exams.html')).href;
const sizes=[[1366,820],[390,844],[320,568],[844,390],[360,720],[412,915],[768,1024],[961,700],[1024,768],[1440,900]];
(async()=>{
  const browser=await chromium.launch();
  const errors=[];
  try{
    let stages=0;
    for(const [width,height] of sizes){
      const mobile=width<=960;
      const page=await browser.newPage({viewport:{width,height},isMobile:mobile,hasTouch:mobile});
      page.setDefaultTimeout(3500);
      page.on('pageerror',e=>errors.push(e.message));
      page.on('requestfailed',r=>errors.push(r.url()));
      const click=selector=>mobile?page.tap(selector):page.click(selector);
      const snap=async label=>{
        if(!process.argv[3])return;
        await page.mouse.move(0,0);
        if(mobile)await page.waitForTimeout(350);
        await page.screenshot({path:path.join(process.argv[3],'d3-ex'+width+'-'+label+'.png')});
      };
      await page.goto(catalog);
      await page.evaluate(()=>document.fonts.ready);
      assert.equal(await page.locator('#waiting a').count(),0);
      assert.equal(await page.locator('#available a').count(),Object.keys(topics).length);
      assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
      if(width===1366||width===390)await snap('catalog');
      const blocked=await page.locator('#waiting p').allTextContents();
      for(const code of [...blocked,'UNKNOWN']){
        await page.goto(catalog.replace('exams.html','integrated.html?exam='+code));
        await page.waitForURL('**/exams.html#unavailable');
        assert.ok(await page.isVisible('#notice'));
      }
      for(const [code,t] of Object.entries(topics)){
        await click('a[href$="'+code+'"]');
        await page.waitForSelector('#heading');
        await page.evaluate(()=>document.fonts.ready);
        assert.equal(await page.title(),code+' · '+t.title);
        assert.ok((await page.getAttribute('footer a','href')).endsWith('/'+code+'/study/'+t.task+'?at='+t.section));
        const metrics=await page.evaluate(()=>{
          const bad=new Set();
          const measure=()=>{
            if(document.documentElement.scrollWidth>innerWidth)bad.add('page');
            for(const el of document.querySelectorAll('button,input,a,td,th,#transport,#art,#page,.between,.sequence,.bar,#lab,#tools,#film')){
              if(!el.offsetWidth||!el.offsetHeight)continue;
              const name=el.id||el.textContent.trim().slice(0,18);
              if(el.matches('a,button,input')&&(el.offsetWidth<48||el.offsetHeight<48))bad.add('tap '+name);
              if(el.tagName!=='INPUT'&&el.scrollWidth>el.clientWidth+2)bad.add('overflow '+name);
            }
          };
          for(let n=0;n<total;n++){
            if(n>quiz)answer=rightAnswer;
            go(n);
            measure();
          }
          go(0);
          toggleTools('search');measure();closeTools();
          toggleTools('lab');measure();closeTools();
          return {bad:[...bad],total};
        });
        stages+=metrics.total;
        if(metrics.bad.length)errors.push([width,code,metrics.bad]);
        if(width===1366||width===390){
          assert.equal(await page.evaluate(()=>saved.size),0);
          await click('#auto');
          await click('#explore');
          assert.equal(await page.evaluate(()=>timer),null);
          await page.fill('#query',t.useDns?'비용':t.cases[1][0]);
          await click('#hits button[data-jump]');
          assert.equal(await page.evaluate(()=>chapterAt(step)),2);
          if(!mobile)await click('#dismiss');
          await click('#keep');
          await click('#explore');
          await click('#resetSearch');
          await click('#saved');
          assert.equal(await page.locator('#hits button').count(),1);
          await click('#dismiss');
          await click('#film button:nth-child(4)');
          const before=await page.evaluate(()=>step);
          await click('#experiment');
          for(let n=0;n<3;n++){
            if(n)await click('#another');
            assert.equal(await page.textContent('#caseNumber'),(n+1)+' / 3');
            if(t.useDns){
              await click('[data-guess="'+(n===1?'yes':'no')+'"]');
              assert.equal(await page.getAttribute('#response','data-ok'),'true');
            }else{
              assert.equal(await page.textContent('#reason'),'');
              await click('#reveal');
              assert.ok((await page.textContent('#reason')).includes(t.cases[n][3]));
            }
          }
          if(code==='SOA-C03'||code==='DVA-C03')await snap(code+'-lab');
          await click('#resetLab');
          assert.equal(await page.textContent('#caseNumber'),'1 / 3');
          await click('#resume');
          assert.equal(await page.evaluate(()=>step),before);
          await click('#film button:last-child');
          if(t.question){
            if(code==='AIP-C01')await snap(code+'-quiz');
            assert.ok(await page.isDisabled('#advance'));
            assert.equal(await page.evaluate(()=>exam.quiz.id),t.question);
            const index=await page.evaluate(()=>rightAnswer);
            await click('[data-answer="'+((index+1)%4)+'"]');
            await click('#advance');
            assert.equal(await page.locator('.miss').count(),1);
            assert.equal(await page.getAttribute('.correct','data-answer'),String(index));
            await click('#back');
            await click('[data-answer="'+index+'"]');
            await click('#advance');
            assert.ok((await page.textContent('#caption')).includes('정답입니다.'));
            await click('#advance');
          }else{
            assert.equal(await page.locator('[data-answer]').count(),0);
            assert.ok((await page.textContent('#art')).includes('검증 문항이 없습니다'));
          }
          await click('#advance');
          assert.equal(await page.evaluate(()=>step),0);
        }
        await click('.bar a');
        await page.waitForSelector('#available a');
      }
      console.log(width,'x',height,'stages',stages,'errors',JSON.stringify(errors.slice(0,3)));
      await page.close();
    }
    assert.deepEqual(errors,[]);
  }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1});
