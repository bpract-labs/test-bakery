# AGENT.md

The map that lets any session edit this repository safely with no ramp-up. Keep it current:
a wrong map is worse than no map. Rules live in `CLAUDE.md`.

## How this project works
Plain static site: `index.html` and its assets at the repo root -> `scripts/pf-build.sh` copies them into `dist/` and adds `build.json` (the commit) -> GitHub Pages serves the branch `gh-pages` at https://bpract-labs.github.io/test-bakery/ after an approved deploy.

There is no package install, no bundler and no framework. `package.json` exists only to name the test command (the test runner built into Node).

## I want to change X, edit Y
| Change | Edit here | Then verify with |
|---|---|---|
| Page text, menu, prices, location, WhatsApp button | `index.html` | `bash scripts/verify.sh` |
| Styles and scripts | `index.html`, or files in `css/`, `js/`, `assets/` | `bash scripts/pf-build.sh` then open `dist/index.html` |
| Pictures and icons | `assets/`, `img/` or `images/` | `bash scripts/pf-build.sh` (prints the file count) |
| What counts as done | `tests/site.test.mjs` | `bash scripts/verify.sh` |

What reaches the live site: root files of type html, css, js, png, jpg, jpeg, webp, avif, gif, svg, ico, woff2, webmanifest, plus `robots.txt`, `sitemap.xml` and the folders `assets/`, `css/`, `js/`, `img/`, `images/`, `fonts/`. Nothing else is copied.

The page is served under the path `/test-bakery/`, so links to its own files must be relative (`assets/logo.svg`, never `/assets/logo.svg`).

## Build and verify
```bash
bash scripts/preflight.sh
bash scripts/verify.sh   # runs the project's tests, prints DENOMINATOR=<n>; fails a project with no tests (the worker runs it before every push)
bash scripts/pf-build.sh # builds dist/, prints "built N of N files"
bash scripts/gate.sh tests 5 bash scripts/verify.sh
```

## Immutable without an explicit owner decision
- The live address https://bpract-labs.github.io/test-bakery/ and the file `build.json` at its root (the live check reads it).
- `.pf/`, `.github/`, `scripts/`, `CODEOWNERS`, `DEPLOY-TRUTH.md`: protected paths, changed only by a pull request the owner reviews.
- The branch `gh-pages`: written only by the deploy job.
- Never edit a gate baseline to make a gate pass.

## Working agreement
- Brief, mockup and plan are approved by a human before the matching work starts.
- Branch per feature (see CLAUDE.md M-19). Worktrees under `.worktrees/` (M-33).
- Deploy is a human step. See `DEPLOY-TRUTH.md`.
