# Radlina Remote MCP Community

A Windows-first, self-hosted MCP server for authorized local AI-agent workflows. This independent Community edition retains the V2 Smart Operator and scoped file, search, process, and diagnostic tools.

**Status:** pre-release candidate. Not a security sandbox, not multi-tenant, and not recommended for Internet exposure. Do not run as an administrator or as a service account. Local configuration is owned by the user.

## Guided installation with ChatGPT

Open [CHATGPT_INSTALL_ASSISTANT.md](CHATGPT_INSTALL_ASSISTANT.md), attach it to a new ChatGPT conversation or paste its text, and ask ChatGPT to guide you through the installation. It includes GitHub and Tailscale plugin discovery, Windows prerequisites, and the custom ChatGPT plugin setup. The guide explicitly identifies the currently unverified Community remote-connection steps.

## Important: connecting ChatGPT and Tailscale

The quick start below starts the Community server locally; **it does not by itself connect ChatGPT**. Node.js, npm and ripgrep are required for local operation. For a Tailscale-based deployment, install and sign in to [Tailscale for Windows](https://tailscale.com/download/windows) as well. Tailscale is one possible networking choice, not a dependency for every local MCP client.

**Community-to-ChatGPT remote access is not yet verified end-to-end.** This alpha release is configured for loopback only and must not be assumed to have the same capabilities or network configuration as Radlina Remote Full MCP V2. A complete, independently tested setup guide is pending.

### Create and install the Radlina plugin in ChatGPT

**You must create and install your own custom connection in ChatGPT.** Installing Node.js, Tailscale, or this repository does not install a ChatGPT plugin, and this repository is not a one-click listing in the ChatGPT plugin directory. Use ChatGPT on the web with an account/workspace that permits custom MCP connections. OpenAI's current help describes availability and admin requirements for Business and Enterprise/Edu; availability for individual accounts may differ. See [OpenAI's instructions](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt).

**Prerequisite:** Keep the Windows server running and first set up and verify a secure network path that ChatGPT can reach. The default `http://127.0.0.1:17337/mcp` is local to the PC and cannot be entered as a remote ChatGPT endpoint. This Community alpha has **not** yet been verified end-to-end with ChatGPT or Secure MCP Tunnel. Do not expose it publicly based solely on these instructions.

1. On the web, open ChatGPT and navigate to **Plugins**. Select **+**, then **Add custom MCP server**.
2. Enter a recognizable name, such as **Radlina Remote MCP Community**. Add a description if you wish.
3. Under **Connection**, enter your tested HTTPS MCP server URL ending in `/mcp`, or select a supported Secure MCP Tunnel if applicable. An HTTPS address alone is not sufficient: server issuer, host and authorization settings must match the chosen connection. Tunnel compatibility with this Community release remains unverified.
4. Configure **OAuth**. Follow the authorization prompts. If the Radlina authorization page shows a local approval command, open a second PowerShell window in the repository directory, run the exact displayed `npm run control -- approve ...` command, and refresh the authorization page. Approve only a recognized client and its intended permissions.
5. Review the risk warning and requested tools. If appropriate, select **I understand and want to continue**, then **Create as a plugin**. Tool discovery and authorization may happen during this flow; follow the current on-screen instructions.
6. Find the resulting plugin in your personal plugins or applicable workspace and select **Install plugin**. If prompted, finish connecting. Creating the plugin and installing it are separate steps.
7. Start a new chat, type `@`, and select **Radlina Remote MCP Community**. First ask it to list a harmless file in the configured workspace. Confirm the named plugin/tool was actually called. Write operations and explicitly allowlisted commands should only be tested after reviewing their permissions and prompts.
8. If you cannot add a custom server, check account/workspace eligibility and permissions; organization administrators may control them. If tools do not appear, revisit the plugin details and refresh its tool list after correcting connection or authorization errors.

OpenAI states that *adding* a custom MCP connection is web-only. The Community mobile-use workflow is unverified; adding Tailscale to a phone or simply leaving a browser open does not by itself prove the ChatGPT service can reach the PC. Your PC and necessary server/network services must remain running for a remote session.

### How the pieces fit together

1. Install Node.js 24.20.x and ripgrep on Windows; clone or download this repository. Open PowerShell as a standard user and run the local quick start below, replacing the example ripgrep path with your actual `rg.exe` path.
2. For a Tailscale-based setup, install Tailscale, sign in, and verify that the Windows device is connected. [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve) serves the tailnet only. A tailnet-only address is not generally reachable by ChatGPT's remote service. [Tailscale Funnel](https://tailscale.com/docs/features/tailscale-funnel) publishes a service to the internet; it is **not enabled by this project** and should not be turned on without an appropriate security review.
3. A reachable HTTPS MCP endpoint and matching OAuth issuer, allowed host and redirect settings are required for remote connection. The generated `config/local.json` uses a loopback URL and does not configure these. Do not copy the Full edition's private address or credentials into the repository. Do not expose this alpha server publicly based only on these notes.
4. After a secure, compatible endpoint has been configured and tested, in ChatGPT on the web open **Plugins → + → Add custom MCP server**, enter the HTTPS URL ending in `/mcp`, select OAuth, review the warning, create and install the plugin. Availability depends on account and workspace policies. Follow [OpenAI's current guide](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt).
5. The authorization screen asks for local approval. In another terminal in the project directory, run the exact `npm run control -- approve ...` command shown on that screen, then refresh it. Only approve a client and permissions you recognize.
6. In a new conversation select the plugin with `@` and begin with a read-only request against the configured workspace. Writing and command execution require explicit authorization; executables are denied by default. Stop and investigate if connection, authentication or tool discovery fails.

A mobile ChatGPT conversation can use an available connected plugin, but the Community remote-to-ChatGPT path and mobile workflow have not been independently demonstrated in this release. The computer must be on and its required services running. The Full edition's mobile workflow is a separate installation and is not proof of Community compatibility.

## Quick start (Windows)

Prerequisites: Node.js 24.20.x and ripgrep from their official distributions. Use a standard, non-administrative Windows account. Open PowerShell in this repository.

```powershell
npm ci --ignore-scripts
npm run build
npm run setup -- "C:\path\to\rg.exe" 17337
npm start
```

The generated configuration binds only to loopback, uses a dedicated workspace and state directory, and enables no executable or trash permissions by default. Configuration is stored in config/local.json (ignored by Git). Run the approval command printed by the OAuth authorization page from a second terminal in the same project directory. Connect a compatible Streamable HTTP MCP client to http://127.0.0.1:17337/mcp with OAuth. Client compatibility is not guaranteed.

Only add specific trusted executables and argument rules after reviewing the risks. An executable may access anything the OS account can access; an allowlist is not a sandbox. Keep credentials and personal files outside the workspace. Do not forward this port publicly.

## Capabilities

42 MCP tool definitions are retained; the commercial remote upgrade and trusted-owner activation tools are excluded. Smart Operator plans are persisted and retried only when explicitly safe. Configuration, audit, and process ownership checks remain available. No commercial control plane, private history, Windows service installer, deployment secrets, or bundled binaries are included.

## Development

```powershell
npm run typecheck
npm run build
$env:COMMUNITY_RIPGREP = "C:\path\to\rg.exe"
npm test
npm audit --omit=dev
npm audit
npm run sbom
```

Tests use temporary workspaces and local listeners. Test reports and real installation state must not be committed.

Read SECURITY.md before enabling write or process operations. Third-party dependencies retain their own licenses; see THIRD_PARTY_NOTICES.md.

This candidate is not an official release until independent verification completes.
