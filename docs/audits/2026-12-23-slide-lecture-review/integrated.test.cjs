// node integrated.test.cjs [Playwright module path] [optional screenshot directory]
const {chromium}=require(process.argv[2]||'playwright');
const assert=require('node:assert/strict');
const path=require('node:path');
const {pathToFileURL}=require('node:url');
const file=pathToFileURL(path.join(__dirname,'integrated.html')).href;
const sizes=[[1366,820],[390,844],[320,568],[844,390],[360,720],[412,915],[768,1024],[961,700],[1024,768],[1440,900]];
(async()=>{
  const browser=await chromium.launch();
  try{
    const failures=[];
    for(const [width,height] of sizes){
      const page=await browser.newPage({viewport:{width,height},hasTouch:width<=960});
      page.setDefaultTimeout(3000);
      page.on('pageerror',e=>failures.push(e.message));
      page.on('requestfailed',r=>failures.push(r.url()));
      await page.goto(file);
      await page.evaluate(()=>document.fonts.ready);
      const click=loc=>page.locator(loc).click();
      const snap=async label=>{
        if(!process.argv[3])return;
        await page.mouse.move(0,0);
        await page.screenshot({path:path.join(process.argv[3],'d3-i'+width+label+'.png')});
      };
      const state=()=>page.evaluate(()=>[step,panel,timer!==null]);
      const check=async()=>{
        const issues=await page.evaluate(()=>{
          const errors=new Set();
          function measure(){
            if(document.documentElement.scrollWidth>innerWidth)errors.add('page');
            for(const el of document.querySelectorAll('button,a,input,td,th,#film,.reading,#tools,#hits,#lab,#transport,#page,.bar,#network,.schema,.between,.part')){
              if(!el.offsetWidth||!el.offsetHeight)continue;
              const name=el.id||el.textContent.trim().slice(0,18);
              if(el.matches('a,button,input')&&(el.offsetWidth<48||el.offsetHeight<48))errors.add('tap '+name);
              if(!el.matches('input')&&el.scrollWidth>el.clientWidth+2)errors.add('overflow '+name);
            }
          }
          if(!compact.matches||!panel){
            const restore=step;
            for(let n=0;n<total;n++){
              if(n===quiz+1)answer=0;
              go(n);
              measure();
              if(panel==='lab'&&n===quiz-1)break;
            }
            go(restore);
          }else measure();
          return [...errors];
        });
        if(issues.length)failures.push([width,await state(),issues]);
      };
      const bounds=()=>page.evaluate(()=>['advance','film','response','hits'].map(id=>Math.round(document.getElementById(id).getBoundingClientRect().bottom)));
      await check();
      const initial=await bounds();
      assert.ok(initial[0]<=height);
      await snap('home');
      await click('#auto');
      await click('#explore');
      assert.deepEqual(await state(),[0,'search',false]);
      await check();
      await page.fill('#query','비용');
      await page.keyboard.press('ArrowRight');
      assert.equal((await state())[0],0);
      await click('#hits button');
      assert.deepEqual(await state(),[7,width<=960?null:'search',false]);
      if(width>960)await click('#dismiss');
      await click('#back');
      await click('#keep');
      await click('#explore');
      await click('#resetSearch');
      await snap('search');
      await click('#saved');
      assert.equal(await page.locator('#hits button').count(),1);
      await page.keyboard.press('Escape');
      assert.deepEqual(await state(),[6,null,false]);
      await click('#film [data-jump="9"]');
      await click('#advance');
      await click('#advance');
      await click('#experiment');
      await check();
      await page.keyboard.press('ArrowRight');
      assert.deepEqual(await state(),[11,'lab',false]);
      for(const [index,choice] of ['no','yes','no'].entries()){
        if(index)await click('#another');
        assert.equal(await page.textContent('#caseNumber'),(index+1)+' / 3');
        await click('[data-guess='+choice+']');
        assert.equal(await page.getAttribute('#response','data-ok'),'true');
      }
      const labBounds=await bounds();
      assert.ok(labBounds[2]<=height);
      await check();
      await snap('lab');
      await click('[data-guess=yes]');
      assert.equal(await page.getAttribute('#response','data-ok'),'false');
      await click('#resume');
      assert.deepEqual(await state(),[11,null,false]);
      await click('#experiment');
      assert.equal(await page.getAttribute('#response','data-ok'),'false');
      await click('#resetLab');
      assert.equal(await page.textContent('#caseNumber'),'1 / 3');
      await click('#dismiss');
      await click('#advance');
      assert.deepEqual(await state(),[12,null,false]);
      await click('#theme');
      await click('#film [data-jump="15"]');
      assert.equal(await page.isDisabled('#advance'),true);
      await click('[data-answer="0"]');
      await click('#advance');
      await snap('dark');
      await click('#back');
      await click('[data-answer="1"]');
      await click('#advance');
      assert.equal(await page.locator('.correct').count(),1);
      await click('#advance');
      await click('#advance');
      assert.deepEqual(await state(),[0,null,false]);
      if(width===1440){
        await click('#explore');
        await page.setViewportSize({width:390,height:844});
        await page.locator('#tools:modal').waitFor();
        await page.setViewportSize({width,height});
        await page.locator('#tools[open]:not(:modal)').waitFor();
        await click('#dismiss');
        await page.evaluate(()=>go(14));
        await click('#auto');
        await page.waitForFunction(()=>step===quiz,null,{timeout:8000});
        assert.deepEqual(await state(),[15,null,false]);
      }
      console.log(width,initial.slice(0,2),labBounds[2],failures.length);
      await page.close();
    }
    assert.deepEqual(failures,[]);
    console.log('PASS');
  }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1});
