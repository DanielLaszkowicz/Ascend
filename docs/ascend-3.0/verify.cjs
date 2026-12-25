(async()=>{
let b=await require('playwright').chromium.launch({channel:'chrome',args:['--disable-gpu']}),p=await b.newPage({viewport:{width:1352,height:956},reducedMotion:'reduce'}),url=require('url').pathToFileURL(process.cwd()+'/studio.html').href
try{
const errors=[];p.on('pageerror',e=>errors.push(String(e)));p.setDefaultTimeout(4500);await p.goto(url+'?board');console.log(await p.evaluate(()=>[document.images.length,[...document.images].filter(i=>!i.naturalWidth).length,[...document.querySelectorAll('.stage')].map(e=>e.scrollHeight-e.clientHeight)]));await p.screenshot({path:'directions.png',fullPage:true})
await p.screenshot({path:'preview.png',clip:{x:0,y:0,width:1352,height:956}});await p.goto(url+'?days');console.log('day layouts',await p.evaluate(()=>[...document.querySelectorAll('article')].map(e=>[e.querySelector('.cta').getBoundingClientRect().top-[...e.querySelectorAll('.row')].pop().getBoundingClientRect().bottom,e.querySelector('img').naturalWidth])));await p.screenshot({path:'days.png',fullPage:true});await p.goto(url.replace('studio','widgets'));await p.screenshot({path:'widgets.png',fullPage:true});await p.goto(url)
for(let i=0;i<8;i++){await p.evaluate(i=>start(i),i);let n=await p.evaluate(()=>flows[f].length-1)
for(let j=1;j<=n;j++){if(await p.evaluate(()=>document.querySelector('.stage').scrollHeight>665||document.querySelector('.stage').getBoundingClientRect().bottom>document.querySelector('.cta').getBoundingClientRect().top))console.log('overflow',i,j)
if(i===2&&(j===4||j===5)){await p.locator('.choice').last().click();await p.click('.cta');await p.waitForSelector('[role=status]')};if(j===2){await p.click('header button:last-child');await p.click('#view button');await p.click('header button');await p.click('.cta')}
if(await p.locator('.choice').count())await p.locator('.choice').first().click()
if(await p.evaluate(()=>s)!==j)throw Error(i+' '+j);await p.click('.cta')}console.log(i,n,'ok')}
if(errors.length)throw Error(errors.join(' '))
}finally{await b.close()}})()
