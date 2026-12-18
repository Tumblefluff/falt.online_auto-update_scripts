#!/usr/bin/env bash
set -euo pipefail

GEN_JSON="/usr/local/sbin/gen.json"
OUT_JSON="/usr/local/sbin/list.json"
API_KEY="falt_YOUR_API_KEY_HERE"

# 1. Regenerate the FALT link JSON
/usr/bin/python3 /usr/local/sbin/falt_ip_update.py "$GEN_JSON" "$OUT_JSON"

# 2. Push to the api.php?action=update endpoint
curl -fsS -X POST "https://falt.online/api.php?action=update" \
  -H "Authorization: Bearer ${API_KEY}" \
  -H "Content-Type: application/json" \
  --data-binary @"${OUT_JSON}"
echo ""
