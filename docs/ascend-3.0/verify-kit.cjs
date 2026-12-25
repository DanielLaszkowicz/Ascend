const assert=require('node:assert')
;(async()=>{
let b=await require('playwright').chromium.launch({channel:'chrome',args:['--disable-gpu']})
try{
const p=await b.newPage({viewport:{width:830,height:1020}}),errors=[]
p.on('pageerror',e=>errors.push(String(e)))
await p.goto(require('url').pathToFileURL(process.cwd()+'/library.html').href)
await p.screenshot({path:'library.png'})
console.log(await p.evaluate(()=>{
let total=0,bad=[]
for(let i=0;i<kit.length;i++)for(let s of ['N',...kit[i][1].replace('X','Z X').split(' ')]){
 render(i,s);total++;if(phone.innerText.includes('undefined')||phone.scrollWidth>440||phone.scrollHeight>956)bad.push([kit[i][0],s])
}
return {total,bad}
}));assert.deepEqual(errors,[])
}finally{await b.close()}})()
