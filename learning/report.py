from pathlib import Path
import json,csv,collections
p=Path('iOS/App/Academy')
index=json.load(open(p/'index.json'))
sources={}
doc=['# Katalog Ascend 2.0','','Czas czytania jest szacunkiem przy 195 słowach na minutę, z zaokrągleniem każdego kursu w górę. Ćwiczenia podano oddzielnie. Quiz można powtarzać we własnym tempie.','']
for t in index['tracks']:
 doc.extend(['## '+t['title'],'',t['goal'],'','| Kurs | Rozdziały | Słowa | Czytanie | Ćwiczenie | Pytania |','| --- | ---: | ---: | ---: | ---: | ---: |'])
 for c in index['courses']:
  if c['track']!=t['id']:continue
  l=json.load(open(p/(c['id']+'.json')))
  doc.append('| {title} | {count} | {words} | {minutes} min | {practice} min | {n} |'.format(**c,n=len(l['quiz'])))
  for s in l['sources']:
   assert s['chapters'] and all(i in [ch['id'] for ch in l['chapters']] for i in s['chapters'])
   if s['url'] not in sources:sources[s['url']]=[s,[]]
   sources[s['url']][1].append(c['id']+' ('+', '.join(i.split('-')[-1] for i in s['chapters'])+')')
 doc.append('')
doc+=['## Bibliografia','','W nawiasie podano numery rozdziałów, dla których przydatna jest dana lektura. Oznaczenie b.d. wskazuje brak potwierdzonego roku. Model sprzedaży, materiał producenta i artykuł popularny służą jako kontekst do ćwiczeń.','']
for url,(s,scope) in sources.items():
 doc.append('- '+', '.join(scope)+' — '+s['author']+', ['+s['title']+']('+url+'), '+s['year']+'.')
Path('iOS/docs/COURSES.md').write_text('\n'.join(doc)+'\n')
