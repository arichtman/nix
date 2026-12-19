#!/usr/bin/env bash
# Requirements
# git clone via HTTPS (or other public/unauthenticated method)
# Ensure caddy user owns the directory and files

# Required for Nix v3 CLI use, covers cases where Nix CLI config is not active
export NIX_CONFIG="experimental-features = nix-command flakes"
cd /var/lib/caddy/www.richtman.au
echo "In $(pwd)"
echo "Starting git fetch"
git fetch --all
echo "Git fetched"
echo "Resetting to remote main"
git reset --hard origin/main
echo "Ensuring submodules"
git submodule update --init --recursive
echo "Submodules initialized"
echo "Entering shell and building..."
nix develop --command zola build --force --output-dir ../www
echo "Completed!"
