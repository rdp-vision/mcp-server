<p align="center">
  <a href="https://rdp.vision/?utm_source=github&utm_medium=readme&utm_campaign=mcp-server"><img src="assets/banner.png" alt="Rdp.Vision MCP server: let your AI agent rent the server"></a>
</p>

<p align="center">
  <a href="https://rdp.vision/?utm_source=github&utm_medium=readme&utm_campaign=mcp-server">Website</a> ·
  <a href="https://rdp.vision/docs/api/mcp?utm_source=github&utm_medium=readme&utm_campaign=mcp-server">MCP docs</a> ·
  <a href="https://rdp.vision/docs/api?utm_source=github&utm_medium=readme&utm_campaign=mcp-server">API reference</a> ·
  <a href="https://rdp.vision/pricing?utm_source=github&utm_medium=readme&utm_campaign=mcp-server">Pricing</a>
</p>

# Rdp.Vision MCP server

A remote [Model Context Protocol](https://modelcontextprotocol.io) server that lets Claude, Cursor, Codex, VS Code and other MCP clients order and manage servers on [Rdp.Vision](https://rdp.vision/?utm_source=github&utm_medium=readme&utm_campaign=mcp-server): Windows RDP, Linux VPS and storage VPS, paid with crypto.

You ask your agent for a server, it checks the plans and your balance, orders, waits until the server is up and hands you the IP and login.

- **Endpoint:** `https://rdp.vision/mcp` (Streamable HTTP, stateless)
- **Auth:** an Rdp.Vision API key sent as `Authorization: Bearer rv_...`
- **Registry:** listed in the official MCP registry as `vision.rdp/servers` and on [Glama](https://glama.ai/mcp/connectors/vision.rdp/servers)

[![Rdp.Vision MCP connector](https://glama.ai/mcp/connectors/vision.rdp/servers/badges/score.svg)](https://glama.ai/mcp/connectors/vision.rdp/servers)

Nothing to install or host. This repository holds the setup for each client, the tool list and the registry manifest.

## Get an API key

1. Sign up at [rdp.vision](https://rdp.vision/?utm_source=github&utm_medium=readme&utm_campaign=mcp-server). An email address or a Telegram account is enough, no ID.
2. Open **Settings > API keys** ([rdp.vision/profile#api](https://rdp.vision/profile#api)) and create a key.
3. Pick the scopes the agent needs. The key is shown once.

| Scope | Lets the agent |
|---|---|
| `read` | see the balance, servers, payments and plans |
| `credentials` | read server passwords |
| `power` | start, stop and restart servers |
| `order` | order servers from the balance |
| `renew` | renew servers and turn auto renew on or off |
| `topup` | create crypto invoices to top up the balance |
| `reinstall` | reinstall a server (erases it) |

New keys start with `read`, `credentials` and `power`. Add `order` and `topup` only if the agent should spend money. Keys can expire after 1 to 365 days and are rate limited to 120 requests per minute.

## Setup

Replace `rv_your_key` with your key. Ready-made files are in [`examples/`](examples).

### Claude Code

```bash
claude mcp add --transport http rdp-vision https://rdp.vision/mcp \
  --header "Authorization: Bearer rv_your_key"
```

### Cursor

`~/.cursor/mcp.json`

```json
{
  "mcpServers": {
    "rdp-vision": {
      "url": "https://rdp.vision/mcp",
      "headers": { "Authorization": "Bearer rv_your_key" }
    }
  }
}
```

### VS Code

`.vscode/mcp.json`. VS Code asks for the key once and stores it.

```json
{
  "inputs": [
    { "type": "promptString", "id": "rdpv-key", "description": "Rdp.Vision API key", "password": true }
  ],
  "servers": {
    "rdp-vision": {
      "type": "http",
      "url": "https://rdp.vision/mcp",
      "headers": { "Authorization": "Bearer ${input:rdpv-key}" }
    }
  }
}
```

### Codex CLI

`~/.codex/config.toml`, with the key in the `RDPV_API_KEY` environment variable:

```toml
[mcp_servers.rdp-vision]
url = "https://rdp.vision/mcp"
bearer_token_env_var = "RDPV_API_KEY"
```

### Claude Desktop

Claude Desktop's config file starts local servers only, so the remote server goes through [mcp-remote](https://www.npmjs.com/package/mcp-remote) (needs Node.js). In `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "rdp-vision": {
      "command": "npx",
      "args": ["-y", "mcp-remote", "https://rdp.vision/mcp", "--header", "Authorization:${RDPV_AUTH}"],
      "env": { "RDPV_AUTH": "Bearer rv_your_key" }
    }
  }
}
```

### Any other client

Point it at `https://rdp.vision/mcp` with the header `Authorization: Bearer rv_your_key`. The server speaks protocol versions 2025-06-18, 2025-03-26 and 2024-11-05.

## Tools

| Tool | What it does | Scope |
|---|---|---|
| `list_plans` | Plans with vCPU, RAM, disk and monthly price, plus region and OS ids | `read` |
| `get_account` | Balance in USD | `read` |
| `list_servers` | Your servers with status, IP, plan, location and expiry | `read` |
| `get_server` | One server in detail, including login and setup progress | `read` (+ `credentials` for the password) |
| `power_server` | Start, stop or restart a server | `power` |
| `order_server` | Order a server, paid from the balance | `order` |
| `renew_server` | Extend a server by 1 to 12 months | `renew` |
| `set_auto_renew` | Turn automatic renewal on or off | `renew` |
| `create_topup_invoice` | Crypto invoice to top up the balance (USDT, USDC, BTC, ETH, LTC, SOL, BNB, XMR) | `topup` |
| `list_payments` | Invoices and top-ups with their status | `read` |
| `reinstall_server` | Fresh OS on a server, erases everything | `reinstall` |

Read-only tools are marked `readOnlyHint` and `reinstall_server` is marked `destructiveHint`, so clients that ask before risky calls will ask there.

## Things to try

- "Which Linux plans do you have in Frankfurt and what do they cost?"
- "Order the cheapest Ubuntu 24.04 server in Amsterdam for one month and tell me when it's ready."
- "My balance is low. Make a $20 top-up invoice in USDT on Solana."
- "Restart my Windows server and check that it comes back."
- "Turn on auto renew for every server that expires this month."

A Linux server is ready 1 to 5 minutes after the order, Windows in 10 to 20 minutes. The agent can poll `get_server` until the status is running.

## Good to know

- Orders and renewals are paid from your account balance. If it's too low, the agent creates a top-up invoice and you pay it from your wallet. The agent never holds your crypto.
- A key only reaches the endpoints its scopes allow. Sign-in settings, affiliate settings and key management can't be reached with a key at all.
- Revoke a key any time under Settings > API keys.

## About Rdp.Vision

Windows RDP (Windows Server 2019, 2022, 2025) and Linux VPS (Ubuntu, Debian, AlmaLinux, Rocky Linux and more) in Amsterdam, Frankfurt, Warsaw, Romania, New York and Hong Kong. Same price in every location, paid with crypto, no KYC. See [rdp.vision](https://rdp.vision/?utm_source=github&utm_medium=readme&utm_campaign=mcp-server).

Questions or problems: support@rdp.vision

## License

MIT for everything in this repository. The service itself is run by Vision Limited.
