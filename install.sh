#!/usr/bin/env bash
# Signs in to your GitHub account, downloads your private installer from it, and starts it.
# This file is public and holds no secret. Read it before you run it.
set -euo pipefail

main() {
  local work token user repo dir="$HOME/axio-installer"

  [ "$(id -u)" -ne 0 ] || stop "Run as your own user, not root. It asks for sudo where it needs it."
  [ -r /dev/tty ] || stop "Run it in a terminal."
  . /etc/os-release
  [ "${ID:-}" = ubuntu ] || stop "Made for Ubuntu."
  python3 -c 'import sys; sys.exit(sys.version_info < (3, 12))' || stop "Needs Ubuntu 24.04 or newer."

  echo "Installing git and GitHub's own sign-in program..."
  sudo apt-get update -q >/dev/null
  sudo apt-get install -yq curl git gh python3-venv >/dev/null

  # The login stays in memory, and is gone when this script ends.
  work="$(mktemp -d /dev/shm/axio-start.XXXXXXXX)"
  trap "rm -rf '$work'" EXIT
  export GH_CONFIG_DIR="$work/gh"
  unset GH_TOKEN GITHUB_TOKEN
  echo
  echo "Open the page below on any device, your phone too, and type the code."
  GH_PROMPT_DISABLED=1 gh auth login --hostname github.com --git-protocol https --web \
    --insecure-storage --scopes read:packages </dev/tty

  user="$(gh api user --jq .login)"
  repo="${AXIO_REPO:-$user/PrivateSiteScript}"
  [[ "$repo" =~ ^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$ ]] || stop "AXIO_REPO must look like owner/name."
  [ "$(gh repo view "$repo" --json isPrivate --jq .isPrivate 2>/dev/null)" = true ] \
    || stop "$repo does not exist, is not yours to see, or is not private."

  if [ -d "$dir/.git" ]; then
    signed_git -C "$dir" pull --ff-only --quiet
  else
    [ ! -e "$dir" ] || stop "$dir already exists and is something else."
    signed_git clone --quiet --depth 1 "https://github.com/$repo.git" "$dir"
    touch "$dir/.from-start-script"
  fi
  echo "Using $repo at $(git -C "$dir" rev-parse --short HEAD)"

  bash "$dir/setup.sh"

  (umask 077; gh auth token --hostname github.com > "$work/token")
  rm -rf "$GH_CONFIG_DIR"
  AXIO_TOKEN_FILE="$work/token" "$HOME/.local/bin/axio" </dev/tty
}

signed_git() { git -c credential.helper= -c credential.helper='!gh auth git-credential' "$@"; }
stop() { echo "$*" >&2; exit 1; }

# Last line on purpose: a download cut short runs nothing.
main "$@"
