#!/bin/bash

set -euo pipefail

# Update/Install Core Keeper Dedicated Server (App ID: 1963720)
if [[ "${FORCE_STEAMCMD_UPDATE:-0}" == "1" || ! -x /home/steam/core-keeper-server/CoreKeeperServer ]]; then
    timeout "${STEAMCMD_TIMEOUT_SECONDS:-900}" /home/steam/steamcmd/steamcmd.sh \
        +force_install_dir /home/steam/core-keeper-server \
        +login anonymous \
        +app_update 1963720 validate \
        +quit || true
else
    echo "Skipping SteamCMD update because CoreKeeperServer already exists. Set FORCE_STEAMCMD_UPDATE=1 to force update."
fi

# Start the server using xvfb-run to simulate a display
# -batchmode and -nographics are required for headless operation
cd /home/steam/core-keeper-server
export LD_LIBRARY_PATH="${LD_LIBRARY_PATH:-}:/home/steam/core-keeper-server/linux64/"
export DISPLAY=:99

rm -f /tmp/.X99-lock

Xvfb :99 -screen 0 1x1x24 -nolisten tcp &

exec /home/steam/core-keeper-server/CoreKeeperServer -batchmode -logfile -
