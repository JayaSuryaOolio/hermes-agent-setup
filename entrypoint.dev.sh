#!/bin/bash
# Dev container entrypoint
# - Symlinks CLI credentials to the persistent /root/shared volume
# Nix is baked into the image; /nix is a named Docker volume seeded from the image layer.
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

# ── direnv: allow .envrc files automatically in /root/shared ────────────────
# (user still needs to run `direnv allow` per project directory)

exec "$@"
