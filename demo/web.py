"""Build the standalone browser edition from the selected chapter's portable subset."""
import base64
import json
import re
import sys
from pathlib import Path

folder = Path(__file__).resolve().parent

def image_url(path):
    if '--linked' in sys.argv:
        return path.relative_to(folder.parent).as_posix()
    return 'data:image/webp;base64,' + base64.b64encode(path.read_bytes()).decode('ascii')

build = ('Echo.gd', 'echo.in', 'MathmaGica-Echo.html')
if '--discovery' in sys.argv:
    build = ('Chapter.gd', 'shell.in', 'MathmaGica.html')
elif '--mill' in sys.argv:
    build = ('Mill.gd', 'mill.in', 'MathmaGica-Mill.html')
src = (folder / build[0]).read_text().split('# PORTABLE')[1]
src = src.replace("= [\n", "= [").replace(",\n\t\"", ",\"").replace("\n]", "]")
out = []
depth = 0
for raw in src.splitlines():
    s = raw.strip()
    if not s or s.startswith('#'):
        continue
    indent = len(raw) - len(raw.lstrip('\t'))
    while depth > indent:
        depth -= 1
        out.append('    '*depth+'}')
    s = re.sub(r'\bvar ', 'let ', s)
    s = s.replace(' and ', ' && ').replace(' or ', ' || ').replace(' not ', ' !').replace('(not ', '(!')
    s = s.replace(".append(", ".push(")
    if s.endswith(':'):
        s = s[:-1]
        if s.startswith('func '):
            s = 'function '+s[5:]
        elif s.startswith('for '):
            var, seq = s[4:].split(' in ')
            s = 'for(const '+var+' of '+seq+')'
        elif s.startswith('while '):
            s = 'while('+s[6:]+')'
        elif s.startswith('if '):
            s = 'if('+s[3:]+')'
        elif s.startswith('elif '):
            s = 'else if('+s[5:]+')'
        elif s != 'else':
            raise ValueError(raw)
        s += ' {'
        depth += 1
    else:
        s += ';'
    out.append('    '*indent+s)
out.extend('}'*depth)
if '--valley' in sys.argv:
    if build[0] != 'Echo.gd':
        raise SystemExit('Select only one chapter')
    valley = folder / 'valley'
    # Keep the same initial quality table and the same complex-valued operators.
    # Only the mapping of inventory IDs is local to the river prototype.
    portable = '\n'.join(out)
    quality = next(line for line in out if line.startswith('let quality = '))
    transform = portable[portable.index('function transform('):portable.index('function beam(')]
    shared = f"const transformCrystal = (()=>{{const {{sqrt,max}} = Math;\n{quality}\n{transform}return transform;}})();"
    parts = ['engine', 'dialogue', 'scenes', 'places', 'world', 'ui']
    script = '\n'.join((valley / (part + '.js')).read_text() for part in parts)
    script = script.replace('__TRANSFORM__', shared).replace('__VALLEY__', (valley / 'routes.json').read_text().strip())
    assets = [(f'art{i}', valley / f'scene{i}.webp', 1024, 384) for i in range(8)]
    assets.append(('cast', folder / 'art' / 'cast.webp', 1254, 1254))
    art = ''
    for name, path, w, h in assets:
        art += f'<image width="{w}" height="{h}" id="{name}" href="{image_url(path)}"/>'
    page = (valley / 'page.in').read_text().replace('__CAST__', (valley / 'cast.json').read_text().strip())
    Path('MathmaGica-Valley.html').write_text(page.replace('__SCRIPT__', script).replace('__ART__', art))
    sys.exit(0)

page = (folder / build[1]).read_text().replace('/*CHAPTER*/','\n'.join(out))
if build[0] == 'Echo.gd':
    names = ['town', 'coast', 'workshop', 'cast']
    urls = [image_url(folder / 'art' / (name + '.webp')) for name in names]
    page = page.replace('/*ASSET_DATA*/', json.dumps(urls))
Path(build[2]).write_text(page)
