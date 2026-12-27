# Launch the 3 SwarRelay / IIIT-NR voice-agent microservices on Windows (minor1 + uajy-rag)
# Usage: powershell -ExecutionPolicy Bypass -File deploy/scripts/start-demo-windows.ps1

param(
    [string]$Minor1Python = "C:\Users\ASUS\anaconda3\envs\minor1\python.exe",
    [string]$RagPython = "C:\Users\ASUS\anaconda3\envs\uajy-rag\python.exe"
)

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$AppRoot = Join-Path $RepoRoot "code\daddycode"

Write-Host "==> Launching TTS Server (:8000)..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location '$AppRoot\TTS'; & '$Minor1Python' -m uvicorn tts_server:app --host 127.0.0.1 --port 8000"

Write-Host "==> Launching STT + Local BGE-M3 Embedder (:8001)..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location '$AppRoot\STT\stt-service'; `$env:STT_EOS_SILENCE_MS='800'; `$env:STT_EOU_MIN_SILENCE_MS='450'; & '$Minor1Python' run.py"

Write-Host "==> Launching Streamlit Voice UI (:8501)..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location '$AppRoot'; & '$RagPython' -m streamlit run app/main_streamlit.py --server.address 127.0.0.1 --server.port 8501"

Write-Host ""
Write-Host "All 3 terminals launched." -ForegroundColor Green
Write-Host "  Local UI:   http://localhost:8501"
Write-Host "  TTS Health: http://127.0.0.1:8000/health"
Write-Host "  STT Health: http://127.0.0.1:8001/health"
Write-Host ""
Write-Host "To share live over HTTPS for presentations:"
Write-Host "  cloudflared tunnel --url http://127.0.0.1:8501"
