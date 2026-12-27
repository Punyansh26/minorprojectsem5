# AGENTS.md — Minorsem5 Voice-to-Voice Agent Workspace

Read this file first before editing code, running commands, or deploying anything in this repository.

## 1. Account & MCP Isolation (Hard Guardrail)

- **Do not invoke any MCP server or connected external app/plugin** (GitHub MCP, Cloudflare MCP, Vercel MCP, Linear, Notion, Figma, etc.). Those connectors are authenticated to a different account and must stay untouched for this project.
- **Use only RTX or Punyansh accounts** (e.g., GitHub `Punyansh26`, RTX/Punyansh Cloudflare and Vercel CLI profiles) via local CLI tools and explicit credentials.
- **Verify identity before every remote action:** run the relevant check (`git remote -v`, `gh auth status`, `npx wrangler whoami`, `npx vercel whoami`) and stop if the active account is not RTX or Punyansh.

## 2. Active Scope & Directory Status

This repository originated as an IIIT-NR 5th-semester B.Tech minor project and contains multiple sub-projects. Work only in the active targets unless the user asks otherwise:

| Path | Status | Purpose |
|---|---|---|
| `code/daddycode/` | **Active (Main)** | Full-duplex trilingual (Chhattisgarhi, Hindi, English) Institute Voice Agent, hybrid RAG (FAISS + local BGE-M3 + BM25 + FAQ cache), Answer Guard, and Bluetooth Phone Bridge. |
| `code/demo/` | **Relevant (Demo 1)** | Kisan Saathi agricultural voice commerce agent (local MMS-1B `hne` + Coqui VITS + Groq + FastMCP stdio tools + ACID JSON state). |
| `code/demo2/` | **Obsolete** | Earlier IIIT-NR helpdesk iteration superseded by `code/daddycode/`. Do not extend, refactor, or deploy. |
| `Presentation/` | **Reference Media** | Final presentation (`IIITNR_Minor_Project_Progress_PPT.pptx`), recorded live phone calls (`.m4a`), and demo videos (`demo1and2.mp4`, etc.). |
| `site/` | **Active (Product Site)** | Commercial static website selling our multilingual voice-to-voice AI agent service. |
| `deploy/` | **Active (Deployment)** | Ready-to-use deployment configs (Cloudflare Pages, Vercel, Cloudflare Tunnel, Docker GPU stack) and live deployment runbooks. |

For the full inventory of legacy/supporting directories (`app/voiceagent/`, `code/STT/`, `code/TTS/`, `code/Institute-voice-agent/`, `idea/`, `latex_report/`, `RTX/`, `run_colab/`), port allocations, and verified benchmark numbers, read [`.codex/PROJECT_MAP.md`](PROJECT_MAP.md).

## 3. Environments & Runtime Rules

- **Linux (this machine):** Use the existing Conda environment `minor` (`/home/rtx/miniconda3/envs/minor/bin/python`, Python 3.11.15). Activate with `conda activate minor`. Keep its existing `torch`, `transformers`, and `TTS` pins intact; do not create parallel `venv` folders or install into system Python.
- **Windows (`code/daddycode/`):** Uses two Conda environments: `uajy-rag` (Streamlit UI, RAG, FAISS, Gemini client) and `minor1` (CUDA STT on `:8001` and TTS on `:8000`). See [`code/daddycode/VOICE_AGENT_HANDOVER.md`](../code/daddycode/VOICE_AGENT_HANDOVER.md) when touching that stack.
- **Git & Secrets:** Leave changes uncommitted and unpushed unless the user explicitly asks to commit or push. Keep `.env`, `.streamlit/secrets.toml`, and API keys out of git, and keep `.pth` model weights in Git LFS.

## 4. Context Pointers

- Working on the main institute voice agent, RAG index, or phone bridge -> read [`code/daddycode/VOICE_AGENT_HANDOVER.md`](../code/daddycode/VOICE_AGENT_HANDOVER.md) and [`code/daddycode/phone_bridge/PHONE_BRIDGE_RUNBOOK.md`](../code/daddycode/phone_bridge/PHONE_BRIDGE_RUNBOOK.md).
- Working on Demo 1 (Kisan Saathi) or shared speech services -> read [`code/demo/README.md`](../code/demo/README.md) and [`code/AGENTS.md`](../code/AGENTS.md).
- Deploying the product website or exposing a live voice-agent demo -> read [`deploy/DEPLOY_GUIDE.md`](../deploy/DEPLOY_GUIDE.md).
- Looking up every folder, port, hardware budget, or verified benchmark metric -> read [`.codex/PROJECT_MAP.md`](PROJECT_MAP.md).
