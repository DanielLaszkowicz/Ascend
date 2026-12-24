#!/usr/bin/env python3
"""Danny Ascending • standalone single user Mac edition. Python 3.9+."""
import concurrent.futures
import datetime
import email.utils
import html
import json
import mimetypes
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import threading
import time
import urllib.parse
import urllib.request
import uuid
import xml.etree.ElementTree as ET
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

BASE = Path(__file__).resolve().parent
PUBLIC = BASE / 'public'
ROOT = Path(os.environ.get('DANNY_DATA', Path.home() / 'Library/Application Support/Danny Ascending'))
os.umask(0o077)
PHOTOS = ROOT / 'photos'
PHOTOS.mkdir(mode=0o700, parents=True, exist_ok=True)
DB = ROOT / 'state.json'
CACHE = ROOT / 'rss.json'
LOCK, RSS_LOCK = threading.Lock(), threading.Lock()
PORT = int(os.environ.get('DANNY_PORT',18421))
HOST = '127.0.0.1:%s' % PORT
URL = 'http://' + HOST
CHANNELS = [
    ('Mr. Vintage','style','https://mrvintage.pl/feed'),
    ('Styleforum','style','https://www.styleforum.net/forums/menswear-advice.5/index.rss'),
    ('HubSpot Sales','sales','https://blog.hubspot.com/sales/rss.xml'),
    ('Social Media Examiner','social','https://www.socialmediaexaminer.com/feed/'),
    ('FashionBeans','face','https://www.fashionbeans.com/feed/'),
    ('Szarmant','style','https://www.szarmant.pl/feed'),
]
def read(path, fallback):
    return json.loads(path.read_text(encoding='utf-8')) if path.exists() else fallback

def atomic(path, obj):
    tmp = path.with_suffix('.tmp')
    tmp.write_text(json.dumps(obj, ensure_ascii=False, allow_nan=False,indent=1),encoding='utf-8')
    tmp.replace(path)

def state():
    return read(DB, {'rev':0, 'start':datetime.date.today().isoformat()})

def feed(channel):
    name, area, url = channel
    req = urllib.request.Request(url,headers={'User-Agent':'DannyPersonalReader/1.0'})
    with urllib.request.urlopen(req,timeout=6) as r:
        raw = r.read(4_000_000)
    if b'<!ENTITY' in raw.upper(): raise ValueError()
    items = []
    for item in ET.fromstring(raw).findall('.//item')[:8]:
        link = item.findtext('link','').strip()
        if not link.startswith('https://'): continue
        title = html.unescape(re.sub('<[^>]+>', '',item.findtext('title','')))[:200]
        try: stamp = int(email.utils.parsedate_to_datetime(item.findtext('pubDate','')).timestamp())
        except Exception: stamp = 0
        if title: items.append(dict(title=title,url=link,publisher=name,area=area,stamp=stamp))
    return items

def refresh():
    # Keep the last working entries for each source if one endpoint fails.
    with RSS_LOCK:
        old = read(CACHE,{})
        if time.time()-old.get('fetched',0)<300: return old
        obj = {'fetched':int(time.time()),'failed':[],'items':[]}
        with concurrent.futures.ThreadPoolExecutor(6) as pool:
            jobs = [(ch[0],pool.submit(feed,ch)) for ch in CHANNELS]
            for name,job in jobs:
                try: entries = job.result(timeout=12)
                except Exception: entries = []
                if not entries:
                    obj['failed'].append(name)
                    entries = [i for i in old.get('items',[]) if i['publisher']==name]
                obj['items'].extend(entries)
        obj['items'].sort(key=lambda i:-i['stamp'])
        atomic(CACHE,obj)
        return obj

