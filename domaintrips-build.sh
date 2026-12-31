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
echo "== lint";    run npm run lint 2>&1 | tail -n 25
echo "== build";   run npm run build 2>&1 | tail -n 25
run rm -rf node_modules dist raycast-env.d.ts

echo "== push"
git add -A .
git -c user.name="DomainTrips" -c user.email="partners@domaintrips.com" commit -q -m "Add DomainTrips extension" || echo "nothing new to commit"
git push -q "https://x-access-token:${GH_TOKEN}@github.com/DomainTrips/extensions.git" add-domaintrips 2>&1 | sed "s/${GH_TOKEN}/***/g"
git log --oneline -1
echo "== DONE"
