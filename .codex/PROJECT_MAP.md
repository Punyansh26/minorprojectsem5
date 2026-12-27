# Project Map & Verified Reference — Minorsem5

Detailed directory index, service ports, hardware constraints, and verified empirical facts for agents working in this workspace. Consult [`.codex/AGENTS.md`](AGENTS.md) for mandatory account/MCP guardrails and runtime rules.

## 1. Full Repository Inventory

| Path | Status | Contents & Notes |
|---|---|---|
| `.codex/` | Active | Authoritative agent rules (`AGENTS.md`) and this inventory (`PROJECT_MAP.md`). |
| `site/` | Active | Static commercial website selling our multilingual voice-to-voice agent service. |
| `deploy/` | Active | Cloudflare Pages, Vercel, Cloudflare Tunnel, Docker Compose GPU stack, launch scripts, and live deployment documentation. |
| `code/daddycode/` | Active (Main) | Primary IIIT-NR trilingual voice agent (nested git repo). Hosts Streamlit UI (`:8501`), GPU TTS (`:8000`), GPU STT + local BGE-M3 embedder (`:8001`), 92-doc/2,523-chunk hybrid index, and Windows Phone Link Bluetooth bridge (`phone_bridge/`). |
| `code/demo/` | Relevant (Demo 1) | Kisan Saathi agricultural voice shopping demo: local Meta MMS-1B (`hne`) + Coqui VITS + Groq (`openai/gpt-oss-120b`) + FastMCP 12-tool stdio server + atomic `.lock` JSON store (`data/shop.json`). |
| `code/demo2/` | Obsolete | Superseded IIIT-NR Streamlit/LangGraph helpdesk. Keep untouched for historical reference only. |
| `app/voiceagent/` | Legacy UI | Next.js 16 web UI built specifically against the obsolete `code/demo2/api_server.py`. |
| `code/STT/` | Shared Module | Standalone streaming FastAPI WebSocket STT microservice (`Faster-Whisper` + `Meta MMS-1B` + Silero VAD). |
| `code/TTS/` | Shared Weights | Pre-trained Chhattisgarhi Coqui VITS checkpoints (`Female/best_model.pth`, `Male/best_model.pth`, 22,050 Hz, Git LFS). |
| `code/Institute-voice-agent/` | Legacy Core | Earlier LangGraph institutional assistant and voice orchestrator used by `code/demo2/`. |
| `code/knowledgebaseenhanced/` | Supporting Data | Structured knowledge-base artifacts and cutoff extraction tables. |
| `code/laya-service/` | Experimental | Early voice/latency service experiments. |
| `Presentation/` | Final Media | Final project presentation (`IIITNR_Minor_Project_Progress_PPT.pptx`), recorded live phone calls (`.m4a`), demo videos (`demo1and2.mp4`, `My movie 1.mp4`, `WhatsApp Video...mp4`), and evaluation rubric templates. |
| `latex_report/` | Documentation | LaTeX academic project report (`main.tex`, `main.pdf`, benchmark figures). |
| `idea/` | Research Archive | Original proposals, architectural node docs (`xplain/`), and audit reports. |
| `RTX/` & `run_colab/` | Scratch / Bench | Local GPU benchmark logs and Google Colab launcher scripts. |

## 2. Main Stack Ports & Services (`code/daddycode/`)

| Service | Default Port | Key Endpoints | Runtime Hardware |
|---|---|---|---|
| Hybrid Streaming TTS (`TTS/tts_server.py`) | `8000` | `GET /health`, `POST /synthesize`, `WS /ws_audio/{session_id}` | CUDA GPU (~1.2 GB VRAM for Coqui VITS at 1.25x); English uses Windows SAPI on Windows or browser Web Speech fallback on Linux |
| Multilingual STT + Local Embedder (`STT/stt-service/run.py`) | `8001` | `GET /health`, `POST /transcribe`, `POST /embed`, `WS /ws/stt/{session_id}` | CUDA GPU (~1.5 GB Faster-Whisper `large-v3-turbo` + ~1.8 GB Meta MMS-1B `hne`) + CPU INT8 `BAAI/bge-m3` (6 threads, 0 GB VRAM) |
| Web UI & Voice Orchestrator (`app/main_streamlit.py`) | `8501` | Streamlit web interface + Web Audio playback | CPU + Gemini Flash API (`GEMINI_API_KEY`) |
| Bluetooth Phone Bridge (`phone_bridge/run_bridge.py`) | Local audio | Connects Windows Phone Link + VB-Audio Virtual Cable to `:8001` / `:8000` | Windows 11 host with paired phone |

Total GPU VRAM footprint: **~4.5 GB** (fits comfortably on a 6 GB RTX 4050 or 8 GB RTX 4060 laptop GPU).

## 3. Verified Empirical Facts (Use Only These Numbers)

Source: `Presentation/IIITNR_Minor_Project_Progress_PPT.pptx`, `code/daddycode/README.md`, `code/daddycode/VOICE_AGENT_HANDOVER.md`.

- **Team:** Punyansh Thakur, Harsh Dadsena, Aakash Sen (supervised by Prof. Santosh Kumar, Dr. SPM IIIT Naya Raipur).
- **Languages supported:** Chhattisgarhi (`hne`), Hindi (`hi`), English (`en`).
- **Corpus indexed (`code/daddycode/`):** 92 official institutional documents, 2,523 single-page chunks (9.86 MB FAISS index, 0.186 ms median Top-10 vector search via local `BAAI/bge-m3` + BM25 RRF).
- **Accuracy & Safety:**
  - **95.5%** pass rate on the 200-question trilingual benchmark (97.0% Chhattisgarhi, 98.5% Hindi, 90.9% English).
  - **94.4%** multi-turn coreference memory across 18 turns (100% in Chhattisgarhi and Hindi).
  - **92.6%** pass rate on 27 colloquial spoken dialect inquiries.
  - **100%** safe refusal on 23/23 out-of-scope and adversarial prompts; **0/200** fabricated page citations.
  - **489** automated unit tests passing in `code/daddycode/`.
- **Live Latency & Telephony:**
  - **2.06 s** median live Time-to-First-Audio (TTFA) across 34 real phone calls (119 caller turns, 48.5 min total audio); **1.41 s** English, **1.91 s** Chhattisgarhi.
  - **34 ms** live TTFA on Semantic FAQ Cache hits (10 curated topics / 61 trilingual phrases + 128-entry LRU cache).
  - **326 ms** median first-chunk streaming TTS delta; **16.8%** caller barge-in interruption rate cleanly cancelled mid-sentence (20/119 turns).
- **Reference Commerce Demo (`code/demo/` — Kisan Saathi):**
  - 12 FastMCP stdio tools, deterministic IGKV agronomic seed calculations, hard KVK refusal gate for pesticide dosage/plant disease, atomic `.lock` JSON persistence, 0 ms fast-path shortcuts for cart/checkout.

## 4. Account & Remote Reference

- Primary GitHub remote for this workspace: `github.com/Punyansh26/minorprojectsem5` (Punyansh account).
- Nested `code/daddycode/` remote: `github.com/Heux16/iiitnr-voice-bot` (teammate upstream repo — do not push without explicit instruction).
- Any new deployment repo, Cloudflare Pages project, Cloudflare Tunnel, or Vercel project must be created strictly under **RTX** or **Punyansh** accounts via CLI (`wrangler`, `vercel`, `gh`), never through MCP integrations.
