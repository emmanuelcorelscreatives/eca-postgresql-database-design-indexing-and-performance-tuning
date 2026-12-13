PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 48: Guided Build: Capstone Tuning Report
Resource: tools/check_paths.py
Purpose: Check manifest entries and local Markdown links without claiming to validate measurements or database behavior.

from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parent.parent
manifest = root / 'manifest.txt'
entries = [line.strip() for line in manifest.read_text(encoding='utf-8').splitlines() if line.strip() and not line.lstrip().startswith('#')]
errors = []
if len(entries) != len(set(entries)):
    errors.append('Duplicate paths in manifest.txt')
listed = set()
for entry in entries:
    relative = Path(entry)
    target = (root / relative).resolve()
    if relative.is_absolute() or '..' in relative.parts or (target != root and root not in target.parents):
        errors.append(f'Path outside package: {entry}')
    elif not target.is_file():
        errors.append(f'Missing file: {entry}')
    else:
        listed.add(target)

for document in (path for path in listed if path.suffix.lower() == '.md'):
    for destination in re.findall(r'\[[^\]]+\]\(([^)]+)\)', document.read_text(encoding='utf-8')):
        local = destination.split('#', 1)[0]
        if not local or '://' in local or local.startswith('mailto:'):
            continue
        target = (document.parent / local).resolve()
        if target not in listed:
            errors.append(f'Broken or unlisted link in {document.relative_to(root)}: {destination}')

if errors:
    print('\n'.join(errors), file=sys.stderr)
    raise SystemExit(1)
print(f'{len(entries)} listed paths and local Markdown links resolve.')

Verified course plan date: 2026-11-04