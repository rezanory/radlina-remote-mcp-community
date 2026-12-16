# Install Radlina Remote MCP Community with ChatGPT

This guide minimizes manual work. First connect the ChatGPT integrations that can be connected before local setup; then run the Windows installer once. The custom Radlina MCP plugin is installed **after** a reachable, authenticated MCP endpoint exists.

> **Alpha / current boundary:** The repository has local Windows installation/build/test instructions. Community-to-ChatGPT remote networking, OAuth authorization, and phone-to-PC operation have **not** been verified end to end. The installer does not claim otherwise and does not enable public ingress.

## Important distinction: three ChatGPT integrations

1. **GitHub** — connect the official GitHub integration so ChatGPT can inspect this public repository.
2. **Tailscale** — find the Tailscale integration in ChatGPT, inspect its publisher, permissions and actual tools, then connect it if appropriate. This integration is separate from the Windows Tailscale client.
3. **Radlina Remote MCP Community** — this is a custom MCP connection to the server you install on Windows. It cannot be fully created/installed at the beginning: ChatGPT needs a real, reachable MCP endpoint and its authentication flow first. The repository is not currently a one-click item in the public plugin directory.

## Phase 1 — Connect the available ChatGPT integrations first

### 1. GitHub

In ChatGPT, open **Settings / Plugins (or Apps, depending on the current interface)**, find **GitHub**, choose Connect, and complete GitHub authorization yourself.

Then ask ChatGPT:

> Using my GitHub integration, inspect the README.md, package.json, CHATGPT_INSTALL_ASSISTANT.md and INSTALL-RADLINA.ps1 files in rezanory/radlina-remote-mcp-community. Do not change anything yet. Report the repository revision and any installation blockers.

A public repository can also be inspected without granting write permissions. Do not grant more access than needed.

### 2. Tailscale integration in ChatGPT

Find **Tailscale** in the ChatGPT Plugins/Apps directory. Inspect the publisher, requested permissions, and the actual tools/capabilities shown for your account. Connect it only if the listing is appropriate and you accept its permissions.

After connecting, ask:

> List the Tailscale tools actually available in this ChatGPT conversation. For each, state whether it is read-only or can change my tailnet. Do not make any changes.

Do not assume that a listing or a successful sign-in means ChatGPT can reach a service running on your Windows PC. If the integration is not available, record that and continue; the Windows client is a separate requirement.

### 3. Radlina custom MCP connection — prepare, do not install prematurely

Radlina Community is a custom MCP server, not a pre-existing directory listing. Do not attempt to create its ChatGPT connection yet. The local server initially binds to 127.0.0.1, which is reachable only from the Windows computer. A remote ChatGPT service cannot use that loopback address.

The custom connection can be created only after the project has a verified HTTPS MCP route and matching authentication/OAuth configuration. This alpha release does not yet prove that route. Keep this stage **BLOCKED / NOT VERIFIED** until it is independently tested.

## Phase 2 — One-run Windows installation

### Requirements

- Windows 10/11, x64 or ARM64.
- Microsoft winget (App Installer) for Git, ripgrep and Tailscale.
- Internet access.
- A standard Windows user account. Do not run the Radlina server as Administrator.
- Approve any Windows UAC prompt yourself. The script does not request or store account passwords, tokens, OAuth codes or Tailscale auth keys.

### Run the installer

1. Download INSTALL-RADLINA.cmd from this repository.
2. Double-click INSTALL-RADLINA.cmd. It downloads the PowerShell installer from a pinned GitHub revision and runs it in a temporary process-scoped execution-policy bypass. Approve any Windows UAC prompt yourself.
3. Do not run it as Administrator. Review the displayed PASS / FAILED / BLOCKED summary and the log at %USERPROFILE%\radlina-community-install.log.

If you prefer to inspect the PowerShell source before running it, download INSTALL-RADLINA.ps1 and run it manually from a normal PowerShell window:

~~~powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
& "$env:USERPROFILE\Downloads\INSTALL-RADLINA.ps1"
~~~

The execution-policy change applies only to that PowerShell process; it does not change the machine or user policy permanently.

### What the installer does

