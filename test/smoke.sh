#!/usr/bin/env bash
# Smoke test of an image: a new pad starts with the notice in bold, a pad created with its own text keeps
# it, and both are removed after the (test) delay. Usage: test/smoke.sh <image>
set -euo pipefail
img=${1:?usage: test/smoke.sh <image>}
dir=$(cd "$(dirname "$0")" && pwd)
name=etherpad-jitsi-smoke-$$
ok=0
cleanup() { [ "$ok" = 1 ] || docker logs --tail 40 "$name" >&2 || true; docker rm -f "$name" >/dev/null 2>&1 || true; }
trap cleanup EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

docker run -d --name "$name" -p 127.0.0.1::9001 -v "$dir/settings.json:/opt/etherpad-lite/settings.json:ro" "$img" >/dev/null
port=$(docker port "$name" 9001/tcp | head -n1 | sed 's/.*://')
base=http://127.0.0.1:$port
for _ in $(seq 90); do curl -fs "$base/health" >/dev/null 2>&1 && break; sleep 2; done
curl -fs "$base/health" >/dev/null || fail "not healthy"
key=$(docker exec "$name" cat /opt/etherpad-lite/APIKEY.txt)
api() { curl -fs --get "$base/api/1.3.0/$1" --data-urlencode "apikey=$key" "${@:2}"; }
field() { python3 -c 'import json, sys
d = json.load(sys.stdin); v = d
for k in sys.argv[1:]: v = v.get(k) if isinstance(v, dict) else None
print(d.get("code"), v if isinstance(v, str) else "")' "$@"; }

[ "$(api createPad --data-urlencode padID=welcome | field)" = "0 " ] || fail "createPad welcome"
html=$(api getHTML --data-urlencode padID=welcome)
grep -q '<strong>' <<<"$html" || fail "no bold text in the new pad"
grep -q '24 STUNDEN' <<<"$html" || fail "notice missing in the new pad"
echo "ok: new pad starts with the notice in bold"

[ "$(api createPad --data-urlencode padID=own --data-urlencode text=hello | field)" = "0 " ] || fail "createPad own"
[ "$(api getText --data-urlencode padID=own | field data text)" = "0 hello" ] || fail "own text replaced"
echo "ok: a pad with its own text keeps it"

for _ in $(seq 15); do
  n=$(api listAllPads | python3 -c 'import json,sys; print(len(json.load(sys.stdin)["data"]["padIDs"]))')
  [ "$n" = 0 ] && break; sleep 2
done
[ "$n" = 0 ] || fail "$n pads left after the delay"
echo "ok: pads removed after the delay"
ok=1
