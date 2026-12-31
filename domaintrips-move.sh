#!/bin/sh
# Copies extensions/domaintrips from DomainTrips/extensions (branch add-domaintrips) onto branch
# add-domaintrips of the personal fork deltrig/extensions and pushes it. Needs GH_TOKEN for deltrig.
[ -n "$GH_TOKEN" ] || { echo "GH_TOKEN is not set"; exit 1; }
set -e
rm -rf /tmp/dt-src /root/raycast-personal

git clone -q --filter=blob:none --no-checkout --depth 1 -b add-domaintrips https://github.com/DomainTrips/extensions.git /tmp/dt-src
cd /tmp/dt-src
git sparse-checkout set extensions/domaintrips
git checkout -q add-domaintrips

git clone -q --filter=blob:none --no-checkout --depth 1 -b add-domaintrips https://github.com/deltrig/extensions.git /root/raycast-personal
cd /root/raycast-personal
git sparse-checkout set extensions/domaintrips
git checkout -q add-domaintrips
rm -rf extensions/domaintrips
cp -r /tmp/dt-src/extensions/domaintrips extensions/domaintrips
git add -A extensions/domaintrips
if git diff --cached --quiet; then echo "== nothing new to copy"; exit 0; fi
git -c user.name="deltrig" -c user.email="partners@domaintrips.com" commit -q -m "Address review notes"
set +e
out=$(git push -q "https://x-access-token:${GH_TOKEN}@github.com/deltrig/extensions.git" add-domaintrips 2>&1); rc=$?
echo "$out" | sed "s/${GH_TOKEN}/***/g"
[ $rc -eq 0 ] || { echo "== FAILED: push"; exit 1; }
git show --stat --oneline HEAD | tail -n 3
echo "== MOVE DONE"
