"""Odśwież dane planszy lokalnej z katalogu docs/ascend-3.0."""
import csv, json, pathlib, re
root=pathlib.Path(__file__).parent
doc=(root/'04-INFORMATION-ARCHITECTURE.md').read_text()
groups=[re.findall(r'^- \*\*(.)\*\* (.+)$',part,re.M) for part in re.split(r'^## [A-J]\. ',doc,flags=re.M)[1:]]
assert len(groups)==10 and all(groups)
with (root/'backlog.csv').open() as f:
    work=list(csv.reader(f))[1:]
files=[(p.name,p.read_text().splitlines()[0].lstrip('# ')) for p in sorted(root.glob('[0-9]*.md'))]
(root/'index-data.js').write_text('const [groups,work,files]='+json.dumps([groups,work,files],ensure_ascii=False))
