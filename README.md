# Radlina Remote MCP Community

A Windows-first, self-hosted MCP server for authorized local AI-agent workflows. This independent Community edition retains the V2 Smart Operator and scoped file, search, process, and diagnostic tools.

**Status:** pre-release candidate. Not a security sandbox, not multi-tenant, and not recommended for Internet exposure. Do not run as an administrator or as a service account. Local configuration is owned by the user.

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
