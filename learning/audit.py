import json,csv
from pathlib import Path
src=json.load(open('iOS/Shared/base.json'))
cards=src['cards']
out=Path('iOS/App/Academy')
index=json.load(open(out/'index.json'))
known={x['id'] for x in index['courses']}
groups='''hair1|Kierunek wzrostu|0
hair4|Objętość|59
style5|Warstwy i kołnierze|1
sales2|Otwarcie rozmowy|2 80
portrait|Ogniskowa i oświetlenie|3 23 49 66
style2|Proporcje i nogawka|4 71
style1|Dopasowanie ubrania|25 87
sales7|Rozmowa o cenie|5 11
talk1|Zainteresowanie rozmówcą|6 19 31
lift1|Plan minimum|7 61
video|Montaż i utrzymanie uwagi|8 24 29 75 86
hair3|Konsultacja przed cięciem|9 70
scent|Test zapachu|10 72
style4|Szafa kapsułowa|12
profile|Opis i portret w profilu|13 77 78
publication|Plan publikacji|14 35 76 85
sleep|Sen i poranek|15 60 63
brows|Brwi i światło|16 56 68
makeup|Korektor i makijaż|17 55 69
sales8|Uzgodnienia po spotkaniu|18
food|Posiłek na zmianie|20 62
lift4|Dziennik obciążeń|21
lift5|Korekta planu|33
work|Praca zmianowa|22
surgery|Decyzje przed zabiegiem|26 46 47 48 81
bite|Diagnostyka zgryzu|27 40 41 82
eyes|Ocena okolicy powiek|28 36 37 67
sales4|Badanie potrzeb|30 79
style3|Barwy przy twarzy|32
sales10|Analiza rozmowy|34
chin|Chirurgia brody|38 39
teeth|Stomatologia|42
filler|Powikłania wypełniaczy|43
nose|Funkcja nosa|44
scalp|Utrata włosów|45 58
face|Ryzyka domowych metod|50 51 52 83
skin|Tolerancja kosmetyków|53 54 57
media|Krytyczna ocena przekazów|64 65 74
posture|Chód i postawa|73
sales5|Od potrzeby do oferty|84
consent|Zgoda i granice|88'''
by={}
for line in groups.splitlines():
 target,topic,ids=line.split('|')
 nums=list(map(int,ids.split()))
 for i in nums:
  assert i not in by
  by[i]=target,topic,nums
assert sorted(by)==list(range(len(cards)))
links={}
with open('iOS/docs/CONTENT_AUDIT.csv','w') as f:
 w=csv.writer(f)
 w.writerow(['id','tytuł','kategoria','temat','powiązane','ścieżka','kurs lub szkic','rozdział','ocena struktury','źródła','ilustracja','słowa','decyzja'])
 for i,c in enumerate(cards):
  target,topic,nums=by[i]
  total=sum(len((c.get(k) or '').split()) for k in ['summary','body','action','caution','test','why'])
  valid=target in known
  if valid:links[c['id']]=target
  ill=c.get('illustrationId')
  check='konsultacja specjalisty' if c['area']=='hard' or i in [45,50,51,52,55,58,60,63] else 'sprawdzić przed adaptacją' if c.get('sources') else 'uzupełnić'
  status='brak stałej grafiki' if not ill else 'powtórka w grupie' if any(cards[n].get('illustrationId')==ill and n<i for n in nums) else 'bez kolizji'
  if i in (32,71,18):status='do oceny dopasowania'
  w.writerow([c['id'],c['title'],c['area'],topic,' '.join(cards[n]['id'] for n in nums if i!=n),target.rstrip('0123456789') if valid else 'plan – '+topic,target if valid else 'draft-'+target,'Studium przypadku – '+c.get('blockTitle',c['title']),'krótka lekcja' if total>=150 and c.get('action') else 'fragment',check,status,total,'połączyć wątek' if len(nums)>1 else 'rozbudować'])
assert len({x['body'] for x in cards})==len(cards)
(out/'links.json').write_text(json.dumps(links,indent=2))
print('Powiązania:',len(links))
