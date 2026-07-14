# East Africa WRFDA Radiance Data Assimilation System

## Overview
3D-VAR data assimilation system for FengYun satellite radiance data over East Africa.

## Workflow
1. WPS preprocessing (geogrid, ungrib, metgrid)
2. WRF real.exe (initial/boundary conditions)
3. 3D-VAR assimilation (GTS + FengYun MWTS/MWHS + AMSU-A)
4. WRF forecast (6h, 12h, 72h cycles)
5. Diagnostics and verification

## Scripts
- `scripts/run_cycle.sh` - Main cycling script
- `rad_diags.sh` - Radiance diagnostics (NCL)
- `diag_obs.py` - Observation diagnostics (Python)
- `Met.sh` - Model verification with MET

## Configuration
Edit `config/paths.conf` to set your system paths.
