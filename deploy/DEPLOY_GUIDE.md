# Live Deployment Guide — SwarRelay Site & Voice-to-Voice Agent Stack

This guide covers everything needed to put **both** the commercial product site (`site/`) and the live multilingual voice-to-voice agent (`code/daddycode/` + `code/demo/`) online so you can present them to clients, investors, or institutional partners.

> **Account Rule (Mandatory):** Never deploy via connected MCP servers or IDE plugins. Run all commands locally using CLIs authenticated strictly to **RTX** or **Punyansh** (`Punyansh26`) accounts. Verify identity before every deploy (`git remote -v`, `npx wrangler whoami`, `npx vercel whoami`).

---

## Architecture Overview: Two-Part Deployment

Because the commercial website is pure static HTML/CSS/JS while the live voice agent needs an NVIDIA GPU (~4.5 GB VRAM for Faster-Whisper + Meta MMS-1B + Coqui VITS), split deployment into two clean layers:

| Layer | Source Folder | Hosting | Cost | Uptime |
|---|---|---|---|---|
| **1. Commercial Product Site** | `site/` | Cloudflare Pages or Vercel | **$0 / month** | 24/7 global HTTPS |
| **2. Live Voice Agent Demo** | `code/daddycode/` (main) or `code/demo/` (agri) | **Option A:** Your RTX Laptop + Cloudflare Tunnel<br>**Option B:** Cloud GPU VM + Docker Compose | **$0** (Option A)<br>~$0.20–$0.50/hr on-demand GPU (Option B) | On-demand for demos (A) or 24/7 (B) |

---

## Part 1: Deploy the Commercial Product Site (`site/`) — 2 Minutes

### Option 1A: Cloudflare Pages (Recommended)

1. Authenticate Wrangler with your **RTX / Punyansh** Cloudflare account:
   ```bash
   npx wrangler login
   npx wrangler whoami
   ```
   Confirm the email/account belongs to **RTX** or **Punyansh** before continuing.

2. Deploy `site/` directly using the bundled config (`deploy/site-hosting/wrangler.toml`):
   ```bash
   npx wrangler pages deploy site --project-name swarrelay-site
   ```
   Cloudflare prints a live HTTPS URL (`https://swarrelay-site.pages.dev`).

3. Optional custom domain: In Cloudflare Dashboard (RTX/Punyansh account) -> **Workers & Pages -> swarrelay-site -> Custom domains**, attach your domain (e.g., `swarrelay.in`).

### Option 1B: Vercel CLI

1. Authenticate Vercel CLI with your **RTX / Punyansh** account:
   ```bash
   npx vercel login
   npx vercel whoami
   ```
2. Deploy `site/`:
   ```bash
   npx vercel --cwd site --prod --local-config ../deploy/site-hosting/vercel.json
   ```

### Option 1C: Helper Script (Interactive Account Check)

```bash
bash deploy/scripts/deploy-site.sh cloudflare   # or: vercel
```

### Finalizing the Website Before Public Launch

Before sending the public URL to prospects, update two placeholders in `site/index.html`:
1. **Demo form backend:** Replace `data-endpoint=""` and `action="mailto:demo@swarrelay.example"` in `#demo` with your real form endpoint (e.g., Formspree, Web3Forms, or a Cloudflare Worker under your RTX/Punyansh account) so submissions send directly without opening the visitor's mail client.
2. **Canonical URL:** Uncomment `<link rel="canonical" href="https://your-domain/">` in `<head>` once your custom domain is live.

---

## Part 2: Make the Live Voice Agent Presentable (`code/daddycode/`)

Browser microphone capture (`getUserMedia`) **requires HTTPS** on non-localhost devices, and an HTTPS page cannot open plain `ws://` WebSockets. Both deployment options below put a single **Caddy reverse proxy** (`deploy/proxy/Caddyfile`) in front of the 3 local services so everything runs over one HTTPS/WSS origin:

