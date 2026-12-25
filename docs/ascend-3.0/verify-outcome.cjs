const assert=require('node:assert')
;(async()=>{
let b=await require('playwright').chromium.launch({channel:'chrome',args:['--disable-gpu']})
try{
const p=await b.newPage({viewport:{width:440,height:956}}),errors=[]
p.on('pageerror',e=>errors.push(String(e)));p.setDefaultTimeout(5000)
await p.goto(require('url').pathToFileURL(process.cwd()+'/outcome.html').href)
await p.screenshot({path:'outcome.png'})
for(let pass of [true,false]){
 await p.click('text=Powtórz quiz')
 for(let n of [0,1,0]){await p.locator('.answer').nth(pass?n:1-n).click();await p.click('.primary')}
 assert.equal(await p.evaluate(()=>score),3)
 assert.equal(await p.evaluate(()=>last),pass?3:0)
}
await p.click('text=Otwórz ćwiczenie');await p.click('.primary')
assert.equal(await p.evaluate(()=>done),true)
await p.click('text=Zobacz próbę');await p.click('.primary')
assert.equal(await p.evaluate(()=>done),false)
assert.deepEqual(errors,[])
}finally{await b.close()}})()
