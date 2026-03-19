# Core Keeper Dedicated Server (Docker)

## Quick Start

1. Copy environment defaults:

   ```powershell
   Copy-Item .env.example .env
   ```

2. Build and start:

   ```powershell
   docker compose up -d --build
   ```

3. Follow logs:

   ```powershell
   docker compose logs -f
   ```

4. Stop:

   ```powershell
   docker compose down
   ```

5. Recreate the container after config changes:

   ```powershell
   docker compose up -d --build
   ```

6. Create bind-mount folders (first time only):

   ```powershell
   New-Item -ItemType Directory -Force -Path .\ck_server, .\ck_config | Out-Null
   ```

## Files

- `.env.example` – configurable values with defaults
- `Dockerfile` – SteamCMD base image and dependencies
- `docker-compose.yml` – service definition with port/bind-mount mappings
- `entrypoint.sh` – updates server and starts Core Keeper headless

## Environment Variables

- `CK_CONFIG_PATH` (default: `./ck_config`)
- `CK_CONTAINER_NAME` (default: `core-keeper`)
- `CK_GAME_PORT` (default: `27015`)
- `CK_SERVER_PATH` (default: `./ck_server`)
- `FORCE_STEAMCMD_UPDATE` (default: `0`, set `1` to run SteamCMD update with `validate`)
- `SKIP_STEAMCMD_UPDATE` (default: `0`, set `1` to skip SteamCMD update on container start)
- `STEAMCMD_MAX_ATTEMPTS` (default: `5`, retries SteamCMD update on transient failures)
- `STEAMCMD_TIMEOUT_SECONDS` (default: `900`)

## Use Existing Local World

1. Stop the server:

   ```powershell
   docker compose down
   ```

2. Copy your local Core Keeper save folder into bind-mounted config:

   ```powershell
   $src = "$env:USERPROFILE\AppData\LocalLow\Pugstorm\Core Keeper"
   $dst = ".\ck_config\Pugstorm"
   New-Item -ItemType Directory -Force -Path $dst | Out-Null
   Copy-Item $src $dst -Recurse -Force
   ```

3. Start server:

   ```powershell
   docker compose up -d --build
   ```

## Join Server

1. Get the session/join code:

   ```powershell
   docker compose logs --tail 500 core-keeper | Select-String -Pattern 'Started session with info|Listening on SteamID|GameInfo path|GameID|Game version|buildid'
   ```

2. In Core Keeper client, use **Join Game** and enter the session code shown after:

   `Started session with info:`

## Notes

- Container startup runs `app_update` by default to keep server version aligned with clients.
- Ensure UDP port `27015` is allowed through firewall/router if hosting publicly.
- First startup may take longer while SteamCMD downloads/validates server files.
- On fresh installs, SteamCMD update is retried automatically to recover from transient `Missing configuration` errors.
- Startup logs include `buildid` (from Steam app manifest) and server binary SHA-256 for quick mismatch troubleshooting.
