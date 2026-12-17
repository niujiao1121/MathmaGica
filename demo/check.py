"""Check both active prototypes without touching local builds or saves."""
import base64
import json
import re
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


def ignored_in_index(root):
    # Give Git only the indexed .gitignore files, including nested overrides.
    # --exclude-standard would also apply personal and .git/info/exclude rules.
    with tempfile.TemporaryDirectory() as directory:
        rules = subprocess.check_output(
            ['git', 'ls-files', '-z', '--', '.gitignore', '*/.gitignore'], cwd=root)
        if rules:
            subprocess.run(
                ['git', 'checkout-index', '--ignore-skip-worktree-bits',
                 '--prefix=' + Path(directory).as_posix() + '/', '-z', '--stdin'],
                cwd=root, input=rules, check=True)
        return subprocess.check_output(
            ['git', '--work-tree=' + directory, 'ls-files', '-ci',
             '--exclude-per-directory=.gitignore'], cwd=root, text=True)


def main():
    if (ROOT / '.git').exists():
        tracked = ignored_in_index(ROOT)
        if tracked:
            sys.exit('Ignored files in Git index:\n' + tracked)
        subprocess.run([sys.executable, '-B', 'demo/test_index.py'], cwd=ROOT, check=True)
    check_routes()
    with tempfile.TemporaryDirectory() as name:
        tmp = Path(name)
        shutil.copytree(ROOT / 'demo', tmp / 'demo')
        shutil.copyfile(ROOT / 'project.godot', tmp / 'project.godot')

        def run(*args):
            subprocess.run(args, cwd=tmp, check=True)

        for test in ['echo_test.gd', 'mill_test.gd', 'test.gd']:
            run('godot', '--headless', '--script', 'demo/' + test)
        run(sys.executable, 'demo/web.py', '--all', '--linked')
        run(sys.executable, 'demo/web.py', '--all')
        for suffix, count in [('-Echo', 4), ('-Valley', 9), ('-Mill', 0), ('', 0)]:
            filename = f'MathmaGica{suffix}.html'
            linked = (tmp / 'build' / filename).read_text(encoding='utf-8')
            standalone = (tmp / 'dist' / filename).read_text(encoding='utf-8')
            assets = re.findall(r'demo/[\w/.-]+\.webp', linked)
            if len(assets) != count:
                sys.exit(f'{filename}: unexpected asset count {len(assets)}')
            for asset in assets:
                data = (tmp / 'build' / asset).read_bytes()
                if not data or data != (ROOT / asset).read_bytes():
                    sys.exit(f'{filename}: invalid preview asset {asset}')
                linked = linked.replace(asset, 'data:image/webp;base64,' + base64.b64encode(data).decode())
            if linked != standalone:
                sys.exit(f'{filename}: preview and standalone differ')
        for script in ['echo_web_test.js', 'valley/test.js', 'valley/branches.js']:
            run('node', 'demo/' + script)


if __name__ == '__main__':
    main()
