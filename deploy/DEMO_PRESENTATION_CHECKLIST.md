# Live Demo Presentation Checklist

Run through this 10-minute checklist before presenting **SwarRelay** and the live voice agent to clients, investors, or faculty.

## 1. Pre-Flight System Checks (T-10 Minutes)

1. **Free GPU VRAM:** Close browser tabs with heavy WebGL, local Ollama models, or games. Confirm at least 5.0 GB free VRAM (`nvidia-smi`).
2. **Start services:**
   - Linux: `bash deploy/scripts/start-demo-linux.sh`
   - Windows: `powershell -ExecutionPolicy Bypass -File deploy/scripts/start-demo-windows.ps1`
3. **Verify health endpoints:**
   - `curl http://127.0.0.1:8000/health` -> `"status": "ready"`
   - `curl http://127.0.0.1:8001/health` -> `"status": "ok"`
   - `curl http://127.0.0.1:8501/_stcore/health` -> `ok`
4. **Warm up one query:** Ask one question in Hindi or Chhattisgarhi so Whisper, Meta MMS, BGE-M3, and Coqui VITS are warm in memory before the audience watches.
5. **Start HTTPS tunnel (if audience tries on their phones):**
   - `cloudflared tunnel --url http://127.0.0.1:8080` (with Caddy) or `http://127.0.0.1:8501`
   - Test opening the link on your own phone over mobile data and verify microphone prompt appears.

## 2. Suggested 5-Minute Live Demo Script

1. **Show the Commercial Site (`site/`):** Walk through the live SwarRelay landing page (`https://swarrelay-site.pages.dev` or your custom domain) to anchor the value proposition (2.06 s TTFA, 34 ms FAQ hit, 95.5% trilingual accuracy, 4.5 GB VRAM).
2. **Turn 1 — Vernacular Instant Speed (Chhattisgarhi or Hindi):**
   - Ask: *"बीटेक सीएसई के फीस कतेक हे?"* or *"हॉस्टल और मेस की फीस कितनी है?"*
   - Point out: Devanagari spoken numbers (*पंद्रह हज़ार रुपये*, *पच्चीस हज़ार रुपये*), exact UI page citation (`Page 15`), and citation stripped from speech.
3. **Turn 2 — Multi-Turn Coreference Memory (Follow-up without repeating context):**
   - Ask: *"ओमा कतेक सीट आरक्षित हे?"* or *"Branch change ke liye kitna CPI chahiye?"*
   - Point out: Follow-up resolves naturally without repeating greetings.
4. **Turn 3 — Zero-Hallucination Safety Guard (Out-of-Scope Test):**
   - Ask: *"Does the institute offer MBBS or law admissions?"*
   - Point out: Polite spoken refusal in ~800 ms, zero invented facts, escalation ticket logged.
5. **Turn 4 — Live Barge-In (Optional on Phone Bridge / Hands-Free Call):**
   - Interrupt the assistant mid-sentence to show playback stopping immediately.
6. **Bonus — Second Vertical (`code/demo/` Kisan Saathi):**
   - Show that the same speech stack drives structured tool execution (12 FastMCP tools, seed calculator, hard KVK refusal on pesticide dosage).

## 3. Zero-Failure Backup Plan (If Venue Wi-Fi or Mic Fails)

Keep these files from `Presentation/` pre-opened in a local media player tab:
- Final deck: `Presentation/IIITNR_Minor_Project_Progress_PPT.pptx`
- Recorded live phone calls:
  - `Presentation/Call Harsh Dadsena IIITNR 🐧_261213_235338.m4a`
  - `Presentation/Call Harsh Dadsena IIITNR 🐧_261213_235912.m4a`
  - `Presentation/Call Harsh Dadsena IIITNR 🐧_261214_001539.m4a`
- Recorded demo videos:
  - `Presentation/demo1and2.mp4`
  - `Presentation/My movie 1.mp4`
