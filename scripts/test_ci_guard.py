"""Use disposable Git objects only. No push or access to an account."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import ci_guard as guard


class GuardTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.addCleanup(os.chdir, os.getcwd())
        os.chdir(tmp.name)
        env = {k: v for k, v in os.environ.items() if not k.startswith('GIT_')}
        env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM='1', GIT_TERMINAL_PROMPT='0')
        fixture = patch.dict(os.environ, env, clear=True)
        fixture.start()
        self.addCleanup(fixture.stop)
        guard.git('init', '-q')
        guard.git('config', 'user.name', 'Fixture')
        guard.git('config', 'user.email', 'fixture@example.invalid')
        self.base = self.commit('README.md', 'hello')
        self.policy = dict(public=True, repo='example/demo', anchor=self.base, blocked=['forbidden.test'])
        self.dest = ['origin', 'https://github.com/example/demo.git']

    def commit(self, name, data, message='ok'):
        file = Path(name)
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(data)
        guard.git('add', '--', name)
        guard.git('commit', '-qm', message)
        return guard.git('rev-parse', 'HEAD').decode().strip()

    def push(self, tip, dest=None, old=guard.ZERO, branch='test'):
        line = f'refs/heads/test {tip} refs/heads/{branch} {old}'
        guard.hook(self.policy, 'pre-push', dest or self.dest, [line])

    def test_documentation_and_code(self):
        tip = self.commit('README.md', 'hello again')
        self.assertFalse(guard.history(self.base, tip, True, {}))
        self.push(tip)
        code = self.commit('Sources/KiteDesk/App.swift', 'let x = 1')
        self.assertTrue(guard.history(self.base, code, True, {}))
        self.push(code, old=tip)

    def test_wrong_remote_and_ref(self):
        with self.assertRaises(ValueError):
            self.push(self.base, ['origin', self.dest[1] + '.example'])
        with self.assertRaises(ValueError):
            self.push(self.base, branch='main')
        with self.assertRaises(ValueError):
            self.push(guard.ZERO)

    def test_removed_secret_is_still_in_history(self):
        token = 'gh' + 'p_' + 'a' * 36
        self.commit('README.md', token)
        tip = self.commit('README.md', 'restored')
        with self.assertRaisesRegex(ValueError, 'credential') as error:
            self.push(tip)
        self.assertNotIn(token, str(error.exception))

    def test_message(self):
        with self.assertRaisesRegex(ValueError, 'reference'):
            self.push(self.commit('README.md', 'clean', 'from forbidden.test'))

    def test_staged_not_worktree(self):
        Path('README.md').write_text('forbidden.test')
        guard.git('add', 'README.md')
        Path('README.md').write_text('clean')
        with self.assertRaisesRegex(ValueError, 'reference'):
            guard.hook(self.policy, 'pre-commit', [], [])

    def test_filename(self):
        with self.assertRaisesRegex(ValueError, 'filename'):
            self.push(self.commit('.env.local', 'test'))

    def test_unreviewed_path(self):
        with self.assertRaisesRegex(ValueError, 'path'):
            self.push(self.commit('Other/Tool.swift', 'let x = 1'))

    def test_same_name_replacement(self):
        tip = self.commit('Sources/KiteDesk/App.swift', 'let x = 1')
        self.policy['excluded'] = [guard.git('rev-parse', tip+':Sources/KiteDesk/App.swift').decode().strip()]
        with self.assertRaisesRegex(ValueError, 'fingerprint'):
            self.push(tip)

    def test_capability(self):
        with self.assertRaisesRegex(ValueError, 'capability'):
            self.push(self.commit('Sources/KiteDesk/App.swift', 'CG' + 'Event()'))

    def test_symlink(self):
        Path('other.md').symlink_to('README.md')
        guard.git('add', 'other.md')
        with self.assertRaisesRegex(ValueError, 'link'):
            guard.hook(self.policy, 'pre-commit', [], [])

    def test_binary(self):
        with self.assertRaisesRegex(ValueError, 'binary'):
            self.push(self.commit('README.md', 'package\0'))

    def test_unknown_base_and_rewrite(self):
        with self.assertRaises(ValueError):
            guard.history(guard.ZERO, self.base, True, {})
        tip = self.commit('README.md', 'new')
        with self.assertRaises(subprocess.CalledProcessError):
            self.push(self.base, old=tip)


if __name__ == '__main__':
    unittest.main()
