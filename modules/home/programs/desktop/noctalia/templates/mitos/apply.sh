#!/usr/bin/env bash
set -euo pipefail

# Reload running Mitos instances. Match names exactly: SIGUSR1 kills processes that
# do not handle it. .ms-wrapped is the binary name under Nix's wrapProgram.
pkill -USR1 -x 'ms|\.ms-wrapped' || true
