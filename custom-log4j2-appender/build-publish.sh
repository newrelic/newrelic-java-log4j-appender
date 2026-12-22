#!/bin/bash
# Build, sign and upload to Sonatype Central, then move the staged files into a
# Central Portal deployment. You then click Publish at:
#   https://central.sonatype.com/publishing/deployments
#
# Needs:
#   - ~/.m2/settings.xml with a server id "ossrh" (Central user token) for mvn deploy
#   - OSSRH_LABS_TOKEN = base64 of "username:password" of the same token
#       export OSSRH_LABS_TOKEN=$(printf '%s' 'USER:PASSWORD' | base64)
#   - a GPG key for the release profile

set -euo pipefail

NAMESPACE="${NAMESPACE:-com.newrelic.labs}"
API="https://ossrh-staging-api.central.sonatype.com"

# Use OSSRH_LABS_TOKEN if set. Otherwise build it from the "ossrh" server in
# ~/.m2/settings.xml, so it always matches the credentials mvn deploy uses.
if [ -z "${OSSRH_LABS_TOKEN:-}" ]; then
  OSSRH_LABS_TOKEN=$(python3 -I -c '
import os, sys, base64
import xml.etree.ElementTree as ET
try:
    root = ET.parse(os.path.expanduser("~/.m2/settings.xml")).getroot()
except Exception:
    sys.exit(1)
ns = root.tag.split("}")[0] + "}" if root.tag.startswith("{") else ""
for s in root.iter(ns + "server"):
    if (s.findtext(ns + "id") or "").strip() == "ossrh":
        u = (s.findtext(ns + "username") or "").strip()
        p = (s.findtext(ns + "password") or "").strip()
        if u and p:
            print(base64.b64encode((u + ":" + p).encode()).decode())
            sys.exit(0)
sys.exit(1)
') || {
    echo "❌ OSSRH_LABS_TOKEN is not set and no 'ossrh' server with username/password was found in ~/.m2/settings.xml."
    exit 1
  }
  echo "ℹ️  OSSRH_LABS_TOKEN not set; using the 'ossrh' credentials from ~/.m2/settings.xml."
fi

echo "🚀 Starting build and publish process..."

echo "📦 Building and deploying to the staging API..."
mvn clean deploy -Prelease
echo "✅ Maven deploy completed."

echo "🔎 Looking for the open staging repository for $NAMESPACE..."
SEARCH=$(curl -sS -w '\n%{http_code}' -H "Authorization: Bearer $OSSRH_LABS_TOKEN" \
  "$API/manual/search/repositories?ip=any&profile_id=$NAMESPACE")
CODE=$(printf '%s' "$SEARCH" | tail -n1)
BODY=$(printf '%s' "$SEARCH" | sed '$d')
if [ "$CODE" != "200" ]; then
  echo "❌ Repository search failed (HTTP $CODE). Check OSSRH_LABS_TOKEN."
  echo "$BODY"
  exit 1
fi

KEYS=$(printf '%s' "$BODY" | python3 -I -c '
import sys, json
for r in json.load(sys.stdin).get("repositories", []):
    if r.get("state") == "open":
        print(r["key"])
')
COUNT=$(printf '%s' "$KEYS" | grep -c . || true)
if [ "$COUNT" -ne 1 ]; then
  echo "❌ Expected exactly 1 open repository for $NAMESPACE, found $COUNT."
  echo "$BODY"
  exit 1
fi

echo "📤 Moving $KEYS to the Central Portal (you will click Publish)..."
RESP=$(curl -sS -w '\n%{http_code}' -X POST -H "Authorization: Bearer $OSSRH_LABS_TOKEN" \
  "$API/manual/upload/repository/$KEYS?publishing_type=user_managed")
CODE=$(printf '%s' "$RESP" | tail -n1)
if [ "$CODE" != "200" ] && [ "$CODE" != "204" ]; then
  echo "❌ Upload to the Portal failed (HTTP $CODE)."
  printf '%s\n' "$RESP" | sed '$d'
  exit 1
fi

echo "🎉 Done. Open https://central.sonatype.com/publishing/deployments, wait for VALIDATED, then click Publish."
