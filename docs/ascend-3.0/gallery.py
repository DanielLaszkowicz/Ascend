"""Tworzy wyłącznie lokalny indeks obok wskazanych zrzutów XCTest."""
from pathlib import Path
import sys,struct,html,urllib.parse
folder=Path(sys.argv[1])
pics=sorted(folder.glob('test*.png'))+sorted(folder.glob('probe-*.png'))
assert len(pics)>=62
for image in pics:
    with image.open('rb') as f:
        assert struct.unpack('>II',f.read(24)[16:24])==(1320,2868),image
page="""<!doctype html><html lang="pl"><meta charset="utf-8"><title>Ascend • Zrzuty XCTest</title>
<style>body{background:#121214;color:#f6f2ea;font:16px -apple-system,Arial;margin:28px}nav{display:flex;flex-wrap:wrap;gap:12px;position:sticky;top:0;background:#121214;padding:16px 0}a{color:#f59d43;text-decoration:none}section{display:grid;grid-template-columns:repeat(4,1fr);gap:24px}h2{scroll-margin:100px;border-top:1px solid #444;padding-top:30px}img{width:100%;height:auto;display:block;margin-bottom:10px}p{color:#b8b8c0}a:hover{text-decoration:underline}</style>
<h1>Ascend　/　v2.2.1</h1><p>iPhone 16 Pro Max　•　iOS 27.3　•　1320 × 2868　•　Prywatna galeria prób. Wybierz obraz, aby otworzyć oryginał.</p>"""
groups=list(dict.fromkeys(p.stem.split('-')[0] for p in pics))
page+='<nav>'+''.join(f'<a href="#{g}">{g[4:] if g.startswith("test") else "Diagnostyka"}</a>' for g in groups)+'</nav>'
for g in groups:
    page+=f'<h2 id="{g}">{g}</h2><section>'
    for p in pics:
        if p.stem.split('-')[0]!=g:continue
        name=html.escape(p.stem.split('-',1)[1])
        uri=urllib.parse.quote(p.name)
        page+=f'<a href="{uri}"><img width="1320" height="2868" loading="lazy" src="{uri}" alt="{name}">{name}</a>'
    page+='</section>'
(folder/'gallery.html').write_text(page+'</html>')
print(len(pics),len(groups))
