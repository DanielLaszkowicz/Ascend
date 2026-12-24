from pathlib import Path
import json,re,hashlib,random,math,shutil,sys
if not __debug__: raise RuntimeError("Wymagana walidacja")
checked=json.loads(Path("learning/review.json").read_text())
out=Path('iOS/App/Academy')
files={}
def dump(name,obj):
 files[out/(name+'.json')]=json.dumps(obj,ensure_ascii=False,indent=1)
def draw(art):
 fn=art+'@3x.png'
 assert (Path('learning/Art')/fn).exists(),fn
 shutil.copyfile(Path('learning/Art')/fn,out/fn)
tracks=[]
courses=[]
texts=set()
def digest(s):return hashlib.sha256(s.encode()).hexdigest()[:12]
for track,cat,label,goal,art,skills in [
 ('hair','Wygląd','Włosy i dobór fryzury','Rozpoznaj, co robią Twoje włosy, i przygotuj konkretną rozmowę z fryzjerem.','wyglad-portret','Obserwacja,Układanie,Dobór cięcia'),
 ('style','Styl','Fundamenty męskiego stylu','Sprawdź proporcje ubrań i zbuduj zestawy na różne okazje.','styl-wieszak','Dopasowanie,Kolor,Kompozycja'),
 ('sales','Kariera','Sprzedaż konsultacyjna','Przeprowadź rozmowę od pierwszego pytania po uzgodnienie kolejnego kroku. Przećwicz też sytuację, w której warto odradzić zakup.','kariera-headset','Słuchanie,Diagnoza potrzeb,Negocjacje,Prezentacja wartości'),
 ('talk','Relacje','Komunikacja interpersonalna','Sprawdzaj, co rozumiesz z rozmowy, i mów jasno o swoich potrzebach.','relacje-kawa','Empatia,Granice,Informacja zwrotna'),
 ('lift','Forma','Podstawy treningu siłowego','Zbuduj pierwszy plan i naucz się korygować go na podstawie dziennika.','forma-kettlebell','Planowanie,Technika,Regeneracja')]:
 draw(art)
 tracks.append(dict(id=track,category=cat,title=label,art=art,goal=goal,skills=skills.split(',')))
 for i in range(1,11 if track=='sales' else 6):
  cid=track+str(i)
  p=Path('learning',cid+'.txt')
  if not p.exists():
   assert '--preview' in sys.argv,cid
   continue
  raw=p.read_text().strip()
  lines=[x.strip() for x in raw.splitlines() if x.strip()]
  title,goal,art=map(str.strip,lines.pop(0).split('|'))
  draw(art)
  chapters=[];summary=[];quiz=[];sources=[];task=None
  for x in lines:
   parts=[y.strip() for y in x[2:].split('|')]
   if x.startswith('# '):
    ch=dict(id=cid+'-'+str(len(chapters)+1),title=x[2:],blocks=[])
    chapters.append(ch)
   elif x.startswith('! '):summary.append(x[2:])
   elif x.startswith('* '):
    a,b,m,d=parts
    task=dict(title=a,instructions=b,minutes=int(m),criteria=d)
   elif x.startswith('? '):
    q,a,b,d,e,n=parts
    options=[a,b,d];random.Random(cid+q).shuffle(options)
    assert len(set(options))==3 and 0<int(n)<=len(chapters)
    quiz.append(dict(prompt=q,options=options,correct=[options.index(a)],explanation=e,chapter=int(n)))
   elif x.startswith('@ '):
    assert len(parts)==4 and parts[-1].startswith('https://'),parts
    author,titleRef,year,url=parts
    kind=next((k for domain,k in [('propercloth','poradnik producenta'),('shopify','model sprzedaży'),('americancrew','opis producenta'),('pubmed','publikacja naukowa'),('openstax','podręcznik'),('acsm.org','zalecenia organizacji'),('nhs.uk','poradnik zdrowotny'),('mayoclinic','poradnik zdrowotny'),('aad.org','poradnik dermatologiczny'),('huthwaite','model sprzedaży'),('skillsengland','standard zawodowy')] if domain in url),'materiał uzupełniający')
    scope={
     'hair1':['3','24'],'hair2':['4'],'hair3':['13'],'hair4':['12','5'],'hair5':['1','1'],
     'style1':['1','2'],'style2':['2'],'style3':['23'],'style4':['12','4'],'style5':['23'],
     'sales1':['2'],'sales2':['2'],'sales3':['24'],'sales4':['12345'],'sales5':['1'],'sales6':['12'],
     'sales7':['67','18'],'sales8':['15'],'sales9':['13'],'sales10':['1'],
     'talk1':['2','2'],'talk2':['234'],'talk3':['12'],'talk4':['346','5'],'talk5':['12345'],
     'lift1':['1','24'],'lift2':['23','14'],'lift3':['2','3','3'],'lift4':['3','2','4'],'lift5':['13','3']
    }
    anchors=[chapters[int(n)-1]['id'] for n in scope[cid][len(sources)]]
    sources.append(dict(id=digest(url),author=author,title=titleRef,year=year,url=url,kind=kind,checked=checked[url],chapters=anchors))
   else:
    kind,text=x.split('|',1) if '|' in x else ('tekst',x)
    assert text not in texts,(cid,text)
    texts.add(text)
    ch['blocks'].append(dict(id=cid+'-'+digest(text),kind=kind,text=text))
  words=sum(len(b['text'].split()) for ch in chapters for b in ch['blocks'])
  if cid=='sales4':
   quiz.append(dict(prompt='Które dwa pytania badają konsekwencje problemu?',options=['Kto jeszcze czeka, gdy system staje?', 'Od kiedy używacie tej wersji?', 'Jak opóźnienie wpływa na termin wysyłki?', 'Co zyskalibyście dzięki automatyzacji?'],correct=[0,2],explanation='Czekający zespół i przesunięcie terminu są skutkami. Wersja opisuje sytuację, a automatyzacja otwiera rozmowę o wartości zmiany.',chapter=4))
  if cid=='sales2':
   quiz.append(dict(prompt='Dopasuj zdania do funkcji. A „Mamy trzy minuty”. B „Chciałbym poznać powód zmiany”. C „Czy możemy tak zacząć?”',options=['A cel, B zgoda, C czas','A czas, B cel, C zgoda','A zgoda, B czas, C cel'],correct=[1],explanation='Najpierw pada granica czasowa. Potem cel rozmowy i pytanie o zgodę na proponowany przebieg.',chapter=1))
  print(cid,words,len(chapters),art)
  assert all(ch['blocks'] for ch in chapters) and task and sources and len(summary)>=2 and len(quiz)>=3,cid
  assert (900<=words<=1800 and 3<=len(chapters)<=6) or (2200<=words<=3600 and 5<=len(chapters)<=9),cid
  courses.append(dict(id=cid,title=title,goal=goal,art=art,track=track,version=digest(raw+json.dumps(quiz,ensure_ascii=False)),words=words,minutes=math.ceil(words/195),count=len(chapters),headings=[ch['title'] for ch in chapters],practice=task['minutes'],prompt=task['instructions'].split('. ')[0].rstrip('.')+'.'))
  dump(cid,dict(chapters=chapters,summary=summary,quiz=quiz,task=task,sources=sources))
base=json.load(open('iOS/Shared/base.json'))
insights=[x['id'] for x in base['cards'] if 150<=sum(len((x.get(k) or '').split()) for k in ['summary','body','action','caution','test','why'])<=350 and x.get('sources') and x.get('area')!='hard' and not x['id'].startswith('clinic')]
assert len(insights)>=15
dump('index',dict(courses=courses,tracks=[t for t in tracks if any(c['track']==t['id'] for c in courses)],insights=insights))
print(len(courses),sum(c['words'] for c in courses),sum(c['minutes'] for c in courses),sum(c['practice'] for c in courses),len(insights))

assert len(set(c['art'] for c in courses))==len(courses)
assert not set(c['art'] for c in courses).intersection(t['art'] for t in tracks)
for path,data in files.items():
 path.write_text(data)
