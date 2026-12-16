#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname "${BASH_SOURCE[0]}")"
source ./Sage-Environment.sh
exec jupyter notebook --no-browser --ip=127.0.0.1 --port="${1:-8890}"
