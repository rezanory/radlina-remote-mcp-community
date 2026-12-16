# Security policy

## Scope and trust boundary

Community is a single-owner, Windows-first local MCP execution service. Run it under a dedicated standard Windows user, never LocalSystem or an administrator. The default configuration binds loopback and grants no executable permissions. The OS account and local configuration owner are trusted; remote tool input is untrusted. Do not expose the service to the public Internet. This product is not a VM, container or sandbox.

## Report security issues

Use a private vulnerability report via GitHub if available, or contact the maintainer privately through the repository owner. Do not include live credentials or sensitive user data in public issues.

## Required invariants

- Authenticate every MCP request before dispatch; check required scopes for each operation.
- Keep file operations within explicit workspace roots; reject unsafe paths and junction escapes. Do not rely on these checks to protect against concurrent malicious local filesystem mutation.
- Deny execution by default; only explicitly permitted executable rules should be configured. Processes inherit OS-level access even with argument constraints.
- Do not retry operations with unknown side effects; use explicit idempotency and session ownership.
- Prefer local control, least privilege and per-user DPAPI; avoid sharing state across accounts.
- Do not ship user credentials, local state, private keys, audit logs, or internal infrastructure details.
- Keep commercial remote upgrade and remote trusted-owner activation out of Community.

No public exposure, multi-tenant isolation or comprehensive penetration test is claimed.
