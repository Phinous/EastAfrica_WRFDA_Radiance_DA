#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source ${SCRIPT_DIR}/../config/paths.conf

export BUILD_DIR=${WRFDA_DIR}/var/build
