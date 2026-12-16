# Third-party sources and notices

## Incorporated runtime dependencies

- Model Context Protocol TypeScript SDK v2 packages `@modelcontextprotocol/server`, `@modelcontextprotocol/node`, `@modelcontextprotocol/express`, and test client (current exact versions are in package-lock.json). Inspected source commit: `cc4b41617ce3601b1290d67216ea0b194a3cd9ac`. The repository is in an MIT-to-Apache-2.0 licensing transition; its license file governs individual contributions.
- MCP Inspector `2.13.0`, used only for protocol integration testing.
- WinSW `2.12.0`, MIT, release-tag commit `eef5bade59fca0254e387ac73ed7625ba6aa7147`.
- ripgrep `15.2.0`, release commit `e89fff89ac`, used as the bounded search engine.
- Node.js `24.20.0` LTS portable Windows runtime.
- Exact npm dependency versions and declared transitive licenses are recorded in package-lock.json. Generate a CycloneDX SBOM with npm run sbom. Dependencies are not vendored.

The Community edition does not ship WinSW, Node.js, ripgrep, third-party binaries, or the private deployment manifest. Install Node.js and ripgrep separately from their official sources.

## Reviewed and adapted as architectural references

- `wonderwhy-er/DesktopCommanderMCP`, MIT, inspected commit `56deabc3fe3c586f91728c56da5715712ff34eb6`. Its filesystem/search/process behavior informed capability parity. Its own security documentation correctly treats allowlists as guardrails, not a sandbox; this project implements an independent default-deny policy boundary.
- `desktop-commander/remote-desktop-commander`, inspected commit `b480501dcca59f802ebaf97f2f57b45252d0b720`. This public repository contains documentation/manifests; the hosted relay implementation is not open source and is not a project dependency.

## Deferred/reference-only projects

- `modelcontextprotocol/inspector`: official conformance UI/CLI; npm package is installed, source is not vendored.
- `supercorp-ai/supergateway`: prototype reference only, never the production security boundary.
- `cloudflare/workers-oauth-provider`: use only if a future Cloudflare issuer is selected.
- `PrefectHQ/fastmcp`: Python architecture reference only; this project remains one TypeScript stack.
- `microsoft/markitdown`: optional future document extraction after core acceptance.

No hosted Desktop Commander relay code, Supergateway server, FastMCP server, Cloudflare provider, or MarkItDown code is incorporated in this build.

## V2 Smart Operator architecture review

The following projects were reviewed for V2 workflow/orchestration design and are not runtime dependencies or copied source:

- `temporalio/sdk-typescript` and Temporal durable execution documentation: durability/retry reference; not adopted for V2 M01.
- `statelyai/xstate` v5: state-machine/actor architecture reference; not adopted for V2 M01.
- `taskforcesh/bullmq`: distributed Redis-backed queue reference; not adopted because M01 does not require Redis.
- Official Model Context Protocol Tasks extension and TypeScript SDK roadmap: interoperability reference; Radlina keeps its own durable SQLite boundary until the Tasks extension used by the official SDK is suitable for production adoption.

V2 M01 adds no new npm runtime dependency.

## Community dependency review

The npm lockfile is the dependency inventory. Runtime and development packages retain their upstream licenses; the Apache-2.0 license applies to original Community project code only. Inspector is a development-only external package. Its installed LICENSE describes the MIT-to-Apache-2.0 transition: contributions not relicensed remain MIT, newer code uses Apache-2.0, and non-specification documentation uses CC-BY-4.0. No upstream code or documentation is vendored. The original source-reference notices above are retained for provenance and are not claims of bundled third-party source.
