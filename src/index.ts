import { runApp } from "./app-entry.js";
void runApp().catch((error: unknown) => { console.error("[server] startup failed", error instanceof Error ? error.message : "unknown error"); process.exitCode = 1; });