- Checks Windows architecture and the availability of winget.
- Installs Git and ripgrep with winget only if missing.
- Installs the Tailscale Windows client unless -SkipTailscale is supplied.
- Downloads the official Node.js 24.20.0 portable archive and verifies it against the SHA-256 value in Node.js's official SHASUMS256.txt. It keeps this Node version under the current user's LocalAppData rather than replacing a globally installed Node.js.
- Clones the public repository into %USERPROFILE%\radlina-remote-mcp-community, or fast-forwards an existing clean checkout from the same origin. It stops rather than overwriting a non-repository folder, a different origin, or local modifications.
- Runs npm ci --ignore-scripts, build, typecheck and tests.
- Creates config/local.json only if it does not already exist. Existing configuration is preserved.
- Leaves the server loopback-only, with no public ingress and no command allowlist enabled.
- Prints a stage-by-stage report and writes a transcript to %USERPROFILE%\radlina-community-install.log.

If the script stops, read the first FAILED stage and the log. Correct that issue and rerun; it is designed to preserve an existing checkout and configuration. If winget is missing, install/update Microsoft's App Installer, then rerun.

To skip installation of the Tailscale Windows client, use the manual PowerShell invocation with -SkipTailscale. The double-click launcher uses the default full installation.

The ChatGPT Tailscale integration and Windows Tailscale client are separate. After installation, open Tailscale and complete sign-in/device approval yourself. Do not enable Funnel or public ingress as an installation shortcut.

## Phase 3 — Start and verify the local server

After a successful installer run:

~~~powershell
Set-Location "$env:USERPROFILE\radlina-remote-mcp-community"
npm start
~~~

The installer uses its verified portable Node.js for build and tests. If npm is not globally installed, use the portable npm path:

~~~powershell
& "$env:LOCALAPPDATA\RadlinaCommunity\tools\node-v24.20.0-win-x64\npm.cmd" start
~~~

For ARM64, replace win-x64 with win-arm64.

Keep this terminal open. The local endpoint is http://127.0.0.1:17337/mcp. An unauthenticated HTTP 401 response is only a basic auth-boundary check; it is not proof of ChatGPT connectivity or completed OAuth.

## Phase 4 — Secure remote connection and Radlina plugin

Do not expose the server publicly from this guide. Tailscale Serve is tailnet-only; that does not normally make a private tailnet endpoint reachable by ChatGPT's remote service. Tailscale Funnel publishes a service to the public internet and is deliberately **not enabled** by this installer.

Investigate a supported Secure MCP Tunnel or another reviewed HTTPS deployment path. Before enabling any route, verify TLS, OAuth issuer and audience, allowed hosts, redirect URIs, authorization approval, and the server's security posture. Compatibility of this Community alpha with OpenAI Secure MCP Tunnel has not yet been demonstrated.

Only after an independently verified HTTPS MCP endpoint ending in /mcp and matching OAuth flow exist:

1. In ChatGPT on the web, open **Settings / Plugins (or Apps) → Add custom MCP server** (labels and availability may vary).
2. Enter the actual tested endpoint and configure its supported authentication.
3. Review the server identity, requested permissions and tool list.
4. Complete authorization yourself. Approve only a client and permissions you recognize.
5. Install the resulting Radlina connection and test a harmless read-only request first.
6. Test mobile use separately. Do not infer it from a successful web test.

If custom MCP connections are not available for your account/workspace, record the limitation rather than trying to bypass it.

## Completion checklist

| Stage | Required evidence | Status |
|---|---|---|
| GitHub integration | ChatGPT can read the public repository | User/account-specific |
| Tailscale ChatGPT integration | Actual tools and permissions inspected | User/account-specific |
| Tailscale Windows client | Installed and device signed in | Installer + user sign-in |
| Node.js / Git / ripgrep | Version and executable checks pass | Installer report |
| Local Community build | Build, typecheck and tests pass | Installer report |
| Local server | Starts on loopback | Must be tested after install |
| Secure remote route | Verified HTTPS route reachable by ChatGPT | **NOT VERIFIED** |
| Radlina custom MCP plugin | Created, authorized and tools discovered | **BLOCKED until route/OAuth verified** |
| Read-only end-to-end | Real ChatGPT tool call and result | **NOT VERIFIED** |
| Mobile-to-PC | Separate real mobile test | **NOT VERIFIED** |

Never mark a stage PASS without its evidence. Never publish access tokens, Tailscale keys, OAuth codes, private URLs, private device names, or unredacted logs.
