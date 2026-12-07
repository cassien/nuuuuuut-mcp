# Nuuuuuut MCP Server (`v1.10.0`)

> **FR :** Serveur MCP (*Model Context Protocol*) distant officiel pour **[Nuuuuuut](https://nuuuuuut.com)** : réservation en temps réel à **La Rochelle et alentours** (Charente-Maritime, `17000–17690`, 20 communes), mise en relation en 1 clic avec **16 600+ réparateurs locaux dans 494 villes réparties sur 15 pays européens** (lorsque hors zone atelier mobile), et catalogue de plus de 41 000 pièces vélo. Streamable HTTP (`https://nuuuuuut.com/mcp`) avec OAuth 2.1 + PKCE, SMS OTP et Stripe SPT / MPP HTTP 402.

Official remote **Model Context Protocol (MCP)** server for **[Nuuuuuut](https://nuuuuuut.com)** — real-time mobile bike repair booking in **La Rochelle, Charente-Maritime (`17000+`, France)**, 1-click dispatch to **16,600+ local bicycle mechanics across 494 cities in 15 European countries**, and a **41,340+ bicycle parts & accessories catalog**.

- **Endpoint (Streamable HTTP):** `https://nuuuuuut.com/mcp`
- **Server Version:** `1.10.0`
- **MCP Protocol Versions:** `2025-06-18`, `2025-03-26`, `2024-11-05`
- **Authentication:** Optional **OAuth 2.1 + PKCE** (`scope: mcp`) with RFC 7591 Dynamic Client Registration (public tools require no login; account tools require OAuth 2.1; booking/payment/out-of-zone dispatch tools require 6-digit SMS OTP verification)
- **Autodiscovery:** [`https://nuuuuuut.com/.well-known/mcp.json`](https://nuuuuuut.com/.well-known/mcp.json)

---

## Geographic Coverage

- **Live Real-Time Mobile Workshop Booking:** **La Rochelle** (Charente-Maritime, France) — 20 municipalities across 9 postal codes (`17000`, `17137`, `17138`, `17139`, `17140`, `17180`, `17220`, `17440`, `17690`) with instant slot selection (`get_available_slots`) and checkout (`create_booking_order`).
- **1-Click Local Mechanic Dispatch (`request_nearby_mechanics`):** Outside live mobile workshop zones, Nuuuuuut covers **494 major cities across 15 European countries** (**France, Poland, Germany, Spain, Italy, Belgium, Netherlands, Norway, Denmark, Sweden, Portugal, Austria, Ireland, Finland, Luxembourg**) backed by **16,600+ listed bicycle mechanics** (auto-expanding radius up to 52 km).
- Live JSON directory available via MCP resource `nuuuuuut://coverage` and [`https://nuuuuuut.com/api/nuuuuuut/v1/info`](https://nuuuuuut.com/api/nuuuuuut/v1/info).

---

## Quick Connect

### Claude.ai / Claude Desktop (Custom Connector)
1. Go to **Settings -> Connectors -> Add custom connector**
2. Name: `Nuuuuuut`
3. Remote MCP Server URL: `https://nuuuuuut.com/mcp`
4. Click **Connect** and sign in with your Nuuuuuut account (or use without login for public availability, pricing & catalog tools).

### Claude Code CLI
```bash
claude mcp add --transport http nuuuuuut https://nuuuuuut.com/mcp
```

### Cursor (`.cursor/mcp.json`)
```json
{
  "mcpServers": {
    "nuuuuuut": {
      "url": "https://nuuuuuut.com/mcp"
    }
  }
}
```

### VS Code (`.vscode/mcp.json`)
```json
{
  "servers": {
    "nuuuuuut": {
      "type": "http",
      "url": "https://nuuuuuut.com/mcp"
    }
  }
}
```

### Legacy / stdio-only MCP Clients (`mcp-remote`)
```json
{
  "mcpServers": {
    "nuuuuuut": {
      "command": "npx",
      "args": ["-y", "mcp-remote", "https://nuuuuuut.com/mcp"]
    }
  }
}
```

---

## Capabilities

### Tools (13 tools)

| Tool | Auth / Guardrail | Description |
| --- | --- | --- |
| `get_info` | Public (read-only) | Returns platform overview, live geographic coverage, and discovery endpoints. |
| `get_services` | Public (read-only) | Lists active bookable mobile workshop packages (fast puncture repair, monthly/annual overhaul, online bike assembly) with codes and durations. |
| `check_availability` | Public (read-only) | Checks mobile workshop coverage in La Rochelle (`17000+`, 20 municipalities), fastest & cheapest teaser slots, dynamic EUR pricing, or nearby mechanic availability across 494 cities in 15 European countries. |
| `get_available_slots` | Email + mobile phone + 6-digit SMS OTP | Step 2/3 of the booking funnel. Returns ISO 8601 bookable slots, `customer_session_token`, and `billing_prefill` after mandatory 6-digit SMS verification (even when signed in via OAuth 2.1, unless this phone was already SMS-verified). |
| `create_booking_order` | SMS-verified `customer_session_token` | Step 4/5 of the booking funnel. Prepares an **unpaid draft** booking order held for 9 minutes (never charges a card) and returns `checkout_url`, `saved_card` (if registered via instant checkout), and an MPP HTTP 402 payment block (`mpp_url` + Stripe `profile_id` / `network_id`) for `balance_due`. |
| `complete_booking_payment` | SMS-verified token + `customer_confirmed=true` | Step 5/5 of the booking funnel. Settles a booking order using a single-use Stripe Shared Payment Token (`spt_...`), registered saved card (`use_saved_card=true`), or customer Wallet (`use_wallet=true`), alongside MPP HTTP 402 via `mpp_url`. |
| `request_nearby_mechanics` | Email + phone + 6-digit SMS OTP + `customer_confirmed=true` | For out-of-zone addresses across 15 European countries: broadcasts a distress flare with the cyclist's `bike_issue` to nearby listed bicycle mechanics (radius up to 52 km). Enforces a 24h cooldown per customer. |
| `get_repair_pricing` | Public (read-only) | Searches and filters published bicycle workshop labor operations (Transmission, Direction, Braking, Wheels, E-bike, etc.) with EUR prices. |
| `search_products` | Public (read-only) | Searches Nuuuuuut's catalog of 41,340+ bicycle parts, tires, tubes, components, and accessories by keyword, SKU, or EAN barcode, returning EUR prices and direct `nuuuuuut.com` product URLs. |
| `get_my_profile` | OAuth 2.1 (`scope: mcp`, read-only) | Returns the signed-in user's profile, preferred language, Wallet balance, and saved intervention addresses. |
| `get_my_orders` | OAuth 2.1 (`scope: mcp`, read-only) | Returns the signed-in customer's recent orders, line items, and scheduled intervention slots. |
| `get_my_wallet` | OAuth 2.1 (`scope: mcp`, read-only) | Returns the signed-in customer's Wallet balance in EUR and recent credit/debit movements. |
| `top_up_wallet` | SMS-verified token + `customer_confirmed=true` | Generates an MPP HTTP 402 payment link (`mpp_url` + Stripe `profile_id`) to top up the customer's internal Nuuuuuut Wallet in EUR via Link/SPT (or immediately charges an optional single-use `spt_...`). Wallet credit applies once Stripe `payment_intent.succeeded` webhook completes. |

### Resources (4)
- `nuuuuuut://llms.txt` — LLM agent guidelines (Markdown)
- `nuuuuuut://services` — Active repair packages catalog (JSON)
- `nuuuuuut://info` — Platform metadata & endpoints (JSON)
- `nuuuuuut://coverage` — Live mobile workshop communes/postal codes & uncovered megacities directory across 15 European countries (JSON)

### Prompts (1)
- `book_bike_repair` — Step-by-step assistant workflow to match a repair package, confirm the cyclist's complete street address, check real-time slots, and share the booking link.

---

## Discovery, Auth & Payment Endpoints

| Resource | URL |
| --- | --- |
| Remote MCP Endpoint | `https://nuuuuuut.com/mcp` |
| MCP Server Card (SEP-1649 / SEP-2127) | `https://nuuuuuut.com/.well-known/mcp.json` |
| Alternate Server Card | `https://nuuuuuut.com/.well-known/mcp/server-card.json` |
| OAuth Protected Resource (RFC 9728) | `https://nuuuuuut.com/.well-known/oauth-protected-resource/mcp` |
| OAuth Authorization Server (RFC 8414) | `https://nuuuuuut.com/.well-known/oauth-authorization-server` |
| Dynamic Client Registration (RFC 7591) | `https://nuuuuuut.com/oauth/register` |
| AI Catalog Manifest (ARD 1.0) | `https://nuuuuuut.com/.well-known/ai-catalog.json` |
| Universal Commerce Protocol (UCP 1.0) | `https://nuuuuuut.com/.well-known/ucp` |
| OpenAI Plugin / Actions Manifest | `https://nuuuuuut.com/.well-known/ai-plugin.json` |
| OpenAPI 3.1 REST Spec | `https://nuuuuuut.com/api/nuuuuuut/v1/openapi.json` |
| MPP Order Payment (HTTP 402) | `https://nuuuuuut.com/api/nuuuuuut/v1/mpp/order/{commerce_order}/{token}` |
| MPP Wallet Top-Up (HTTP 402) | `https://nuuuuuut.com/api/nuuuuuut/v1/mpp/wallet-topup/{topup_id}/{token}` |
| LLM Guidelines | `https://nuuuuuut.com/llms.txt` |

---

## Security, Payments & Privacy

- **Mandatory SMS OTP & Human-in-the-Loop Confirmation:** Revealing full slots (`get_available_slots`) and creating draft bookings (`create_booking_order`) always require BOTH email and a 6-digit SMS OTP verification (`status="sms_verification_required"`). `create_booking_order` creates an unpaid draft held for 9 minutes and **never** debits funds. Any charge via `complete_booking_payment` or `top_up_wallet` requires an explicit `customer_confirmed=true` confirmation guardrail and an SMS-verified `customer_session_token`.
- **Payment Settlement Options (Stripe SPT, MPP HTTP 402, Wallet & Saved Card):** Supports Stripe Shared Payment Tokens (`spt_...`), Machine Payments Protocol HTTP 402 challenge/credential routes (`/api/nuuuuuut/v1/mpp/...`), customer Wallet settlement, registered saved card (`use_saved_card=true`), or browser handoff (`checkout_url`). Raw single-use `spt_...` tokens are never written to audit logs.
- **OAuth 2.1 + PKCE:** Personal read-only tools (`get_my_profile`, `get_my_orders`, `get_my_wallet`) require a valid Bearer token (`scope="mcp"`) obtained after explicit user consent. Invalid or missing tokens return HTTP `401` with an RFC 9728 `WWW-Authenticate` challenge.
- **Abuse Protection:** Built-in rate limiting applies on `/mcp` (`180` requests/min globally, `60` searches/min and `500`/hour on `search_products`, max `10` JSON-RPC items per batch, no `offset` catalog scraping).

---

## Smoke Testing

```bash
./scripts/test-mcp.sh
```

---

## License

MIT License — see [LICENSE](./LICENSE).
