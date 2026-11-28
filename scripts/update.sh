#!/usr/bin/env bash
# Refreshes the papirus-src flake input, which is pinned to the tip of
# upstream's default branch (`master`). That is the only thing that needs
# bumping: the package version comes from the input's shortRev.
# DRY_RUN=1 ./scripts/update.sh   -> only report what would change
set -euo pipefail
cd "$(dirname "$0")/.."

current=$(jq -r '.nodes."papirus-src".locked.rev' flake.lock)
latest=$(git ls-remote https://github.com/PapirusDevelopmentTeam/papirus-icon-theme.git refs/heads/master | cut -f1)

echo "[papirus-git] current=$current latest=$latest"

if [[ -n ${DRY_RUN:-} ]]; then
  [[ -n $latest && $latest != "$current" ]] && echo "[papirus-git] $current -> $latest"
  exit 0
fi

if [[ -z $latest || $latest == "$current" ]]; then
  echo "[papirus-git] up to date"
else
  echo "[papirus-git] $current -> $latest"
  nix flake update papirus-src
fi

if [[ -n ${CI:-} ]]; then
  git add flake.lock
  if git diff --cached --quiet; then
    echo "[papirus-git] nothing to commit"
    exit 0
  fi
  git -c user.name="github-actions[bot]" \
      -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
      commit -m "papirus-git: update main snapshot"
fi
