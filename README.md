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

- `Dockerfile` – SteamCMD base image and dependencies
- `entrypoint.sh` – updates server and starts Core Keeper headless
- `docker-compose.yml` – service definition with port/bind-mount mappings
- `.env.example` – configurable values with defaults

## Environment Variables

- `CK_CONTAINER_NAME` (default: `core-keeper`)
- `CK_GAME_PORT` (default: `27015`)
- `CK_SERVER_PATH` (default: `./ck_server`)
- `CK_CONFIG_PATH` (default: `./ck_config`)
- `FORCE_STEAMCMD_UPDATE` (default: `0`, set `1` to force SteamCMD update on next start)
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
   docker compose logs --tail 120 core-keeper | Select-String -Pattern 'Started session with info|Listening on SteamID|GameInfo path|GameID'
   ```

2. In Core Keeper client, use **Join Game** and enter the session code shown after:

   `Started session with info:`

## Notes

- Ensure UDP port `27015` is allowed through firewall/router if hosting publicly.
- First startup may take longer while SteamCMD downloads/validates server files.
