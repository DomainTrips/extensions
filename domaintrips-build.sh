#!/bin/sh
# Formats, lints and builds the DomainTrips Raycast extension from branch add-domaintrips of the
# DomainTrips/extensions fork, adds the icon and package-lock.json, and pushes them back. Needs GH_TOKEN.
[ -n "$GH_TOKEN" ] || { echo "GH_TOKEN is not set"; exit 1; }
set -e
cd /root
if [ ! -d raycast-ext ]; then
  git clone -q --filter=blob:none --no-checkout --depth 1 -b add-domaintrips https://github.com/DomainTrips/extensions.git raycast-ext
  cd raycast-ext
  git sparse-checkout set extensions/domaintrips
  git checkout -q add-domaintrips
else
  cd raycast-ext
  git fetch -q --depth 1 origin add-domaintrips
  git reset -q --hard origin/add-domaintrips
fi
cd extensions/domaintrips
mkdir -p assets
curl -fsSL https://domaintrips.com/favicon/icon-512.png -o assets/extension-icon.png
set +e

run() { docker run --rm -v "$PWD":/ext -w /ext node:22 "$@"; }
echo "== install"; run npm install --no-audit --no-fund 2>&1 | tail -n 3
echo "== format";  run npm run fix-lint 2>&1 | tail -n 15
echo "== lint";    run npm run lint > /tmp/dt-lint.txt 2>&1; lint=$?; tail -n 25 /tmp/dt-lint.txt
echo "== build";   run npm run build > /tmp/dt-build.txt 2>&1; build=$?; tail -n 25 /tmp/dt-build.txt
run rm -rf node_modules dist raycast-env.d.ts
[ $lint -eq 0 ] && [ $build -eq 0 ] || { echo "== FAILED: lint or build has errors, nothing pushed"; exit 1; }

echo "== push"
git add -A .
git -c user.name="DomainTrips" -c user.email="partners@domaintrips.com" commit -q -m "Format and lint DomainTrips extension" || echo "nothing new to commit"
out=$(git push -q "https://x-access-token:${GH_TOKEN}@github.com/DomainTrips/extensions.git" add-domaintrips 2>&1); rc=$?
echo "$out" | sed "s/${GH_TOKEN}/***/g"
[ $rc -eq 0 ] || { echo "== FAILED: push"; exit 1; }
git log --oneline -1
echo "== BUILD DONE"
