#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${MCP_BASE_URL:-https://nuuuuuut.com}"

echo "[1/4] Checking MCP Server Card at ${BASE_URL}/.well-known/mcp.json"
curl -fsS "${BASE_URL}/.well-known/mcp.json" -H "Accept: application/json" | python3 -c '
import json, sys
data = json.load(sys.stdin)
assert data["endpoint"].endswith("/mcp"), data
assert len(data["tools"]) >= 13, data
res_uris = [r["uri"] if isinstance(r, dict) else r for r in data.get("resources", [])]
assert "nuuuuuut://coverage" in res_uris, res_uris
print("  OK:", data["name"], "v" + data["version"], "tools=" + str(len(data["tools"])), "resources=" + str(len(res_uris)))
'

echo "[2/4] Testing JSON-RPC initialize"
curl -fsS -X POST "${BASE_URL}/mcp" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test-mcp","version":"1.0"}}}' \
  | python3 -c '
import json, sys
res = json.load(sys.stdin)["result"]
assert res["serverInfo"]["name"] == "nuuuuuut-bike-repair", res
print("  OK: protocol=" + res["protocolVersion"], "version=" + res["serverInfo"]["version"])
'

echo "[3/4] Testing tools/list"
curl -fsS -X POST "${BASE_URL}/mcp" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' \
  | python3 -c '
import json, sys
tools = [t["name"] for t in json.load(sys.stdin)["result"]["tools"]]
required = [
    "check_availability",
    "get_services",
    "get_available_slots",
    "create_booking_order",
    "complete_booking_payment",
    "request_nearby_mechanics",
    "search_products",
    "top_up_wallet",
]
missing = [t for t in required if t not in tools]
assert not missing, f"Missing tools: {missing} (got {tools})"
print("  OK: tools=" + ", ".join(tools))
'

echo "[4/4] Testing public tool call get_services"
curl -fsS -X POST "${BASE_URL}/mcp" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"get_services","arguments":{"lang":"fr"}}}' \
  | python3 -c '
import json, sys
res = json.load(sys.stdin)["result"]
assert res["isError"] is False, res
sc = res.get("structuredContent") or json.loads(res["content"][0]["text"])
assert sc["services_count"] >= 1, sc
print("  OK: active services=" + str(sc["services_count"]))
'

echo "All Nuuuuuut MCP smoke checks passed."
