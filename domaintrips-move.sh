#!/bin/sh
# Copies extensions/domaintrips from DomainTrips/extensions (branch add-domaintrips) into a new branch
# add-domaintrips of the personal fork deltrig/extensions and pushes it. Needs GH_TOKEN for deltrig.
[ -n "$GH_TOKEN" ] || { echo "GH_TOKEN is not set"; exit 1; }
set -e
rm -rf /tmp/dt-src /root/raycast-personal

git clone -q --filter=blob:none --no-checkout --depth 1 -b add-domaintrips https://github.com/DomainTrips/extensions.git /tmp/dt-src
cd /tmp/dt-src
git sparse-checkout set extensions/domaintrips
git checkout -q add-domaintrips

git clone -q --filter=blob:none --no-checkout --depth 1 https://github.com/deltrig/extensions.git /root/raycast-personal
cd /root/raycast-personal
git sparse-checkout set extensions/domaintrips
git checkout -q main
git checkout -q -b add-domaintrips
mkdir -p extensions
rm -rf extensions/domaintrips
cp -r /tmp/dt-src/extensions/domaintrips extensions/domaintrips
git add extensions/domaintrips
git -c user.name="deltrig" -c user.email="partners@domaintrips.com" commit -q -m "Add domaintrips extension"
git push -q "https://x-access-token:${GH_TOKEN}@github.com/deltrig/extensions.git" add-domaintrips 2>&1 | sed "s/${GH_TOKEN}/***/g"
git show --stat --oneline HEAD | tail -n 3
echo "== DONE"
