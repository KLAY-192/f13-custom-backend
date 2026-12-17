# Friday the 13th - KLAY Local Backend

A Rust/Axum + SQLite **local development backend**. It is designed to run on your Windows PC without Railway or another hosting provider.

## Important compatibility status

This repository currently implements KLAY's own HTTP API and custom TCP protocol. It is **not a verified replacement for the original Friday the 13th: The Game backend** and does not currently establish compatibility with unmodified PS4/PS5 game clients.

Not implemented or verified:
- PlayStation Network authentication or Sony identity verification.
- The original game's matchmaking, game sessions, or network protocol.
- A patch or configuration that makes the original console game connect to this service.
- Official PSN trophies or platform entitlements.

The `/api/v1/auth/psn` and `/api/v1/protocol` endpoints intentionally return HTTP 501. The local account endpoint is for KLAY development/testing only.

## Install on a chosen drive (Windows)

1. Download the repository ZIP and extract it.
2. Double-click `INSTALL-FRIDAY.bat`.
3. Choose a drive letter from the list (for example, `D`).
4. Accept the default folder (for example, `D:\\Friday`) or enter another full folder path.

The installer copies Friday's project files to the selected location, keeps the SQLite database under that installation's `data` folder, and starts the local backend there. It does not install anything into Windows system folders. To start it later, open the chosen folder and double-click `START-FRIDAY.bat`.

## Run on Windows 10/11

### Requirements
- Windows 10 or Windows 11, 64-bit.
- For the ready-to-run Windows package: no Rust installation is required.
- For building from source: Rust toolchain (includes Cargo), available at https://rustup.rs/

### One-click start (ready-to-run package)
1. Open the repository's **Actions** tab.
2. Open the latest successful **Rust CI** run.
3. Download the `Friday-Local-Windows` artifact.
4. Extract it to a normal folder, for example `C:\\Friday-Local`.
5. Double-click `START-FRIDAY.bat`.

The packaged ZIP contains the Windows executable and launcher. Keep the terminal window open while using the backend. Press `Ctrl+C` in that window to stop it.

### Build from source instead
Download the repository using **Code → Download ZIP**, extract it, install Rust, then double-click `START-FRIDAY.bat`. The first build downloads Rust dependencies and may take a few minutes.

### Start from PowerShell
Open PowerShell in the extracted repository folder and run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\run-local.ps1
```

## Local addresses

- HTTP API: `http://127.0.0.1:8080`
- Health check: `http://127.0.0.1:8080/health`
- Custom TCP listener: `127.0.0.1:9000`
- SQLite database: `data/f13.db`

The default listeners bind to `127.0.0.1` so the service is not exposed to your home network or the public internet. No port forwarding, Railway account, or public URL is required for local testing.

The launcher sets local environment variables for the current process. It does not modify your Windows system-wide environment.

## Local API smoke test

With the server running, open a second PowerShell window:

```powershell
Invoke-RestMethod http://127.0.0.1:8080/health
```

A healthy response should report `status: ok` and `database: connected`.

Create a KLAY test account:

```powershell
Invoke-RestMethod -Method Post -Uri http://127.0.0.1:8080/api/v1/login -ContentType "application/json" -Body '{"display_name":"LocalPlayer"}'
```

## Build and test manually

```powershell
cargo fmt --all -- --check
cargo check --all-targets
cargo test --all-targets
cargo build --release --bin ccl-server
```

The executable is created at `target\\release\\ccl-server.exe`.

## Data and backups

The local SQLite file is stored in `data/f13.db`. Back it up before replacing or deleting the extracted project folder. The `data` directory is ignored by Git and should not be uploaded to the repository.

## Network access from another device

The default is local-only. Do not change the listeners to `0.0.0.0` or open router ports unless you have a specific, secured LAN testing requirement. Local operation does not by itself make the original console game compatible with this custom protocol.
