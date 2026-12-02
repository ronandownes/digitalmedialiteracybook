"""Assemble a GitHub Pages site from the native PreTeXt HTML and validated PDF.

Run pretext build web first. The PDF is a separately validated, committed
download so ordinary web publication does not depend on a LaTeX installation.
"""
from pathlib import Path
from urllib.parse import unquote, urlsplit
from html.parser import HTMLParser
import json
import shutil

ROOT = Path(__file__).resolve().parents[1]
CONFIG = json.loads((ROOT / 'book.json').read_text(encoding='utf-8'))
OUT = ROOT / 'output/site'
WEB = ROOT / 'output/web'
PDF = ROOT / 'downloads' / CONFIG['pdf']

for path in (WEB / 'index.html', WEB / CONFIG['book_entry'], PDF,
             ROOT / 'assets' / CONFIG['cover'], ROOT / 'site/index.html'):
    if not path.is_file():
        raise SystemExit(f'Missing required publication file: {path}')
if PDF.read_bytes()[:5] != b'%PDF-':
    raise SystemExit(f'Invalid PDF: {PDF}')
if OUT.exists():
    shutil.rmtree(OUT)  # Only reproducible build output, never source.
OUT.mkdir(parents=True)
shutil.copytree(WEB, OUT / 'book')
shutil.copytree(ROOT / 'site', OUT, dirs_exist_ok=True)
shutil.copytree(ROOT / 'assets', OUT / 'assets')
(OUT / 'downloads').mkdir()
shutil.copy2(PDF, OUT / 'downloads' / PDF.name)
(OUT / '.nojekyll').write_text('')

resource_links = ('<nav class="wc-resource-links" aria-label="Book and collection">'
                  '<a href="../index.html">Book cover</a>'
                  '<a href="https://ronandownes.github.io/#books">All books</a>'
                  '<a href="https://ronandownes.github.io/">All resources</a>'
                  '</nav>')
for path in (OUT / 'book').glob('*.html'):
    text = path.read_text(encoding='utf-8')
    if 'wc-resource-links' not in text:
        text = text.replace('</header><nav id="ptx-navbar"',
                            resource_links + '</header><nav id="ptx-navbar"', 1)
    text = text.replace('target="_blank" href="../index.html"', 'href="../index.html"')
    path.write_text(text, encoding='utf-8')

class Links(HTMLParser):
    def __init__(self):
        super().__init__(); self.links = []
    def handle_starttag(self, tag, attrs):
        if tag in {'a', 'img', 'script', 'link', 'iframe'}:
            data = dict(attrs)
            link = data.get('href') or data.get('src')
            if link: self.links.append(link)

missing = []
pages = list(OUT.glob('*.html')) + list((OUT / 'book').glob('*.html'))
for path in pages:
    parser = Links(); parser.feed(path.read_text(encoding='utf-8'))
    for link in parser.links:
        url = urlsplit(link)
        if url.scheme or url.netloc or not url.path or url.path.startswith('/'):
            continue
        target = path.parent / unquote(url.path)
        if not target.exists(): missing.append((str(path.relative_to(OUT)), link))
if missing:
    raise SystemExit('Missing local publication links: ' + repr(missing[:30]))
print(f'Published folder ready: {OUT}')
print(f'Checked {len(pages)} HTML pages; local links and PDF download resolve.')
