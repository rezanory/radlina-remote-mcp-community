# Radlina Remote MCP Community

A Windows-first, self-hosted MCP server for authorized local AI-agent workflows. This independent Community edition retains the V2 Smart Operator and scoped file, search, process, and diagnostic tools.

**Status:** pre-release candidate. Not a security sandbox, not multi-tenant, and not recommended for Internet exposure. Do not run as an administrator or as a service account.

## Guided setup: connect ChatGPT first, then one-run Windows install

1. Open [CHATGPT_INSTALL_ASSISTANT.md](CHATGPT_INSTALL_ASSISTANT.md) in a new ChatGPT conversation. Connect the GitHub integration and inspect the Tailscale integration first.
2. Download [INSTALL-RADLINA.ps1](INSTALL-RADLINA.ps1) and run it from a normal PowerShell window. It installs/checks local prerequisites, obtains the source, builds and tests the project, and creates local configuration without overwriting existing files.
3. Complete Tailscale device sign-in yourself. The ChatGPT Tailscale integration and Windows Tailscale client are separate.
4. Install the Radlina custom MCP connection in ChatGPT only after a secure, reachable HTTPS MCP endpoint and matching OAuth flow have been independently verified.

**Important:** Radlina is a custom MCP connection, not a pre-existing directory plugin that can be installed before the server exists. The local server initially binds to loopback. Community-to-ChatGPT remote networking, OAuth, and phone-to-PC operation are **not verified end-to-end**. The installer deliberately does not enable Tailscale Funnel, public ingress, or command execution permissions.

### One-run Windows installer

Download INSTALL-RADLINA.cmd and double-click it. The launcher fetches the PowerShell installer from a pinned GitHub revision and runs it with a process-only execution-policy bypass. Do not run it as Administrator; approve any UAC prompt yourself. For source review or manual execution, download INSTALL-RADLINA.ps1 separately.

The installer requires Microsoft winget (App Installer). It installs Git and ripgrep if missing, installs the Tailscale Windows client by default, downloads Node.js 24.20.0 as a checksum-verified per-user portable runtime, clones/updates only a clean checkout of this repository, runs dependency installation/build/typecheck/tests, and creates config/local.json only if absent. It writes %USERPROFILE%\radlina-community-install.log. See the assistant guide for details, failure recovery and security boundaries.

The double-click launcher installs the Windows Tailscale client by default. Advanced users who want to skip it can download INSTALL-RADLINA.ps1 and run it manually with -SkipTailscale.

## Important: ChatGPT and Tailscale are separate layers

- The GitHub integration lets ChatGPT inspect repository content; it does not install code on Windows.
- The Tailscale integration in ChatGPT has account-specific tools and permissions. Inspect its actual capabilities; do not assume it can install the Windows client or expose the Radlina server.
- Tailscale for Windows must be installed and the device signed in separately.
- Tailscale Serve is tailnet-only. Funnel exposes a service to the public internet and is not enabled by this project.
- A tailnet-only address is not generally reachable by ChatGPT's remote service. A compatible, verified secure HTTPS MCP route and OAuth configuration are required.

## Local quick start (manual fallback)

Prerequisites: Windows, Node.js >=24.20.0 <25, Git, and ripgrep. Use a standard, non-administrative Windows account. Open PowerShell in this repository.

~~~powershell
npm.cmd ci --ignore-scripts
npm.cmd run build
npm.cmd run setup -- "C:\path\to\rg.exe" 17337
npm.cmd start
~~~

The setup command refuses to overwrite an existing config/local.json. The generated configuration binds only to loopback, uses a dedicated workspace and state directory, and enables no executable or trash permissions by default. Local operation does not prove ChatGPT remote connectivity.

## Create and install the Radlina custom MCP connection

This stage requires a previously verified secure MCP connection. The default http://127.0.0.1:17337/mcp is local to the PC and cannot be entered as a remote ChatGPT endpoint. This Community alpha has **not** yet been verified end-to-end with ChatGPT or Secure MCP Tunnel.

After a secure HTTPS endpoint ending in /mcp and matching OAuth configuration are independently tested, use ChatGPT on the web to add a custom MCP server, review its identity and permissions, authorize it, and install it. Availability depends on account and workspace policies. Follow [OpenAI's current guide](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt). Do not expose this alpha server publicly based only on these notes.

## Capabilities

42 MCP tool definitions are retained; the commercial remote upgrade and trusted-owner activation tools are excluded. Smart Operator plans are persisted and retried only when explicitly safe. Configuration, audit, and process ownership checks remain available. No commercial control plane, private history, Windows service installer, deployment secrets, or bundled binaries are included.

## Development

~~~powershell
npm run typecheck
npm run build
$env:COMMUNITY_RIPGREP = "C:\path\to\rg.exe"
npm test
npm audit --omit=dev
npm audit
npm run sbom
~~~

Tests use temporary workspaces and local listeners. Test reports and real installation state must not be committed.

Read SECURITY.md before enabling write or process operations. Third-party dependencies retain their own licenses; see THIRD_PARTY_NOTICES.md.

This candidate is not an official release until independent verification completes.