class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args): pass
    def reply(self, body, code=200, typ='application/json; charset=utf-8'):
        if not isinstance(body,bytes): body = json.dumps(body,ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header('Content-Type',typ)
        self.send_header('Content-Length',str(len(body)))
        self.send_header('Cache-Control','no-store' if self.path.startswith('/api/') else 'no-cache')
        self.send_header('X-Content-Type-Options','nosniff')
        self.send_header('Referrer-Policy','no-referrer')
        self.send_header('Content-Security-Policy',"default-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' blob: data:; frame-ancestors 'none'; form-action 'self'; object-src 'none'; base-uri 'none'")
        self.end_headers()
        self.wfile.write(body)
    def allowed(self, write=False):
        if self.headers.get('Host') != HOST: return False
        if not write and self.path.split('?')[0] in ('/', '/index.html') and self.headers.get('Sec-Fetch-Mode') == 'navigate':
            return True
        if self.headers.get('Sec-Fetch-Site') not in (None,'same-origin','none'): return False
        if self.headers.get('Origin',URL) != URL: return False
        return not write or self.headers.get('X-Local')=='danny'
    def do_GET(self):
        if not self.allowed(): return self.reply({},403)
        p = urllib.parse.unquote(urllib.parse.urlsplit(self.path).path)
        if p=='/api/state': return self.reply(state())
        if p=='/api/ping': return self.reply({'app':'danny-ascending-v1'})
        if p=='/api/rss': return self.reply(read(CACHE,{'items':[]}))
        if re.fullmatch(r'/api/photo/[a-f0-9]{32}\.jpg',p):
            f = PHOTOS / p.split('/')[-1]
        else:
            if p=='/': p='/index.html'
            f=(PUBLIC/p.lstrip('/')).resolve()
            if PUBLIC not in f.parents: return self.reply({},404)
        if not f.is_file(): return self.reply({},404)
        self.reply(f.read_bytes(),200,mimetypes.guess_type(str(f))[0] or 'application/octet-stream')
    def do_POST(self):
        if not self.allowed(True): return self.reply({},403)
        try:
            n=int(self.headers.get('Content-Length',0))
            if n>32*1024*1024 or n<0: return self.reply({},413)
            data=self.rfile.read(n)
            if self.path=='/api/rss': return self.reply(refresh())
            if self.path=='/api/state':
                obj=json.loads(data)
                with LOCK:
                    if obj['rev']!=state()['rev']: return self.reply({},409)
                    obj['rev']+=1
                    atomic(DB,obj)
                return self.reply({'rev':obj['rev']})
            if self.path=='/api/heic':
                if data[4:8]!=b'ftyp' or data[8:12] not in (b'heic',b'heix',b'mif1',b'hevc'): return self.reply({},415)
                with tempfile.TemporaryDirectory(dir=ROOT) as folder:
                    src=Path(folder)/'src.heic'
                    dst=Path(folder)/'out.jpg'
                    src.write_bytes(data)
                    subprocess.run(['/usr/bin/sips','-s','format','jpeg','-Z','2500',str(src),'--out',str(dst)],timeout=25,check=True,capture_output=True)
                    return self.reply(dst.read_bytes(),typ='image/jpeg')
            if self.path=='/api/photo':
                if not data.startswith(b'\xff\xd8\xff') or not data.endswith(b'\xff\xd9'): return self.reply({},415)
                file=uuid.uuid4().hex+'.jpg'
                (PHOTOS/file).write_bytes(data)
                return self.reply({'file':file})
            if re.fullmatch(r'/api/remove/[a-f0-9]{32}\.jpg',self.path):
                with LOCK:
                    file=self.path.split('/')[-1]
                    if any(i['file']==file for i in state().get('photos',[])): return self.reply({},409)
                    (PHOTOS/file).unlink(missing_ok=True)
                return self.reply({})
            return self.reply({},404)
        except (ValueError,TypeError,KeyError,subprocess.SubprocessError): return self.reply({},400)
        except OSError: return self.reply({},500)
if __name__=='__main__':
    try: server=ThreadingHTTPServer(('127.0.0.1',PORT),Handler)
    except OSError:
        try:
            with urllib.request.urlopen(URL+'/api/ping',timeout=2) as res:
                if json.load(res).get('app')!='danny-ascending-v1': raise ValueError()
        except Exception: sys.exit('Port zajęty. Zamknij poprzednią usługę na '+HOST)
        if '--open' in sys.argv: subprocess.run(['open',URL])
        sys.exit()
    print('DANNY ASCENDING    '+URL+'    •    Ctrl+C kończy sesję.',flush=True)
    if '--open' in sys.argv: subprocess.Popen(['open',URL])
    try: server.serve_forever()
    except KeyboardInterrupt: pass
    finally: server.server_close()
