from pathlib import Path
import json
import fitz

# Vector master: a care cross at the centre of an international care globe.
svg = '''<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
<rect width="512" height="512" rx="120" fill="#142d3a"/>
<circle cx="256" cy="256" r="151" fill="none" stroke="#66c9bd" stroke-width="13"/>
<ellipse cx="256" cy="256" rx="76" ry="151" fill="none" stroke="#66c9bd" stroke-width="10"/>
<path d="M112 208 Q256 157 400 208 M112 304 Q256 355 400 304" fill="none" stroke="#66c9bd" stroke-width="10"/>
<circle cx="256" cy="256" r="88" fill="#142d3a"/>
<path d="M234 190 H278 V234 H322 V278 H278 V322 H234 V278 H190 V234 H234 Z" fill="#fff"/>
<circle cx="375" cy="150" r="24" fill="#e3bd80" stroke="#142d3a" stroke-width="9"/>
</svg>'''
Path('assets/brand.svg').write_text(svg)
def png(path, size):
    doc=fitz.open(stream=svg.encode(),filetype='svg')
    doc.get_page_pixmap(0,matrix=fitz.Matrix(size/512,size/512),alpha=True).save(path)
png('assets/brand.png',512)
for density,size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
    png(f'android/app/src/main/res/mipmap-{density}/ic_launcher.png',size)
png('web/favicon.png',48)
for size in [192,512]:
    png(f'web/icons/Icon-{size}.png',size)
    png(f'web/icons/Icon-maskable-{size}.png',size)
p=Path('web/manifest.json');data=json.loads(p.read_text());data.update(name='INT PATEINT',short_name='INT PATEINT',background_color='#f3f6f8',theme_color='#142d3a',description='International patient treatment estimates');p.write_text(json.dumps(data,indent=2))
p=Path('web/index.html');s=p.read_text().replace('<title>int_pateint</title>','<title>INT PATEINT</title>').replace('A new Flutter project.','International patient treatment estimates').replace('content="int_pateint"','content="INT PATEINT"');p.write_text(s)
p=Path('pubspec.yaml');s=p.read_text().replace('version: 1.0.0+1','version: 1.1.0+2');p.write_text(s)
