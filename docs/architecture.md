# WRFDA Radiance Data Assimilation Architecture

## System Overview
East Africa WRFDA system for FengYun satellite radiance data assimilation.

## Components

### 1. Weather Preprocessing System (WPS)
- geogrid.exe: Domain definition
- ungrib.exe: GFS data processing
- metgrid.exe: Meteorological fields

### 2. WRF Preprocessing
- real.exe: Initial and boundary conditions

### 3. 3D-VAR Data Assimilation
- Conventional data (GTS)
- FengYun MWTS/MWHS radiances
- AMSU-A radiances

### 4. WRF Forecast
- 6-hour cycling
- 72-hour forecasts

### 5. Diagnostics
- Radiance OMB/OMA analysis
- Verification with MET

## Data Flow
GFS → WPS → real.exe → 3D-VAR → WRF → Output
