#!/usr/bin/env python3
"""Packs index.html and its assets into one file, preview.html. Run: python3 export.py"""
import base64, mimetypes, pathlib, re

here = pathlib.Path(__file__).resolve().parent
page = (here / "index.html").read_text(encoding="utf-8")

def embed(m):
    path = here / m[2]
    kind = mimetypes.guess_type(path.name)[0]
    return f'{m[1]}="data:{kind};base64,{base64.b64encode(path.read_bytes()).decode()}"'

page = re.sub(r'\b(src|poster)="(media/[^"]+|planner\.js)"', embed, page)
# Browsers won't open a packed PDF as a page, so the preview drops "Open in new tab" and only offers the download.
page = re.sub(r'<a [^>]*id="cv-tab".*?</a>', '', page)
page = re.sub(r'\b(href)="(media/[^"]+\.pdf)"', lambda m: f'{embed(m)} download="{pathlib.Path(m[2]).name}"', page)
(here / "preview.html").write_text(page, encoding="utf-8")
print(f"Wrote {here / 'preview.html'} ({len(page) / 1e6:.1f} MB)")
