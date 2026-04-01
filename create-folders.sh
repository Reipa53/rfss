#!/bin/bash

# Base directories
STACK_ROOT="/opt/stacks/config"
MEDIA_ROOT="/media"

# List of folders to create
folders=(
  "$STACK_ROOT/plex"
  "$STACK_ROOT/jellyfin"
  "$STACK_ROOT/vaultwarden"
  "$STACK_ROOT/filebrowser"
  "$STACK_ROOT/tailscale"
  "$STACK_ROOT/immich/postgres"
  "$STACK_ROOT/immich/model-cache"
  "$MEDIA_ROOT/tv"
  "$MEDIA_ROOT/movies"
  "$MEDIA_ROOT/music"
  "$MEDIA_ROOT/photos"
)

echo "--- Initializing Server Directory Structure ---"
for folder in "${folders[@]}"; do
  if [ ! -d "$folder" ]; then
    mkdir -p "$folder"
    echo "Created: $folder"
  fi
done

# Set permissions so UID 1000 (standard Ubuntu user) can write to them
chown -R 1000:1000 /opt/stacks /media
chmod -R 775 /opt/stacks /media

echo "--- Structure Ready ---"