#!/usr/bin/env bash
# PROJECT HOOK: build the site into ./dist (static files, index.html at the root).
# This project is a plain static site: the page and its assets sit at the repo root, there is no package install and no bundler.
# The build copies an allow list (never the whole repo, so no project file, script or note can reach the live site) and adds
# build.json, which names the commit: the live check reads it (.pf/probe.json) to prove which commit is being served.
#   bash scripts/pf-build.sh
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f index.html ] || { echo "REFUSED: index.html not found at the repo root; there is no site to build / index.html കണ്ടില്ല" >&2; exit 1; }
sha="${GITHUB_SHA:-$(git rev-parse HEAD 2>/dev/null || true)}"
printf '%s' "$sha" | grep -Eq '^[0-9a-f]{40}$' || { echo "REFUSED: the commit of this build is not known / കമ്മിറ്റ് അറിയില്ല" >&2; exit 1; }

rm -rf dist
mkdir -p dist
# Files at the root, by type.
for f in *.html *.css *.js *.png *.jpg *.jpeg *.webp *.avif *.gif *.svg *.ico *.woff2 *.webmanifest robots.txt sitemap.xml; do
  if [ -f "$f" ] && [ ! -L "$f" ]; then cp "$f" dist/; fi
done
# Asset folders, whole.
for d in assets css js img images fonts; do
  if [ -d "$d" ] && [ ! -L "$d" ]; then cp -R "$d" dist/; fi
done
if [ -n "$(find dist -type l -print -quit)" ]; then echo "REFUSED: a symbolic link is in the site / സിംലിങ്ക് അനുവദിക്കില്ല" >&2; exit 1; fi
find dist -mindepth 1 -name '.*' -prune -exec rm -rf {} +
printf '{"build":{"sha":"%s"}}\n' "$sha" > dist/build.json

n=$(find dist -type f | wc -l | tr -d ' ')
[ "$n" -ge 2 ] || { echo "REFUSED: the site has $n files, at least 2 expected (index.html and build.json)" >&2; exit 1; }
echo "built $n of $n files into dist/ for commit $sha"
