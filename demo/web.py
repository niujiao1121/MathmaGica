"""Build the standalone browser edition from Chapter.gd's portable subset."""
import re
from pathlib import Path

folder = Path(__file__).parent
src = (folder / 'Chapter.gd').read_text().split('# PORTABLE')[1]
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
    s = s.replace(' and ', ' && ').replace(' or ', ' || ').replace(' not ', ' !')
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
page = (folder/'shell.in').read_text().replace('/*CHAPTER*/','\n'.join(out))
Path('MathmaGica.html').write_text(page)