- `https://<demo-host>/` -> Streamlit UI (`:8501`, including `/_stcore/stream` WebSockets)
- `https://<demo-host>/tts/*` -> Streaming TTS microservice (`:8000`, including `/ws_audio/{session_id}`)
- `https://<demo-host>/stt/*` -> Multilingual STT + Local BGE-M3 Embedder (`:8001`, including `/ws/stt/{session_id}`)

### Option 2A: Zero-Cost Live Demo From Your RTX Laptop + Cloudflare Tunnel (Fastest for Presentations)

Use this when pitching live on Zoom, in a meeting room, or letting someone try the agent from their own phone without paying for cloud GPUs.

#### Prerequisites
- `code/daddycode/.streamlit/secrets.toml` populated with your `GEMINI_API_KEY`:
  ```toml
  GEMINI_API_KEY = "YOUR_GEMINI_API_KEY"
  LLM_MODEL = "gemini-3.5-flash-lite"
  UTILITY_MODEL = "gemini-3.5-flash-lite"
  APP_MODE = "public"
  ```
- [`cloudflared`](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/downloads/) installed (`sudo pacman -S cloudflared` on Arch/CachyOS, or `winget install Cloudflare.cloudflared` on Windows).
- Optional: `caddy` installed (`sudo pacman -S caddy` / `winget install CaddyServer.Caddy`) if exposing all three ports under a single domain.

#### Linux Launch (Conda env `minor`)

1. Start all 3 services + quick HTTPS tunnel in one command:
   ```bash
   bash deploy/scripts/start-demo-linux.sh
   ```
   Wait for all three health checks to report `OK`:
   - TTS: `http://127.0.0.1:8000/health`
   - STT: `http://127.0.0.1:8001/health`
   - UI: `http://127.0.0.1:8501/_stcore/health`

2. Expose via **Quick Tunnel** (instant random `https://*.trycloudflare.com` URL — zero Cloudflare login required):
   ```bash
   # If Caddy is running on :8080 (recommended):
   cloudflared tunnel --url http://127.0.0.1:8080

   # Or directly to Streamlit UI if presenting locally on the same machine:
   cloudflared tunnel --url http://127.0.0.1:8501
   ```

3. For a **permanent custom demo URL** (e.g., `demo.yourdomain.com`) under your **RTX / Punyansh** Cloudflare account:
   ```bash
   cloudflared tunnel login
   cloudflared tunnel create swarrelay-demo
   cloudflared tunnel route dns swarrelay-demo demo.yourdomain.com
   cp deploy/cloudflared/config.example.yml ~/.cloudflared/config.yml
   # Edit tunnel UUID and hostname in ~/.cloudflared/config.yml, then run:
   cloudflared tunnel run swarrelay-demo
   ```

#### Windows Launch (Conda envs `minor1` + `uajy-rag`)

Run the bundled PowerShell launcher:
```powershell
powershell -ExecutionPolicy Bypass -File deploy/scripts/start-demo-windows.ps1
```
Then open a fourth terminal and run:
```powershell
cloudflared tunnel --url http://127.0.0.1:8501
```
*(Bonus on Windows: You also get native ~78 ms Windows SAPI English TTS and the Bluetooth Phone Bridge in `code/daddycode/phone_bridge/PHONE_BRIDGE_RUNBOOK.md` so prospects can dial a real mobile number!)*

---

### Option 2B: Always-On Cloud GPU Server (Docker Compose)

Use this when you want a persistent 24/7 demo link without keeping your laptop running.

#### Recommended Cloud GPU Specs
- **GPU:** 1x NVIDIA L4 (24 GB), T4 (16 GB), RTX 4000 / 3090 / 4060 (minimum 8 GB VRAM recommended for cloud headroom).
- **RAM:** 16 GB minimum (32 GB recommended for BGE-M3 + Coqui VITS + FAISS).
- **Disk:** 35 GB NVMe (CUDA base images + Hugging Face Whisper/MMS/BGE-M3 + Coqui VITS `.pth` weights).
- **Providers:** RunPod Pod (Ubuntu + Docker + NVIDIA driver preinstalled), Vast.ai, AWS `g4dn.xlarge`, or an on-prem campus GPU server.

