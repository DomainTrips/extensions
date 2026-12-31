#!/bin/sh
# Updates the Pipedream pull request description (#23060) and closes the old Raycast pull request (#36322)
# with a comment. Needs GH_TOKEN (classic token with public_repo).
[ -n "$GH_TOKEN" ] || { echo "GH_TOKEN is not set"; exit 1; }
python3 - <<'PY'
import json, os, urllib.request

TOKEN = os.environ["GH_TOKEN"]

def call(method, path, data):
    req = urllib.request.Request("https://api.github.com" + path, data=json.dumps(data).encode(), method=method,
                                 headers={"Authorization": "Bearer " + TOKEN, "Accept": "application/vnd.github+json",
                                          "User-Agent": "domaintrips-pr-fix"})
    try:
        with urllib.request.urlopen(req) as r:
            return r.status
    except urllib.error.HTTPError as e:
        return f"{e.code} {e.read().decode()[:200]}"

body = urllib.request.urlopen("https://raw.githubusercontent.com/DomainTrips/extensions/build-tools/pipedream-pr-body.md").read().decode()
print("Pipedream #23060 description:", call("PATCH", "/repos/PipedreamHQ/pipedream/pulls/23060", {"body": body}))
print("Raycast #36322 comment:", call("POST", "/repos/raycast/extensions/issues/36322/comments", {"body": "Moved to #36333 from a personal fork."}))
print("Raycast #36322 close:", call("PATCH", "/repos/raycast/extensions/pulls/36322", {"state": "closed"}))
PY
echo "== DONE"
