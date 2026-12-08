# AtCoder workspace

Personal competitive programming setup (C++, WSL). The GitHub remote
(kuro00128/atcoder-library) holds the templates, library and tooling only.

## Layout
- `template.cpp` / `template_noacl.cpp` / `gen_template.cpp`: copied into each new problem folder.
- `lib/*.hpp`: the library, one feature per file. `lib/debug.hpp` is local-only (`-DLOCAL`).
- `verify/*.test.cpp`: oj-verify tests for `lib/`, run by `.github/workflows/verify.yml` on push.
- `tools/`: `atcoder.sh` (shell commands, sourced from `~/.bashrc`; run `atc` for the list),
  `test.sh` (sample tests), `stress.sh` + `cmp.py`, `samples.py`, `submit.sh`, `build_lib.py`.
- `contest/`, `practice/`, `scratch/`: problem folders, git-ignored. Each has `main.cpp`, `test/`, `.task`.
- `feedback/`: local feedback record written by `fb`, git-ignored. `index.html` is the log; `<task>.html` is a full page for an unsolved problem.

## Rules
- Submissions are a single `main.cpp`; code in `lib/` reaches it by being pasted (template or snippet), never `#include`d.
- After editing anything in `lib/`, run `python3 tools/build_lib.py --check`. It regenerates
  `.vscode/lib.code-snippets` and fails if a lib file no longer appears verbatim in `template.cpp`;
  commit the regenerated snippets (CI checks both).
- A new lib file should come with a `verify/*.test.cpp`.
- Build flags live in two places that must stay the same: `.vscode/tasks.json` and `ATC_CXXFLAGS` in `tools/atcoder.sh`.
- Code style: 2 spaces, compact (`if(x){`, several short statements on one line). Format-on-save is off on purpose.
- AtCoder restricts generative AI during rated contests: do not help solve a problem from a running contest.

## Checking changes
- Sample tests: `tools/test.sh ./a.out` in a problem folder (auto `-e 1e-9` for decimal outputs, trailing spaces ignored).
- Compiler is g++ 11 with `-std=c++20`; the judge uses GCC 15 with `-std=gnu++23`.
