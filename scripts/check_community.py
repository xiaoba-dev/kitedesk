"""Public checkout only. No API calls, signing or screen access."""
from pathlib import Path
import re
from ci_guard import WRITE_API

if not Path('LICENSE').read_text().startswith('MIT License'):
    raise SystemExit('Check license changes')
for file in ('README.md', 'README.en.md', 'CONTRIBUTING.md', 'CONTRIBUTING.en.md'):
    text = Path(file).read_text()
    for ref in re.findall(r'(?:\]\(|src="|href=")([^")\s]+)', text):
        path = ref.split('#')[0]
        if not path or '://' in path or path.startswith('mailto:'):
            continue
        target = Path(path)
        if target.is_absolute() or '..' in target.parts or not target.is_file():
            raise SystemExit('Invalid local reference in ' + file)
for source in Path('Sources').rglob('*.swift'):
    if WRITE_API.search(source.read_bytes()):
        raise SystemExit('Unreviewed Swift capability')
print('License, links and read-only checks passed')
