#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

source ./setup_env.sh

echo "========================================"
echo "East Africa WRFDA Cycling System"
echo "========================================"

./cycle_00.sh
./cycle_06.sh
./cycle_12.sh
./cycle_18.sh

echo "All assimilation cycles completed."
