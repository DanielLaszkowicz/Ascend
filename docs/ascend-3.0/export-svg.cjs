// Eksport plansz z zachowaniem tekstów i kształtów. Ryciny 2A pozostają w lokalnym checkoutcie.
const fs=require('node:fs'),path=require('node:path')
;(async()=>{
 const b=await require('playwright').chromium.launch({channel:'chrome',args:['--disable-gpu']})
 try{
 const p=await b.newPage({viewport:{width:1352,height:956},reducedMotion:'reduce'})
 const url=require('node:url').pathToFileURL(path.resolve('studio.html')).href
 fs.mkdirSync('svg',{recursive:true})
 for(const mode of ['board','days']){
 await p.goto(url+'?'+mode)
 const items=await p.evaluate(()=>Array.from(document.querySelectorAll('article'),root=>{
 const main=root.getBoundingClientRect(),esc=s=>s.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')
 const num=x=>Math.round(x*10)/10
 const hex=c=>{let v=c.match(/\d+/g);return v?'#'+v.slice(0,3).map(n=>Number(n).toString(16).padStart(2,'0')).join(''):'#19191b'}
 function rect(x,y,w,h,r,c){return '<rect x="'+num(x)+'" y="'+num(y)+'" width="'+num(w)+'" height="'+num(h)+'" rx="'+num(r)+'" fill="'+c+'"/>'}
 function walk(e){
 let r=e.getBoundingClientRect(),x=r.x-main.x,y=r.y-main.y,w=r.width,h=r.height,css=getComputedStyle(e),bg=css.backgroundColor,radius=parseFloat(css.borderRadius)||0
 let s='<g id="'+esc((e.getAttribute('class')||e.tagName).trim().replaceAll(' ','-'))+'-'+count+++'">'
 if(bg!=='rgba(0, 0, 0, 0)')s+=rect(x,y,w,h,radius,hex(bg))
 if(css.borderBottomStyle==='solid')s+=rect(x,y+h-1,w,1,0,hex(css.borderBottomColor))
 if(e.tagName==='IMG'){
 let name=e.getAttribute('src').split('/').pop()
 s+='<image x="'+num(x)+'" y="'+num(y)+'" width="'+w+'" height="'+h+'" preserveAspectRatio="xMidYMid meet" xlink:href="../../../iOS/App/Editorial2A/Production/'+esc(name)+'"/>'
 }else if(e.tagName==='svg'){
 s+='<svg x="'+num(x)+'" y="'+num(y)+'" width="'+w+'" height="'+h+'" viewBox="0 0 360 320" font-family="Arial" font-size="17">'+e.innerHTML+'</svg>'
 }else if(e.tagName==='PROGRESS'){
 s+=rect(x,y+2,w,5,3,'#45454b')+rect(x,y+2,w*e.value/e.max,5,3,'#f59d43')
 }else for(let t of e.childNodes){
 if(t.nodeType===1){s+=walk(t);continue}
 if(t.nodeType!==3||!t.textContent.trim())continue
 let lines=[],range=new Range()
 for(let j=0;j<t.length;j++){
 range.setStart(t,j);range.setEnd(t,j+1);let box=range.getBoundingClientRect()
 if(!box.width)continue
 let last=lines.at(-1)
 if(!last||Math.abs(last.top-box.top)>1){last={top:box.top,x:box.x-main.x,y:box.y-main.y+box.height*.81,str:''};lines.push(last)}
 last.str+=t.textContent[j]
 }
 for(let line of lines)s+='<text x="'+num(line.x)+'" y="'+num(line.y)+'" fill="'+hex(css.color)+'" font-size="'+parseFloat(css.fontSize)+'" font-family="'+(css.fontFamily.includes('Georgia')?'Georgia':'Helvetica Neue, Arial')+'" font-weight="'+css.fontWeight+'" letter-spacing="'+(parseFloat(css.letterSpacing)||0)+'">'+esc(line.str)+'</text>'
 }
 return s+'</g>'
 }
 let count=0
 return '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="440" height="956" viewBox="0 0 440 956">'+walk(root)+rect(157,11,126,37,18,'#000000')+rect(147,941,146,5,2.5,'#ffffff')+'</svg>'
 }))
 items.forEach((v,i)=>fs.writeFileSync('svg/'+(mode==='days'?'Dzien-'+String(i+1).padStart(2,'0'):'ABC'[i%3]+'-'+['Dzisiaj','Odkrywaj','Atlas','Kurs','Profil'][Math.floor(i/3)])+'.svg',v))
 }
 await p.setViewportSize({width:440,height:956})
 await p.goto(require('node:url').pathToFileURL(path.resolve('svg/C-Dzisiaj.svg')).href)
 await p.screenshot({path:'/tmp/asc30vector.png'})
 }finally{await b.close()}
})()
