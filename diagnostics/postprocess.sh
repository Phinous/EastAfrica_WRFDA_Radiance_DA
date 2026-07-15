#!/bin/bash

set -e

echo "====================================="
echo "East Africa NWP Diagnostics"
echo "====================================="


echo "Generating ERA5 rainfall verification..."

cd rainfall

if [ -f era5_rainfall.ncl ]; then
    ncl era5_rainfall.ncl
else
    echo "ERA5 rainfall diagnostic script not found"
fi


echo "Diagnostics completed."
