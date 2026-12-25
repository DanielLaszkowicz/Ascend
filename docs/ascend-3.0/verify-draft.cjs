// Testuje strukturę wywołań. Nie uruchamia silnika ani serwera Figma.
const fs=require('node:fs'), vm=require('node:vm'), assert=require('node:assert/strict')
const nodes=new Map(),edges=[],colors=[],styles=[]
class Layer{
 constructor(){this.id=String(nodes.size);nodes.set(this.id,this);this.children=[];this.componentProperties={}}
 appendChild(n){this.children.push(n)}
 resize(w,h){assert(w>0&&h>0);this.width=w;this.height=h}
 addComponentProperty(k,t,val){this.componentProperties[k+'#1']=val;return k+'#1'}
 createInstance(){let c=new Layer();c.componentProperties={...this.componentProperties};return c}
 setProperties(v){Object.assign(this.componentProperties,v)}
 createInteractionAsync({actions}){for(let a of actions)edges.push([this.id,a.destinationId])}
}
const layer=()=>new Layer()
const api={currentPage:layer(),loadFontAsync:async()=>{},createFrame:layer,createComponent:layer,createText:layer,
 createTextStyle(){const v={};styles.push(v);return v},
 combineAsVariants:layer,viewport:{scrollAndZoomIntoView(){}},
 variables:{createVariableCollection:()=>({defaultModeId:'local'}),createVariable(name){colors.push(name);return {setValueForMode(_,v){assert(Object.values(v).every(x=>x>=0&&x<=1))}}},setBoundVariableForPaint:p=>p}}
const body=['kit.js','flows.js','figma-draft.js'].map(x=>fs.readFileSync(x,'utf8')).join('\n')
vm.runInNewContext(body+'\ndraft(api)',{api}).then(({count,sets})=>{
 assert.equal(sets,39);assert.equal(count,49);assert.equal(edges.length,49*5+8)
 assert.equal(styles.length,14)
 for(const [id,target] of edges){assert(nodes.has(id));assert(nodes.has(target));assert.equal(nodes.get(target).height,956)}
 const frames=api.currentPage.children.filter(n=>n.width===440&&n.height===956)
 for(const [i,n] of frames.entries())for(const other of frames.slice(i+1)){
 assert(Math.abs(n.x-other.x)>=440||Math.abs(n.y-other.y)>=956,n.name+' x '+other.name)}
 console.log({sets,count,frames:frames.length,edges:edges.length,colors:colors.length,styles:styles.length})
})
