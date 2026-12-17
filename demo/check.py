"""Check both active prototypes without touching local builds or saves."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def connected(nodes, edges):
    seen = {'H'}
    while True:
        new = seen | {b for a, b in edges if a in seen} | {a for a, b in edges if b in seen}
        if new == seen:
            return seen == nodes
        seen = new


def check_routes():
    data = json.loads((ROOT / 'demo/valley/routes.json').read_text())
    towns = set(data['towns'])
    roads = data['roads']
    names = {r['name'] for r in roads}
    if len(names) != len(roads) or not all(names):
        sys.exit('Road names must be unique nonempty save keys')
    edges = [(r['a'], r['b']) for r in roads]
    if any(a == b or {a, b} - towns for a, b in edges) or not connected(towns, edges):
        sys.exit('Invalid endpoints or unreachable towns in routes.json')
    proposal = json.loads((ROOT / 'demo/kingdom.plan.json').read_text())
    extra = set(proposal['nodes'])
    if towns & extra:
        sys.exit('Plan IDs overlap current towns')
    edges.extend(proposal['links'])
    if any(a == b or {a,b} - (towns | extra) for a,b in edges):
        sys.exit('Invalid planned road')
    for i, edge in enumerate(edges):
        if not connected(towns | extra, edges[:i] + edges[i+1:]):
            sys.exit(f'No detour when removing {edge}')
    print(f'Plan only: {len(towns | extra)} nodes, {len(edges)} single-road detours OK')


def main():
    check_routes()
    with tempfile.TemporaryDirectory() as name:
        tmp = Path(name)
        shutil.copytree(ROOT / 'demo', tmp / 'demo')
        shutil.copyfile(ROOT / 'project.godot', tmp / 'project.godot')

        def run(*args):
            subprocess.run(args, cwd=tmp, check=True)

        run('godot', '--headless', '--script', 'demo/echo_test.gd')
        for chapter, flags in [('Echo', []), ('Valley', ['--valley'])]:
            path = f'MathmaGica-{chapter}.html'
            run(sys.executable, 'demo/web.py', *flags, '--linked')
            if (tmp / path).read_bytes() != (ROOT / path).read_bytes():
                sys.exit(f'{path} stale. Run python3 demo/web.py {" ".join(flags)} --linked')
            run(sys.executable, 'demo/web.py', *flags)
        for script in ['echo_web_test.js', 'valley/test.js', 'valley/branches.js']:
            run('node', 'demo/' + script)


if __name__ == '__main__':
    main()
