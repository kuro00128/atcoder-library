#!/usr/bin/env python3
"""lib/*.hpp is the source of the library.

  build_lib.py          regenerate .vscode/lib.code-snippets (prefix: lib_<file name>)
  build_lib.py --check  also fail if a lib file is not found verbatim in template.cpp
"""
import json, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SKIP = {'debug.hpp'}  # local-only helper, never pasted into a submission

libs = sorted(p for p in (ROOT / 'lib').glob('*.hpp') if p.name not in SKIP)

snippets = {}
for p in libs:
    lines = p.read_text().rstrip('\n').split('\n')
    body = [l.replace('\\', '\\\\').replace('$', '\\$') for l in lines]
    snippets[p.stem] = {
        'scope': 'cpp',
        'prefix': 'lib_' + p.stem,
        'description': 'lib/' + p.name,
        'body': body + [''],
    }
out = ROOT / '.vscode' / 'lib.code-snippets'
out.write_text(json.dumps(snippets, indent=2, ensure_ascii=False) + '\n')
print(f'{len(snippets)} snippets -> {out.relative_to(ROOT)}')

if '--check' in sys.argv:
    tpl = (ROOT / 'template.cpp').read_text()
    missing = [p.name for p in libs if p.read_text().rstrip('\n') not in tpl]
    if missing:
        print('differs from template.cpp:', ', '.join(missing))
        sys.exit(1)
    print('template.cpp contains every lib file')
