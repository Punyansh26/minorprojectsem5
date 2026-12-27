# AGENTS.md

Read [`.codex/AGENTS.md`](.codex/AGENTS.md) before doing any work in this repository.

Key hard guardrails summarized (authoritative version lives in `.codex/AGENTS.md`):
- **Never use connected MCP servers or external app/plugin connectors** (GitHub, Cloudflare, Vercel, etc.) — they belong to a different account. Use only local CLIs authenticated to **RTX** or **Punyansh** (`Punyansh26`) accounts.
- **Active targets:** `code/daddycode/` (main institute voice agent), `code/demo/` (Demo 1 — Kisan Saathi), `site/` (commercial website), `deploy/` (deployment kit & guides), `Presentation/` (final deck and media).
- **Obsolete:** `code/demo2/` — do not extend or deploy.
