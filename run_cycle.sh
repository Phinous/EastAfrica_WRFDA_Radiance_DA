#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

source ./scripts/setup_env.sh

echo "========================================"
echo "East Africa WRFDA Cycling System"
echo "========================================"

./scripts/cycle_00.sh
./scripts/cycle_06.sh
./scripts/cycle_12.sh
./scripts/cycle_18.sh

echo "All assimilation cycles completed."
