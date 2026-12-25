"""Lokalne ścieżki, numery linii, statusy i zależności backlogu."""
from pathlib import Path
import re, csv,json,graphlib
root=Path(__file__).parent
checked=0
for f in root.glob('*.md'):
    for path in re.findall(r'\]\(([^)]+)\)',f.read_text()):
        if path.startswith(('https:','http:','#')): continue
        name,_,line=path.partition('#')
        target=root/name
        assert target.exists(), (f.name,name)
        if re.fullmatch('L[0-9]+',line):
            assert 0<int(line[1:])<=len(target.read_text().splitlines()), (name,line)
        checked+=1
for i in range(34):
    assert list(root.glob(f'{i:02d}-*.md')), i
for p,n in [('backlog.csv',30),('27-atlas.csv',94),('13-kursy.csv',30)]:
    rows=list(csv.reader((root/p).open()))[1:]
    assert len(set(r[0] for r in rows))==len(rows)==n
    if p=='backlog.csv':
        assert len({r[4] for r in rows})==n
        links={r[0]:re.findall(r'\d+',r[3]) for r in rows}
        assert set(graphlib.TopologicalSorter(links).static_order())==set(links)
for p in root.glob('*.json'): json.loads(p.read_text())
print(checked,'local references OK')
