# KLAY SERVER — Windows 11 setup

This repository now includes a lightweight local status dashboard for two independent services:
- KLAY AI: Ollama + Open WebUI (installed separately).
- Friday: this repository's existing Rust/Axum + SQLite backend.

## Important compatibility note

The Friday backend README documents a KLAY-specific custom TCP framing protocol. It is **not verified as compatible with the original Friday the 13th PS4/PS5 clients**. A healthy HTTP endpoint or open TCP port does not prove console compatibility. Do not advertise it as a working console replacement.

## 1. Install prerequisites

1. Install Ollama: https://ollama.com/download/windows
2. In PowerShell run: `ollama pull qwen2.5:3b`
3. Install Rust using https://rustup.rs and reopen PowerShell.
4. Install Tailscale on the laptop and each personal device: https://tailscale.com/download
5. For the chat UI, install Python 3.12 and run:
   ```powershell
   $env:DATA_DIR="C:\KLAY-SERVER\open-webui"
   uvx --python 3.12 open-webui@latest serve
   ```
   Keep Open WebUI bound to localhost unless you deliberately configure a private authenticated access path.

## 2. Start Friday backend

From this repository's local folder, run:
```powershell
.\scripts\start-klay-services.ps1
```
The script starts the Friday backend on HTTP 8080 and its custom TCP listener on 9000. SQLite is stored under `C:\KLAY-SERVER\data\f13.db`. Do not use an ephemeral folder for persistent game data.

## 3. Open dashboard

Open `control-panel\index.html` in a browser. It checks:
- Ollama `/api/tags` on port 11434.
- Friday `/health` on port 8080.

The browser may block requests if the dashboard is opened from a file URL due to CORS. If so, serve the static folder locally (for example with Python: `py -m http.server 4173 --directory control-panel`) and configure the Friday backend's allowed origin accordingly. The backend currently allows the single `PUBLIC_URL` origin; do not broaden CORS to arbitrary origins.

## 4. Remote access

Use Tailscale to place your own laptop and phone in the same private tailnet. Do not expose ports 8080, 9000, 11434, or 8080 (Open WebUI default) using router port forwarding. Before making a service reachable remotely, add authentication and verify firewall rules. For game clients, Tailscale access is not a substitute for the game's required public network topology.

## 5. Verification

- `ollama --version`
- `ollama list`
- `Invoke-RestMethod http://127.0.0.1:8080/health`
- `Test-NetConnection 127.0.0.1 -Port 9000`

A successful health response verifies only that the custom backend and database are responding. It does not verify PSN authentication, original-game protocol compatibility, or console matchmaking.
