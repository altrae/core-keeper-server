#!/bin/bash

set -euo pipefail

# Update/Install Core Keeper Dedicated Server (App ID: 1963720)
# Run app_update on each start to avoid client/server version drift.
if [[ "${SKIP_STEAMCMD_UPDATE:-0}" != "1" ]]; then
    app_update_args=("1963720")
    if [[ -n "${CK_BRANCH:-}" ]]; then
        app_update_args+=("-beta" "${CK_BRANCH}")
    fi

    if [[ "${FORCE_STEAMCMD_UPDATE:-0}" == "1" ]]; then
        app_update_args+=("validate")
    fi

    update_ok=0
    max_attempts="${STEAMCMD_MAX_ATTEMPTS:-5}"

    for attempt in $(seq 1 "${max_attempts}"); do
        echo "SteamCMD update attempt ${attempt}/${max_attempts}..."

        if timeout "${STEAMCMD_TIMEOUT_SECONDS:-900}" /home/steam/steamcmd/steamcmd.sh \
            +force_install_dir /home/steam/core-keeper-server \
            +login anonymous \
            +app_update "${app_update_args[@]}" \
            +quit; then
            update_ok=1
            break
        fi

        if [[ -x /home/steam/core-keeper-server/CoreKeeperServer ]]; then
            echo "SteamCMD update failed; starting with existing server binaries."
            break
        fi

        if [[ "${attempt}" -lt "${max_attempts}" ]]; then
            echo "SteamCMD update failed before server binaries were installed; retrying in 15 seconds."
            sleep 15
        fi
    done

    if [[ "${update_ok}" != "1" && ! -x /home/steam/core-keeper-server/CoreKeeperServer ]]; then
        echo "SteamCMD update failed and no CoreKeeperServer binary is present after ${max_attempts} attempts."
        exit 1
    fi
else
    echo "Skipping SteamCMD update because SKIP_STEAMCMD_UPDATE=1."
fi

# Start the server using xvfb-run to simulate a display
# -batchmode and -nographics are required for headless operation
cd /home/steam/core-keeper-server

export LD_LIBRARY_PATH="${LD_LIBRARY_PATH:-}:/home/steam/core-keeper-server/linux64/"
export DISPLAY=:99

manifest_path="/home/steam/core-keeper-server/steamapps/appmanifest_1963720.acf"
echo "=== SERVER VERSION CHECK ==="

if [[ -f "${manifest_path}" ]]; then
    build_id="$(sed -n 's/.*"buildid"[[:space:]]*"\([0-9]\+\)".*/\1/p' "${manifest_path}" | head -n 1)"
    target_build_id="$(sed -n 's/.*"TargetBuildID"[[:space:]]*"\([0-9]\+\)".*/\1/p' "${manifest_path}" | head -n 1)"

    if [[ -n "${build_id}" ]]; then
        echo "Core Keeper server buildid=${build_id} target=${target_build_id:-unknown}"
    else
        echo "Core Keeper server buildid=unknown (manifest present, key missing)"
    fi
else
    echo "Core Keeper server buildid=unknown (manifest missing)"
fi

if command -v sha256sum >/dev/null 2>&1 && [[ -x /home/steam/core-keeper-server/CoreKeeperServer ]]; then
    server_sha="$(sha256sum /home/steam/core-keeper-server/CoreKeeperServer | awk '{print $1}')"
    echo "CoreKeeperServer sha256=${server_sha}"
else
    echo "CoreKeeperServer sha256=unavailable"
fi

echo "=== END SERVER VERSION CHECK ==="
rm -f /tmp/.X99-lock
Xvfb :99 -screen 0 1x1x24 -nolisten tcp &
exec /home/steam/core-keeper-server/CoreKeeperServer -batchmode -logfile -
