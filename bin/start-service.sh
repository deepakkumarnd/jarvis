#!/bin/bash
# Starts Jarvis in production with Docker Compose (see compose.yaml). Run by launchd from
# ~/Library/LaunchAgents/com.deepsnapster.jarvis.plist (RunAtLoad + KeepAlive).
#
# Waits for Docker Desktop (launching it if needed), starts the containers, then stays in the
# foreground streaming their logs to launchd's log files. If the containers stop, this script
# exits and launchd starts it again; when launchd stops the service, the containers are stopped.
#
# Ports come from .env in the repo root (see .env.example); Compose runs through bin/compose,
# which derives the backend ports from them.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# launchd provides a minimal PATH; Docker Desktop's CLI, compose plugin and credential helpers
# live in ~/.docker/bin
export PATH="$HOME/.docker/bin:/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export DOCKER="$HOME/.docker/bin/docker"   # also used by bin/compose
DOCKER_WAIT_SECONDS=180

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') [jarvis] $*"; }

if [[ ! -f "$ROOT/.env" ]]; then
  log "Missing $ROOT/.env; create it with: cp .env.example .env"
  exit 1
fi
set -a
# shellcheck source=/dev/null
source "$ROOT/.env"
set +a

if [[ ! -x "$DOCKER" ]]; then
  log "Docker CLI not found at $DOCKER. Is Docker Desktop installed?"
  exit 1
fi

if ! "$DOCKER" info >/dev/null 2>&1; then
  log "Docker isn't running; starting Docker Desktop"
  open -ga Docker
  waited=0
  until "$DOCKER" info >/dev/null 2>&1; do
    if (( waited >= DOCKER_WAIT_SECONDS )); then
      log "Docker didn't start within ${DOCKER_WAIT_SECONDS}s; exiting so launchd retries"
      exit 1
    fi
    sleep 5
    waited=$((waited + 5))
  done
  log "Docker is ready after ${waited}s"
fi

log "Starting containers"
# Builds the images only when they don't exist yet; run `docker compose up -d --build` after code changes
if ! "$ROOT/bin/compose" up -d; then
  log "docker compose up failed; exiting so launchd retries"
  exit 1
fi
log "Running: app https://jarvis.local:${DOCKER_JARVIS_PORT}, backend https://${JARVIS_API_HOST:-api.jarvis.local}:${DOCKER_JARVIS_PORT}"

stop() {
  log "Stopping containers"
  "$ROOT/bin/compose" stop
  exit 0
}
trap stop TERM INT

# Stream logs in the background so the TERM trap runs as soon as launchd sends it.
# `logs -f` returns once the containers stop; the script then exits and launchd restarts it.
"$ROOT/bin/compose" logs -f --since 1s &
wait $!
log "Containers stopped; exiting so launchd restarts the service"
exit 1
