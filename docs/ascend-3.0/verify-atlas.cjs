const assert=require('node:assert')
;(async()=>{
let b=await require('playwright').chromium.launch({channel:'chrome',args:['--disable-gpu']})
try{
const p=await b.newPage({viewport:{width:440,height:956}}),errors=[]
p.on('pageerror',e=>errors.push(String(e)))
await p.goto(require('url').pathToFileURL(process.cwd()+'/atlas.html').href)
await p.screenshot({path:'atlas-world.png'})
console.log(await p.evaluate(()=>{
 const seen=new Set(),lessons=new Set()
 function visit(id){
 if(seen.has(id))throw Error(id)
 seen.add(id);go(id)
 if(nodes[id][4])for(let c of nodes[id][4].split(' ')){go(id,c);lessons.add(c);prev();if(current!==id||course)throw Error('return')}
 ids.filter(k=>nodes[k][1]===id).forEach(visit);prev()
 }
 ids.filter(k=>!nodes[k][1]).forEach(visit)
 if(seen.size!==94||lessons.size!==30)throw Error('missing')
 return [seen.size,lessons.size]
}))
await p.fill('input','słuchanie');await p.click('section>button');await p.click('text=Słuchanie w praktyce');await p.click('text=Wróć do węzła');await p.click('header button:first-child');assert.equal(await p.inputValue('input'),'słuchanie');await p.fill('input','');await p.selectOption('select','Bez materiału');assert.equal(await p.locator('section>button').count(),4);assert.deepEqual(errors,[])
}finally{await b.close()}})()
