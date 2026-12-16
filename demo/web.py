"""Build the standalone browser edition from the selected chapter's portable subset."""
import base64
import json
import re
import sys
from pathlib import Path

folder = Path(__file__).parent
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
page = (folder / build[1]).read_text().replace('/*CHAPTER*/','\n'.join(out))
if build[0] == 'Echo.gd':
    names = ['town', 'coast', 'workshop', 'cast']
    embedded = [base64.b64encode((folder / 'art' / (name + '.webp')).read_bytes()).decode('ascii')
                for name in names]
    page = page.replace('/*ASSET_DATA*/', json.dumps(embedded))
Path(build[2]).write_text(page)
