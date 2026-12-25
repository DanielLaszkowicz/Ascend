// Body for use_figma, preceded by flows.js and "const tokens = " + design-tokens.json.
// Run once, only in a new private empty document. Synthetic strings only.
const samples=[["Navigation/Bar", "P D", "Wstecz　　Kurs", "Wróć do poprzedniego widoku"], ["Navigation/Tabs", "P S", "Dzisiaj　 Odkrywaj　 Atlas　 Zdrowie　 Profil", "Wybierz kartę"], ["Header/Page", "P", "Dzisiaj", "3 zadania · 18 min"], ["Header/Section", "X P", "Plan dnia", "1 z 3"], ["Input/Search", "P L E", "Szukaj w kursach", "Wpisz fragment nazwy"], ["Input/Category", "S P", "Wszystkie　 Kariera　 Relacje", "Wybierz temat"], ["Input/Segment", "S P D", "Dzień　　 Tydzień", "Okres"], ["Button/Primary", "P D L", "Dodaj na dziś", ""], ["Button/Secondary", "P D", "Wróć do kursu", ""], ["Button/Icon", "P S D", "☆", "Zapisz materiał"], ["Card/Course", "P C K", "Słuchanie w praktyce", "Kurs • 5 min"], ["Card/Article", "P S", "Jak zacząć rozmowę", "Artykuł • 3 min"], ["Card/Mission", "P C K E", "Jedno pytanie", "Praktyka • 5 min"], ["Row/Routine", "P C D", "Rozgrzewka głosu", "5 min"], ["Row/Habit", "P C", "Zapisz wniosek", "Wieczorem"], ["Progress/Bar", "C L", "Postęp dnia", "1 z 3"], ["Progress/Ring", "C", "Próby", "1 z 3"], ["Calendar/Week", "P S", "Pn　 Wt　 Śr　 Cz　 Pt　 So　 Nd", "9　 10　 11　 12　 13　 14　 15"], ["Calendar/Date", "S D", "Piątek, 12 marca", "16.30"], ["Data/Stat", "L E", "4 z 6 prób", "Ten tydzień"], ["Notice/Banner", "E P", "Praktyka dodana", "Otwórz plan"], ["Sheet/Bottom", "X", "Przenieś zadanie", "Dzisiaj • Jutro • Wybierz datę"], ["Sheet/Full", "D E", "Zaplanuj dzień", "Dodaj jedno zadanie na początek"], ["Navigation/Toolbar", "P D S", "Anuluj　　 Nowe zadanie　　 Zapisz", ""], ["Quiz/Option", "P S D", "Zapytam o punkt odniesienia", "Wybierz odpowiedź"], ["Quiz/Feedback", "C E X", "Sprawdź, co oznacza cena", "Pytanie o porównanie pomaga ustalić przyczynę obiekcji."], ["Reader/Knowledge", "X", "Parafraza", "Powiedz własnymi słowami, co usłyszałeś."], ["Reader/Exercise", "P C E", "Podsumuj odpowiedź", "Sprawdź z rozmówcą, czy trafnie oddajesz jego intencję."], ["Health/Evidence", "P X", "Ocena źródeł", "Brak recenzji eksperta"], ["Card/Product", "P S X", "Grzebień", "Cena w PLN do sprawdzenia"], ["Card/Health", "P X K", "Pytania przed wizytą", "Co zmieni wynik badania?"], ["Atlas/Node", "P S K C", "Słuchanie", "1 z 2 kursów"], ["Atlas/Connection", "S K", "Potrzeby　 ───→　 Słuchanie", "Powiązanie tematyczne"], ["Atlas/Detail", "X K C", "Słuchanie", "Rozmowa • 2 kursy"], ["State/Empty", "P", "Dzień bez zadań", "Dodaj zadanie"], ["State/Loading", "L", "Otwieranie kursu", "Zachowujemy Twoją pozycję"], ["State/Error", "E P", "Nie udało się otworzyć kursu", "Spróbuj ponownie"], ["State/Offline", "P", "Brak połączenia", "Treść z urządzenia nadal dostępna"], ["State/Completion", "C P", "Praktyka ukończona", "Zapisz wniosek"]]
async function draft(api) {
 const page=api.currentPage
 if(page.children.length) throw Error('Wymagana pusta strona')
 const regular={family:'Inter',style:'Regular'},bold={family:'Inter',style:'Semi Bold'}
 await Promise.all([regular,bold].map(x=>api.loadFontAsync(x)))
 const collection=api.variables.createVariableCollection('Ascend • Kolor'), vars={}
 function paint(key){
  const hex=tokens.color[key], n=parseInt(hex.slice(1,7),16)
  const color={r:(n>>16)/255,g:((n>>8)&255)/255,b:(n&255)/255}
  const a=hex.length===9?parseInt(hex.slice(-2),16)/255:1
  if(!vars[key]){
   const variable=api.variables.createVariable(key,collection,'COLOR')
   variable.setValueForMode(collection.defaultModeId,{...color,a})
   vars[key]=variable
  }
  return [api.variables.setBoundVariableForPaint({type:'SOLID',color,opacity:a},'color',vars[key])]
 }
 for(const key of Object.keys(tokens.color)) if(typeof tokens.color[key]==='string')paint(key)
 for(const key of Object.keys(tokens.type)){
  const style=api.createTextStyle(),spec=tokens.type[key]
  style.name='Ascend/'+key;style.fontName=spec.weight==='regular'?regular:bold
  style.fontSize=spec.size;style.lineHeight={unit:'PIXELS',value:spec.line}
 }
 function place(parent,node,x,y,w,h,name,bg){
  parent.appendChild(node);node.name=name;node.resize(w,h);node.x=x;node.y=y
  node.fills=bg?paint(bg):[];return node
 }
 function label(parent,value,x,y,width,size,key='primary',strong=false){
  const t=api.createText();parent.appendChild(t);t.fontName=strong?bold:regular;t.fontSize=size
  t.characters=value;t.name=value.slice(0,42);t.resize(width,Math.ceil(size*1.3));t.textAutoResize='HEIGHT'
  t.fills=paint(key);t.x=x;t.y=y;return t
 }
 const actions=['accent','pressed','disabled','accent'].map((col,i)=>{
  const c=place(page,api.createComponent(),i*435,-300,404,56,'State='+['Default','Pressed','Disabled','Loading'][i],col)
  c.layoutMode='HORIZONTAL';c.primaryAxisSizingMode='FIXED';c.counterAxisSizingMode='FIXED'
  c.primaryAxisAlignItems='CENTER';c.counterAxisAlignItems='CENTER';c.cornerRadius=17
  const txt=label(c,i===3?'Zapisywanie…':'Kontynuuj',0,0,350,17,'ink',true);txt.textAlignHorizontal='CENTER'
  const prop=c.addComponentProperty('Podpis','TEXT','Kontynuuj')
  txt.componentPropertyReferences={characters:prop}
  return c
 })
 const set=api.combineAsVariants(actions,page);set.name='Button/Primary';set.x=0;set.y=-300
 const index=place(page,api.createFrame(),0,0,440,956,'00 • ASCEND — Product Design 3.0','background')
 label(index,'ASCEND   /   3.0',20,74,400,32,'accent',true)
 const jump=(node,target)=>node.createInteractionAsync({trigger:{type:'ON_CLICK'},actions:[{type:'NAVIGATE_TO',destinationId:target.id,transition:{type:'INSTANT'}}]})
 function screen(raw,x,y,name,dir=2){
  const [title,copy,action,options]=raw.split('|')
  const root=place(page,api.createFrame(),x,y,440,956,name,'background')
  const back=label(root,'‹ Wstecz',18,72,160,17,'secondary')
  const exit=label(root,'Zamknij',339,72,90,17,'secondary')
  label(root,title,18,134,404,dir===0?39:34,'primary',true)
  const body=place(root,api.createFrame(),18,255,404,460,'Treść',dir===0?'background':'hero')
  body.cornerRadius=22
  label(body,'ASCEND    /    '+name,18,20,368,13,'accent',true)
  label(body,copy,18,62,368,dir===0?22:18)
  if(options)options.split(';').forEach((v,i)=>label(body,'○   '+v,18,225+i*53,368,17))
  else if(title==='Atlas') ['Wygląd','Kariera','Relacje','Styl','Forma'].forEach((v,i)=>{
   const px=[25,147,274,48,252][i],py=[132,223,132,338,338][i]
   const n=place(body,api.createFrame(),px,py,84,64,v,i===1?'accent':'interactive');n.cornerRadius=30
   label(n,v,12,22,72,14,i===1?'ink':'primary')
  })
  else {
   const plate=place(body,api.createFrame(),18,230,368,dir===1?80:180,'Slot ilustracji • lokalny odpowiednik 2A','elevated')
   plate.cornerRadius=16;label(plate,'Ilustracja   /   '+title,15,20,330,16,'secondary')
  }
  const c=actions[0].createInstance();root.appendChild(c);c.x=18;c.y=788
  const prop=Object.keys(c.componentProperties).find(k=>k.startsWith('Podpis'))
  if(prop)c.setProperties({[prop]:action})
  label(root,'Dzisiaj      Odkrywaj      Atlas      Zdrowie      Profil',23,878,400,15,'secondary')
  return {root,back,exit,c}
 }
 let count=0
 for(let i=0;i<flows.length;i++){
  const group=flows[i], row=group.slice(1).map((v,j)=>screen(v,530+j*500,i*1040,group[0]+' / '+(j+1)))
  const link=label(index,(i+1)+'     '+group[0],22,162+i*82,390,22)
  await jump(link,row[0].root)
  for(let j=0;j<row.length;j++){
   const r=row[j];await jump(r.back,j?row[j-1].root:index)
   await jump(r.c,j===row.length-1?index:row[j+1].root)
   const paused=place(page,api.createFrame(),4300+j*500,i*1040,440,956,'Pauza / '+group[0]+' '+(j+1),'background')
   label(paused,group[0],18,130,404,32)
   await jump(r.exit,paused)
   await jump(label(paused,'Wznów',18,630,400,24,'accent'),r.root)
   await jump(label(paused,'Wszystkie ścieżki',18,720,400,20),index)
   count++
  }
 }
 for(let j=0;j<compare.length;j++)for(let k=0;k<3;k++)screen(compare[j],k*500,8500+j*1040,'ABC'[k]+' / '+compare[j].split('|')[0],k)
 days.forEach((v,i)=>screen(v,1800+(i%4)*500,8500+Math.floor(i/4)*1040,'Dzień '+(i+1)))
 // Dalsze zestawy stanów powstają z syntetycznych etykiet, bez kodu Swift.
 const stateKeys={N:'Default',P:'Pressed',D:'Disabled',S:'Selected',C:'Completed',K:'Locked',E:'Error',L:'Loading',X:'Expanded',Z:'Collapsed'}
 const notes={P:'Naciśnięty',D:'Niedostępny',S:'Wybrano',C:'Wykonano',K:'Sprawdź wymagania',E:'Nie zapisano. Spróbuj ponownie.',L:'Wczytywanie…',X:'Pokaż mniej',Z:'Pokaż więcej'}
 const library=[]
 for(let i=0;i<samples.length;i++){
  const [name,states,value,detail]=samples[i]
  if(name==='Button/Primary')continue
  const y=14500+i*340
  label(page,name,0,y,500,24,'primary',true)
  const variants=['N',...states.replace('X','Z X').split(' ')].map((state,j)=>{
   const bg=state==='P'?'interactive':state==='S'?'elevated':'hero'
   const c=place(page,api.createComponent(),j*445,y+52,404,195,'State='+stateKeys[state],bg)
   c.cornerRadius=name.startsWith('Button/')?16:22
   c.layoutMode='VERTICAL';c.primaryAxisSizingMode='AUTO';c.counterAxisSizingMode='FIXED'
   c.paddingLeft=20;c.paddingRight=20;c.paddingTop=20;c.paddingBottom=20;c.itemSpacing=10
   const color=state==='D'?'disabled':state==='C'?'success':state==='E'?'error':state==='S'?'accent':'primary'
   const txt=label(c,value,0,0,364,18,color,true)
   const key=c.addComponentProperty('Treść','TEXT',value)
   txt.componentPropertyReferences={characters:key}
   if(state!=='Z'&&detail)label(c,detail,0,0,364,15,'secondary')
   if(name.startsWith('Progress/')){
    const bar=place(c,api.createFrame(),0,0,364,6,'Postęp','interactive')
    place(bar,api.createFrame(),0,0,state==='C'?364:120,6,'Wartość','accent')
   }
   if(notes[state])label(c,notes[state],0,0,364,14,state==='D'?'muted':color)
   return c
  })
  const group=api.combineAsVariants(variants,page);group.name=name;group.x=0;group.y=y+52
  library.push(group.id)
 }
 const widgets=[
 ['Small / zadanie','Jedno pytanie','5 min',170,170],
 ['Small / lekcja','Parafraza','Wznów lekcję',170,170],
 ['Small / plan','1 z 3','Plan dnia',170,170],
 ['Medium / plan','Jedno pytanie • 5 min','Refleksja • 3 min',364,170],
 ['Medium / kurs','Wróć do lekcji','Parafraza • 5 min',364,170],
 ['Large / dzień','Cel • Uważniej słuchać','4 z 6 prób\n\n✓   Rozgrzewka głosu\n○   Jedno pytanie\n○   Krótka refleksja\n\nWznów kurs →',364,370],
 ['Lock / akcja','Kolejna misja','5 min',180,76],
 ['Lock / postęp','1 z 3','Dzisiaj',140,76],
 ['Lock / skrót','Czytaj','Otwórz',140,76]
 ]
 widgets.forEach(([name,title,copy,w,h],j)=>{
  const v=place(page,api.createFrame(),3000+(j%3)*410,14500+Math.floor(j/3)*420,w,h,name,'hero')
  v.cornerRadius=h<100?14:24
  if(h>100)label(v,'ASCEND',16,18,w-32,12,'accent',true)
  label(v,title,16,h>100?52:10,w-32,h>100?18:15,'primary',true)
  label(v,copy,16,h>100?106:38,w-32,h>100?16:13,'secondary')
 })
 api.viewport.scrollAndZoomIntoView([index])
 return {start:index.id,count,sets:library.length+1}
}
