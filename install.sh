#!/usr/bin/env bash
#
# Pinecone installer.
#
# Downloads the published container image from the GitHub Container Registry
# and runs it on this server. Safe to re-run: re-running pulls the latest
# image and recreates the container (i.e. this script is also the updater).
#
# Usage (paste into a fresh server shell, e.g. a DigitalOcean droplet):
#
#   TLS_DOMAIN=app.example.com \
#     bash <(curl -fsSL https://raw.githubusercontent.com/jensljungblad/pinecone/main/install.sh)
#
# Or download and run interactively (you'll be prompted for anything missing):
#
#   curl -fsSL https://raw.githubusercontent.com/jensljungblad/pinecone/main/install.sh -o install.sh
#   bash install.sh
#
# Configuration (environment variables, all optional):
#
#   TLS_DOMAIN        Domain to serve over HTTPS. If set, Thruster gets a free
#                     Let's Encrypt certificate automatically and redirects
#                     HTTP -> HTTPS. If unset, the app is served over plain HTTP.
#   SECRET_KEY_BASE   Rails secret. Generated automatically on first install and
#                     persisted in /etc/pinecone/secret_key_base, then reused on
#                     every subsequent run. Set this only to supply your own.
#   IMAGE             Image to run. Default: ghcr.io/jensljungblad/pinecone:latest
#   CONTAINER_NAME    Container name.  Default: pinecone
#   VOLUME_NAME       Persistent volume name. Default: pinecone_storage
#   STATE_DIR         Where host-side config is kept. Default: /etc/pinecone

set -euo pipefail

IMAGE="${IMAGE:-ghcr.io/jensljungblad/pinecone:latest}"
CONTAINER_NAME="${CONTAINER_NAME:-pinecone}"
VOLUME_NAME="${VOLUME_NAME:-pinecone_storage}"
STATE_DIR="${STATE_DIR:-/etc/pinecone}"
SECRET_FILE="$STATE_DIR/secret_key_base"

log()  { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m==>\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mError:\033[0m %s\n' "$*" >&2; exit 1; }

# Run a command as root when we aren't already.
SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  command -v sudo > /dev/null 2>&1 || die "Run as root or install sudo."
  SUDO="sudo"
fi

install_docker() {
  if command -v docker > /dev/null 2>&1; then
    return
  fi
  log "Docker not found, installing via https://get.docker.com ..."
  curl -fsSL https://get.docker.com | $SUDO sh
  command -v docker > /dev/null 2>&1 || die "Docker installation failed."
}

# Read SECRET_KEY_BASE from the environment, or from the persisted file, or
# generate and persist a fresh one. Persisting keeps sessions and signed
# cookies valid across restarts and image updates.
resolve_secret_key_base() {
  if [ -n "${SECRET_KEY_BASE:-}" ]; then
    return
  fi
  if $SUDO test -s "$SECRET_FILE"; then
    SECRET_KEY_BASE="$($SUDO cat "$SECRET_FILE")"
    return
  fi
  log "Generating a new SECRET_KEY_BASE and saving it to $SECRET_FILE ..."
  SECRET_KEY_BASE="$(openssl rand -hex 64)"
  $SUDO mkdir -p "$STATE_DIR"
  printf '%s\n' "$SECRET_KEY_BASE" | $SUDO tee "$SECRET_FILE" > /dev/null
  $SUDO chmod 600 "$SECRET_FILE"
}

main() {
  TLS_DOMAIN="${TLS_DOMAIN:-}"
  if [ -z "$TLS_DOMAIN" ] && [ -e /dev/tty ]; then
    read -r -p "Domain for HTTPS (leave blank for plain HTTP): " TLS_DOMAIN < /dev/tty
  fi

  install_docker
  resolve_secret_key_base

  log "Ensuring persistent volume '$VOLUME_NAME' exists ..."
  $SUDO docker volume inspect "$VOLUME_NAME" > /dev/null 2>&1 || $SUDO docker volume create "$VOLUME_NAME" > /dev/null

  log "Pulling $IMAGE ..."
  $SUDO docker pull "$IMAGE"

  if $SUDO docker container inspect "$CONTAINER_NAME" > /dev/null 2>&1; then
    log "Removing existing container '$CONTAINER_NAME' ..."
    $SUDO docker rm -f "$CONTAINER_NAME" > /dev/null
  fi

  local args=(
    run -d
    --name "$CONTAINER_NAME"
    --restart unless-stopped
    -v "$VOLUME_NAME:/rails/storage"
    -e "SECRET_KEY_BASE=$SECRET_KEY_BASE"
    -p 80:80
  )

  if [ -n "$TLS_DOMAIN" ]; then
    log "Configuring automatic HTTPS for '$TLS_DOMAIN' (Let's Encrypt via Thruster) ..."
    args+=(-e "TLS_DOMAIN=$TLS_DOMAIN" -p 443:443)
  else
    warn "No TLS_DOMAIN set — serving plain HTTP on port 80."
  fi

  args+=("$IMAGE")

  log "Starting container ..."
  $SUDO docker "${args[@]}" > /dev/null

  log "Done. Pinecone is running as container '$CONTAINER_NAME'."
  if [ -n "$TLS_DOMAIN" ]; then
    log "Point an A record for '$TLS_DOMAIN' at this server, then visit https://$TLS_DOMAIN"
    log "(The first HTTPS request provisions the certificate and may take a few seconds.)"
  else
    log "Visit http://<this-server-ip>"
  fi
  log "Logs:    docker logs -f $CONTAINER_NAME"
  log "Console: docker exec -it $CONTAINER_NAME bin/rails console"
}

main "$@"
