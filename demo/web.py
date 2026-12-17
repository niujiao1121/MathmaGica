"""Build the standalone browser edition from the selected chapter's portable subset."""
import argparse
import shutil
import subprocess
import base64
import json
import re
import sys
from pathlib import Path

folder = Path(__file__).resolve().parent

parser = argparse.ArgumentParser(description=__doc__)
chapters = parser.add_mutually_exclusive_group()
for flag in ('mill', 'discovery', 'valley', 'all'):
    chapters.add_argument('--' + flag, action='store_true')
parser.add_argument('--linked', action='store_true', help='Build a local preview with linked assets')
args = parser.parse_args()
if args.all:
    for flags in ([], ['--valley'], ['--mill'], ['--discovery']):
        subprocess.run([sys.executable, str(folder / 'web.py'), *flags,
                        *(['--linked'] if args.linked else [])], check=True)
    sys.exit(0)

output = folder.parent / ('build' if args.linked else 'dist')
output.mkdir(exist_ok=True)
(output / '.gdignore').touch()

def emit(name, page):
    dest = output / name
    dest.write_text(page, encoding='utf-8', newline='\n')
    print(dest.relative_to(folder.parent))

def image_url(path):
    if args.linked:
        relative = path.relative_to(folder.parent)
        target = output / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, target)
        return relative.as_posix()
    return 'data:image/webp;base64,' + base64.b64encode(path.read_bytes()).decode('ascii')

build = ('Echo.gd', 'echo.in', 'MathmaGica-Echo.html')
if args.discovery:
    build = ('Chapter.gd', 'shell.in', 'MathmaGica.html')
elif args.mill:
    build = ('Mill.gd', 'mill.in', 'MathmaGica-Mill.html')
src = (folder / build[0]).read_text(encoding='utf-8').split('# PORTABLE')[1]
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
if args.valley:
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
    script = '\n'.join((valley / (part + '.js')).read_text(encoding='utf-8') for part in parts)
    script = script.replace('__TRANSFORM__', shared).replace('__VALLEY__', (valley / 'routes.json').read_text(encoding='utf-8').strip())
    assets = [(f'art{i}', valley / f'scene{i}.webp', 1024, 384) for i in range(8)]
    assets.append(('cast', folder / 'art' / 'cast.webp', 1254, 1254))
    art = ''
    for name, path, w, h in assets:
        art += f'<image width="{w}" height="{h}" id="{name}" href="{image_url(path)}"/>'
    page = (valley / 'page.in').read_text(encoding='utf-8').replace('__CAST__', (valley / 'cast.json').read_text(encoding='utf-8').strip())
    emit('MathmaGica-Valley.html', page.replace('__SCRIPT__', script).replace('__ART__', art))
    sys.exit(0)

page = (folder / build[1]).read_text(encoding='utf-8').replace('/*CHAPTER*/','\n'.join(out))
if build[0] == 'Echo.gd':
    names = ['town', 'coast', 'workshop', 'cast']
    urls = [image_url(folder / 'art' / (name + '.webp')) for name in names]
    page = page.replace('/*ASSET_DATA*/', json.dumps(urls))
emit(build[2], page)
