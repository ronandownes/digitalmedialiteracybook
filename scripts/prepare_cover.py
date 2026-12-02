"""Fit the book cover on A4 for the native PreTeXt PDF cover page."""
from pathlib import Path
import json
from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import A4
from reportlab.lib.utils import ImageReader

root = Path(__file__).resolve().parents[1]
config = json.loads((root / 'book.json').read_text())
image = root / 'assets' / config['cover']
target = image.with_suffix('.pdf')
reader = ImageReader(str(image))
iw, ih = reader.getSize()
pw, ph = A4
scale = min(pw / iw, ph / ih)
w, h = iw * scale, ih * scale
pdf = canvas.Canvas(str(target), pagesize=A4)
pdf.setTitle(config['title'])
pdf.setAuthor('Ronan Downes')
pdf.drawImage(reader, (pw - w) / 2, (ph - h) / 2, w, h)
pdf.showPage(); pdf.save()
print(target)
