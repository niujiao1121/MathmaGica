"""Exercise the index check without writing to the developer's Git repository."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

from check import ignored_in_index


class IndexTest(unittest.TestCase):
    def setUp(self):
        # Hooks can pass the parent repository's index and work tree to children.
        env = {key: value for key, value in os.environ.items() if not key.startswith('GIT_')}
        env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM='1')
        environment = patch.dict(os.environ, env, clear=True)
        environment.start()
        self.addCleanup(environment.stop)
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.git('init', '-q')
        self.write('.gitignore', '/dist/\n/build/\n*.tmp\n.godot/\n__pycache__/\n*.pyc\n/MathmaGica*.html\n')
        self.git('add', '-f', '.gitignore')

    def git(self, *args):
        subprocess.run(['git', *args], cwd=self.root, check=True)

    def write(self, name, contents=''):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(contents, encoding='utf-8')

    def test_personal_excludes(self):
        self.write('personal', 'demo/Echo.gd\n')
        self.git('config', 'core.excludesFile', str(self.root / 'personal'))
        self.write('.git/info/exclude', 'demo/web.py\n')
        self.write('demo/Echo.gd')
        self.write('demo/web.py')
        self.git('add', '-f', 'demo')
        self.assertEqual(ignored_in_index(self.root), '')

    def test_staged_rules_only(self):
        paths = ['dist/test.html', 'build/test.html', 'demo/test.tmp', '.godot/cache',
                 'demo/__pycache__/item', 'test.pyc', 'MathmaGica-test.html']
        for path in paths:
            self.write(path)
        self.write('demo/source.py')
        self.git('add', '-f', *paths, 'demo/source.py')
        self.write('.gitignore', '*.py\n')
        self.assertCountEqual(ignored_in_index(self.root).splitlines(), paths)

    def test_nested_rules_and_negation(self):
        self.write('a b/sub/.gitignore', '!keep.tmp\n*.cache\n')
        self.write('a b/sub/keep.tmp')
        self.write('a b/sub/item.cache')
        self.git('add', '-f', 'a b')
        self.write('a b/sub/.gitignore', '')
        self.assertEqual(ignored_in_index(self.root).splitlines(), ['a b/sub/item.cache'])


if __name__ == '__main__':
    unittest.main()
