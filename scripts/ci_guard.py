"""Offline Git object checks. Never print matching data or remote URLs."""
import argparse
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys

ZERO = '0' * 40
SECRET = re.compile(
    rb'-----BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY-----|(?:gh[pousr]_|github_pat_)[A-Za-z0-9_]{30,}'
    rb'|AKIA[A-Z0-9]{16}|sk-(?:proj-)?[a-zA-Z0-9_-]{32,}|https?://[^/\s:@]+:[^/\s@]+@'
    rb'''|(?i:(?:password|api[_-]?key|secret|access_token)["']?\s*[:=]\s*["'][\w+./=-]{16,}["'])''')
UNSAFE = re.compile(r'(?i)(^|/)(?:\.env(?:\..*)?|\.ssh|\.aws|\.npmrc|\.netrc|\.gitmodules|\.build|dist|'
                    r'\.DS_Store|.*\.(?:pem|p12|key|pfx|mobileprovision|zip|dmg|pkg|vsix|mov|wav|m4a|log))($|/)')
PUBLIC = re.compile(r'(?:[^/]+\.md|\.gitignore|LICENSE|Package\.swift|Resources/Info\.plist|'
                    r'Sources/(?:KiteDesk|KiteCore)/.+\.swift|Tests/KiteCoreTests/.+\.swift|'
                    r'scripts/.+\.(?:swift|py|sh|rb)|docs/.+\.(?:md|svg)|'
                    r'\.github/(?:workflows/ci\.yml|ISSUE_TEMPLATE/[^/]+\.(?:md|yml)|PULL_REQUEST_TEMPLATE\.md))')
WRITE_API = re.compile(rb'\b(?:AXUIElement\w*|CGEvent\w*|NSAppleScript|URLSession|NSWorkspace\.shared\.open)\b')


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def git(*args):
    return subprocess.check_output(['git', *args], stderr=subprocess.DEVNULL,
                                   env=dict(os.environ, GIT_NO_REPLACE_OBJECTS='1', GIT_NO_LAZY_FETCH='1'))


def sha(value):
    require(re.fullmatch('[0-9a-f]{40}', value) and value != ZERO, 'missing or invalid revision')
    return value


def scan(data, public, blocked):
    require(not SECRET.search(data), 'possible credential')
    if public:
        require(not any(s.encode().lower() in data.lower() for s in blocked), 'restricted reference')


def check_tree(tree, parent, public, policy):
    args = ['diff-tree', '--no-commit-id', '-r', '-z', '--no-renames', '--raw', parent, tree]
    fields = iter(git(*args).split(b'\0'))
    for meta in fields:
        if not meta:
            break
        name = next(fields).decode()
        _, mode, _, oid, status = meta.decode().split()
        scan(name.encode(), public, policy.get('blocked', []))
        if status == 'D':
            continue
        require(mode in ('100644', '100755'), 'link or non-file')
        require(not UNSAFE.search(name) and not any(ord(c) < 32 for c in name), 'unsafe filename')
        if public:
            require(PUBLIC.fullmatch(name), 'unreviewed public path')
            require(oid not in policy.get('excluded', []), 'restricted file fingerprint')
        require(int(git('cat-file', '-s', oid)) <= 2_000_000, 'unreviewed large file')
        data = git('cat-file', 'blob', oid)
        require(b'\0' not in data, 'unreviewed binary')
        data.decode('utf8')
        scan(data, public, policy.get('blocked', []))
        if public and name.endswith('.swift'):
            require(not WRITE_API.search(data), 'unreviewed Swift capability')


def history(base, tip, public, policy):
    sha(base)
    sha(tip)
    git('merge-base', '--is-ancestor', base, tip)
    for line in git('rev-list', '--parents', tip, '^' + base).decode().splitlines():
        commit, *parents = line.split()
        require(parents, 'unrelated history')
        scan(git('show', '-s', '--format=%B', commit), public, policy.get('blocked', []))
        check_tree(commit, parents[0], public, policy)
    names = git('diff', '--name-only', '-z', '--no-renames', base, tip).decode().split('\0')[:-1]
    return not names or not all((n.endswith('.md') and
                                (len(PurePosixPath(n).parts) == 1 or n.startswith('docs/')))
                               for n in names)


def hook(policy, command, args, lines):
    public = policy['public']
    anchor = sha(policy['anchor'])
    git('merge-base', '--is-ancestor', anchor, 'HEAD')
    if command == 'pre-commit':
        check_tree(git('write-tree').decode().strip(), 'HEAD', public, policy)
        return
    repo = policy['repo']
    allowed = {p + repo + s for p in ('https://github.com/', 'git@github.com:', 'ssh://git@github.com/')
               for s in ('', '.git')}
    require(len(args) == 2 and args[0] == 'origin' and args[1] in allowed, 'wrong destination')
    for line in lines:
        local, tip, remote, old = line.split()
        require(remote.startswith('refs/heads/') and remote != 'refs/heads/main', 'use a feature branch')
        scan(line.encode(), public, policy.get('blocked', []))
        sha(tip)
        if old != ZERO:
            git('merge-base', '--is-ancestor', sha(old), tip)
        # A new remote ref has no old SHA. Never trust an arbitrary tracking ref.
        history(anchor, tip, public, policy)


def main():
    if sys.argv[1:2] in (['pre-commit'], ['pre-push']):
        policy = json.loads(Path(__file__).with_name('kitedesk-policy.json').read_text())
        hook(policy, sys.argv[1], sys.argv[2:], sys.stdin)
        return
    parser = argparse.ArgumentParser()
    parser.add_argument('base')
    parser.add_argument('--public', action='store_true')
    args = parser.parse_args()
    tip = git('rev-parse', 'HEAD').decode().strip()
    mac = history(args.base, tip, args.public, {})
    git('diff', '--check', args.base, tip)
    print('swift=' + str(mac).lower())


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError, KeyError, StopIteration) as exc:
        reason = str(exc) if type(exc) is ValueError else 'cannot verify objects or policy'
        sys.exit('KiteDesk blocked: ' + reason)
