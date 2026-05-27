#!/bin/bash
# Dev container entrypoint
# - Symlinks CLI credentials to the persistent /root/shared volume
# - Bootstraps Nix into the /nix volume on first run
set -e

# ── Credential symlinks ─────────────────────────────────────────────────────
mkdir -p /root/shared/.config/gh /root/shared/.atlassian

# Only create symlinks if the targets are not already symlinks pointing to the
# right place (avoids errors on repeated starts)
if [ ! -L /root/.config/gh ]; then
    mkdir -p /root/.config
    ln -sfn /root/shared/.config/gh /root/.config/gh
fi
if [ ! -L /root/.atlassian ]; then
    ln -sfn /root/shared/.atlassian /root/.atlassian
fi

# ── Nix bootstrap (runs once; store lives on the /nix Docker volume) ────────
if [ ! -f /nix/.nix-installed ]; then
    echo "[entrypoint] First run: installing Nix to persistent /nix volume..."
    # Install single-user Nix; --no-modify-profile because we source it below
    sh <(curl -fsSL https://nixos.org/nix/install) --no-daemon --no-modify-profile
    touch /nix/.nix-installed
    echo "[entrypoint] Nix installed successfully."
else
    echo "[entrypoint] Nix already installed on volume."
fi

# Source Nix environment
if [ -f /root/.nix-profile/etc/profile.d/nix.sh ]; then
    # shellcheck disable=SC1091
    . /root/.nix-profile/etc/profile.d/nix.sh
fi

# ── direnv: allow .envrc files automatically in /root/shared ────────────────
# (user still needs to run `direnv allow` per project directory)

exec "$@"