#### Step-by-Step Cloud Deployment

1. On the GPU host, clone the repository (using **Punyansh** GitHub credentials) and pull Git LFS weights:
   ```bash
   git clone https://github.com/Punyansh26/minorprojectsem5.git
   cd minorprojectsem5
   git lfs pull
   ```
   Verify `code/daddycode/TTS/chattisgarhi-tts-models/Female/best_model.pth` is ~950 MB (not a 130-byte LFS pointer).

2. Configure secrets:
   ```bash
   cp deploy/docker/.env.example deploy/docker/.env
   # Edit deploy/docker/.env and set GEMINI_API_KEY and DOMAIN
   ```

3. Build and launch the 4 containers (`stt`, `tts`, `app`, `caddy`):
   ```bash
   cd deploy/docker
   docker compose -f docker-compose.gpu.yml --env-file .env up -d --build
   ```

4. Watch startup logs until models finish preloading (~60–90 s on first boot as Whisper/MMS/BGE-M3 download into the persistent `hf_cache` volume):
   ```bash
   docker compose -f docker-compose.gpu.yml logs -f stt tts app
   ```

5. Verify health:
   ```bash
   curl http://127.0.0.1:8001/health
   curl http://127.0.0.1:8000/health
   curl http://127.0.0.1:8501/_stcore/health
   ```

6. Point your DNS A-record (`demo.yourdomain.com`) to the VM's public IP (Caddy auto-provisions Let's Encrypt TLS on ports 80/443), or attach a Cloudflare Tunnel container (`cloudflared`) if ports 80/443 are firewalled.

#### Linux Portability Note (English TTS)
- **Chhattisgarhi & Hindi:** Run natively on Linux CUDA via Coqui VITS GPU (`TTS/tts_server.py`).
- **English:** On Windows hosts, `tts_server.py` uses Windows SAPI (~78 ms). On Linux/Docker hosts, `tts_server.py` catches the missing `win32com` driver cleanly and automatically delegates English sentences to the browser's Web Speech API (`chunk_meta` without WAV bytes). For server-side Linux English audio over telephony/SIP, swap `synthesize_english_sapi` to Piper or Kokoro TTS.

---

### Option 2C: Running Demo 1 (`code/demo/` — Kisan Saathi Agri-Commerce)

To showcase a second commercial vertical (voice-to-voice commerce with 12 FastMCP tools, deterministic seed calculations, and KVK chemical safety refusals):

```bash
conda activate minor
cd code/demo
# Ensure GROQ_API_KEY is set in code/demo/.env
python -m streamlit run app.py --server.address 127.0.0.1 --server.port 8502 --server.headless true
```
Expose it with `cloudflared tunnel --url http://127.0.0.1:8502`.

---

## Troubleshooting Quick Reference

| Symptom | Cause | Fix |
|---|---|---|
| Browser says microphone blocked | Page opened over plain `http://` on a remote device | Always share the `https://` Cloudflare Tunnel or Caddy URL |
| Audio playback silent on remote browser | Browser tried connecting to `ws://127.0.0.1:8000` | Route `/tts/*` through `deploy/proxy/Caddyfile` over the same HTTPS origin |
| `STT` fails with Hugging Face offline error on a fresh VM | `STT_LOCAL_FILES_ONLY=true` default in `code/daddycode/STT/stt-service/src/config.py` | Set `STT_LOCAL_FILES_ONLY=false`, `STT_MMS_LOCAL_FILES_ONLY=false`, `STT_EMBED_LOCAL_FILES_ONLY=false` on first boot (already set in `deploy/docker/.env.example`) |
| `best_model.pth` load error (`invalid load key, 'v'`) | Git LFS weights were not pulled | Run `git lfs pull` inside the repo |
| CUDA Out of Memory on 6 GB GPU | Another app or duplicate server holding VRAM | Keep `STT_EMBED_DEVICE=cpu` and `STT_EMBED_CPU_INT8=true`, and run only one STT + TTS instance |
