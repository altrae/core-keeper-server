# Use a base image with SteamCMD pre-installed
FROM cm2network/steamcmd:root

# Install dependencies required by Core Keeper (xvfb for headless display)
RUN apt-get update && apt-get install -y --no-install-recommends \
    xvfb \
    xauth \
    libxi6 \
    libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*

# Set up the working directory
WORKDIR /home/steam/core-keeper-server

# Copy the startup script
COPY entrypoint.sh /home/steam/entrypoint.sh
RUN chmod +x /home/steam/entrypoint.sh && chown steam:steam /home/steam/entrypoint.sh

# Switch to the non-root steam user
USER steam

# Ensure graceful shutdown for the dedicated server
STOPSIGNAL SIGINT

# Expose the default game port (UDP)
EXPOSE 27015/udp

# Run the entrypoint script
ENTRYPOINT ["/home/steam/entrypoint.sh"]
