from netCDF4 import Dataset
import os
import xarray as xr
import numpy as np
import pygrib as pg
from wrf import to_np, getvar, uvmet, latlon_coords, geo_bounds, get_cartopy, cartopy_xlim, cartopy_ylim,interplevel
from matplotlib import ticker
import cartopy.mpl.ticker as cticker
import matplotlib.pyplot as plt
import cartopy.crs as ccrs
import cartopy.feature as cfeature
import cartopy.io.shapereader as shpreader
from matplotlib.colors import ListedColormap, LinearSegmentedColormap
#-----------------------------------------------------------------------------------------------------------------------
#TIME
DATE = 2021091012
#READ
FORECAST_ROOT = f'/public20/ERA5/KONGY/Test_da_disk/{DATE}'
FORECAST_ROOT = f'/public20/ERA5/KONGY/test/DATY2'
FORECAST_PATH = os.path.join(FORECAST_ROOT,f'wrfvar_output')
FORECAST_FILE = Dataset(FORECAST_PATH,engine='netcdf4')
#PICTURE
DRAW_RANGE = [95,130,-15,30]
# #VAR
READ_VARS = ['QCLOUD','QICE','QRAIN','QSNOW','QGRAUP']
#ELSE
PROVINCE_OPTION = True
PROVINCE_FILE = '/public20/ERA5/KONGY/script/python/china-geospatial-data-GB2312/CN-border-La.dat'
ANA_INS_OPTION = True
ONLY_ANA_INS_OPTION = True
CONT_OPTION = True
FIG_ROW = 3
FIG_COLUMN = 2
XINTERVAL = 10
YINTERVAL = 5
# Colors=('#ffffff','#1e91f3','#08bee9','#31e1da','#59f8c9','#81ffb4','#a6f89d','#cfe184','#f6be68','#ff914c','#ff592d','#ff1c0e','f43a26')
cmap=plt.get_cmap('jet')
newcolors=cmap(np.linspace(0, 1, 256))
newcmap = ListedColormap(newcolors[57:225])
newcmap.set_under('white')
#-----------------------------------------------------------------------------------------------------------------------
#-----------------------------------------------------------------------------------------------------------------------
if ANA_INS_OPTION:
    BAK_ROOT = FORECAST_ROOT
    BAK_PATH = os.path.join(BAK_ROOT,f'fg')
    BAK_FILE = Dataset(BAK_PATH,engine='netcdf4')
#-----------------------------------------------------------------------------------------------------------------------
FORECAST_DATE = os.popen(f'/public20/ERA5/KONGY/advance_cymdh {DATE} +0h').read().replace("\n", "")
TIME = os.popen(f'/public20/ERA5/KONGY/advance_cymdh {DATE} +0h -w').read().replace("\n", "")
print(f'Forecast time : {TIME}')
names = locals()
RANGE_OPTION = True if ('DRAW_RANGE' in locals().keys()) else False
if PROVINCE_OPTION:
    with open(PROVINCE_FILE) as src:
        context = src.read()
        blocks = [cnt for cnt in context.split('>') if len(cnt) > 0]
        borders = [np.fromstring(block, dtype=float, sep=' ') for block in blocks]
def read_var(file,type,varin):
    print(f'Reading var : {varin}')
    if type == 'wrfout':
        #use wrf-python to read var
        varout = getvar(file, varin)
        if varin == 'TSK':
            varout = varout -273.15
    elif type == 'nc':
        varout = (file.variables[varin][:])
    elif type == 'grib':
        varsel = file.select(name=varin, typeOfLevel='isobaricInhPa')
        var_values = []
        var_levels = []
        for msg in varsel[::-1]:
            var_values.append(msg.values)
            var_levels.append(msg.level)
        lats, lons = msg.latlons()
        read_var = xr.DataArray(np.array(var_values), coords={'XLONG': lons[0, :], 'XLAT': lats[:, 0], 'P': var_levels},
                                dims=['P', 'XLAT', 'XLONG'])
        if varin == 'Temperature':
            read_var = read_var -273.15
        varout = read_var.where(read_var.P >= 50, drop=True)
    else:
        print('error')
    return varout
def transform_var(SVAR,TYPE):
    RVAR=[]
    for VARNAME in SVAR:
        if VARNAME=='RH':
            FORECASTNAME = 'rh'
        elif VARNAME=='U':
            FORECASTNAME = 'ua'
        elif VARNAME=='V':
            FORECASTNAME = 'va'
        elif VARNAME=='T':
            FORECASTNAME = 'tc'
        elif VARNAME=='P':
            FORECASTNAME = 'pressure'
        elif VARNAME=='HGT':
            FORECASTNAME = 'z'
        else:
            FORECASTNAME = VARNAME
        if TYPE == 'wrfout':
            RVAR.append(FORECASTNAME)
        #add other
    return RVAR
class SINGLE_VAR:
    def __init__(self, type, read):
        self.type = type
        self.read = read
        self.get = {}
ADD = []
if 'WSPD' in READ_VARS:
    WSPD_INDEX = READ_VARS.index('WSPD')
    READ_VARS.remove('WSPD')
    if ('U' not in  READ_VARS):
        READ_VARS.append('U')
        ADD.append('U')
    if ('V' not in  READ_VARS):
        READ_VARS.append('V')
        ADD.append('V')
READ_VARS.append('P')
ADD.append('P')
READ_VARS.append('HGT')
ADD.append('HGT')
FORECAST_READ_VARS = transform_var(READ_VARS,'wrfout')
if ANA_INS_OPTION:  
    BAK_READ_VARS = transform_var(READ_VARS,'wrfout')
if 'WSPD_INDEX' in locals().keys():
    READ_VARS.insert(WSPD_INDEX,'WSPD')
for NADD in ADD:
    READ_VARS.remove(NADD)
VAR = {
       'FORECAST'       :   SINGLE_VAR('wrfout',FORECAST_READ_VARS),
       }
if ANA_INS_OPTION:
    VAR = {
        'BAK'           :   SINGLE_VAR('wrfout',BAK_READ_VARS),
       'FORECAST'       :   SINGLE_VAR('wrfout',FORECAST_READ_VARS)
       }

for IVAR in VAR.keys():
    print(f'Reading Type : {IVAR}')
    for JVAR in range(len(VAR[IVAR].read)):
        VAR[IVAR].get[VAR[IVAR].read[JVAR]]=read_var(names[f'{IVAR}_FILE'],VAR[IVAR].type,VAR[IVAR].read[JVAR])
def SET_AX(ax):
    if RANGE_OPTION:
        ax.set_extent(DRAW_RANGE, crs=ccrs.PlateCarree())
        ax.set_xticks(np.arange(DRAW_RANGE[0], DRAW_RANGE[1]+1, XINTERVAL), crs=ccrs.PlateCarree())
        ax.set_yticks(np.arange(DRAW_RANGE[2], DRAW_RANGE[3]+1, YINTERVAL), crs=ccrs.PlateCarree())
    if PROVINCE_OPTION:
        for line in borders:
            ax.plot(line[0::2], line[1::2], '-', color='black', transform=ccrs.Geodetic())
    ax.xaxis.set_minor_locator(ticker.AutoMinorLocator(2))
    ax.yaxis.set_minor_locator(ticker.AutoMinorLocator(1))
    ax.tick_params(axis="x", direction="out", which="major", labelsize=60, length=20, width=10)
    ax.tick_params(axis="y", direction="out", which="major", labelsize=60, length=20, width=10)
    ax.tick_params(axis="x", direction="out", which="minor", length=12,width=7)
    ax.tick_params(axis="y", direction="out", which="minor", length=12,width=7)
    ax.add_feature(cfeature.LAKES, alpha=0.5, linewidth=1.5)
    ax.xaxis.set_major_formatter(cticker.LongitudeFormatter())
    ax.yaxis.set_major_formatter(cticker.LatitudeFormatter())
    plt.setp(ax.spines.values(), linewidth=6, edgecolor='black')
    return ax
# DRAW

ORDERS = ['(a)','(b)','(c)','(d)','(e)','(f)','(g)','(h)','(i)','(j)','(k)','(l)','(m)','(n)','(o)']
order = 0
UNIT = 'g/kg'
fig = plt.figure(figsize=(65,75))
if ANA_INS_OPTION:
    plt.suptitle(f'Moisture Tendencies Increment({UNIT})\n Time : {TIME}',fontweight ='bold',fontsize=90,x=0.5, y=0.94)
else:
    plt.suptitle(f'Moisture Tendencies ({UNIT})\n Time : {TIME}',fontweight ='bold',fontsize=90,x=0.5, y=0.94)
for NVAR in range(len(READ_VARS)):
    VARNAME = READ_VARS[NVAR]
    print(f'Draw var : {VARNAME}')
    CONTROL = 1
    if ANA_INS_OPTION: 
        BAKNAME = VARNAME
        LEVEL_INS = [-9,-7,-6,-5,-4,-2,0,2,4,5,6,7,9]
        LEVEL_INS=np.arange(-10, 10.1, 1)
    if VARNAME=='QCLOUD':
        CONTROL = 1E-1
        LEVEL=np.arange(0.1, 6.1, 0.3)
        PL = 600
        PLCONT = np.arange(4350, 4430, 10)
        CMAP = 'Reds'
        FORECASTNAME = VARNAME

    elif VARNAME=='QICE':
        CONTROL = 1E-2
        LEVEL=np.arange(0.1, 2.1, 0.1)
        PL = 250
        PLCONT = np.arange(10900, 11000, 10)
        CMAP = 'Reds'
        FORECASTNAME = VARNAME

    elif VARNAME=='QRAIN':
        CONTROL = 1E-1
        LEVEL=np.arange(0.1, 2.1, 0.1)
        PL = 700
        PLCONT = np.arange(3020, 3160, 20)
        CMAP = 'Reds'
        FORECASTNAME = VARNAME

    elif VARNAME=='QSNOW':
        CONTROL = 1E0
        LEVEL=np.arange(0.1, 2.1, 0.1)
        PL = 300
        PLCONT = np.arange(9660, 9730, 10)
        CMAP = 'Reds'
        FORECASTNAME = VARNAME

    elif VARNAME=='QGRAUP':
        CONTROL = 1E-2
        LEVEL=np.arange(0.1, 10.1, 0.5)
        PL = 550
        PLCONT = np.arange(5000, 5140, 20)
        CMAP = 'Reds'
        FORECASTNAME = VARNAME
    PLCONT = None
    if (not ONLY_ANA_INS_OPTION) or (not ANA_INS_OPTION):
        ax = fig.add_subplot(FIG_ROW, FIG_COLUMN, NVAR+1, projection=ccrs.PlateCarree())
        if ANA_INS_OPTION:
            ax = fig.add_subplot(FIG_ROW, FIG_COLUMN, 2*NVAR+1, projection=ccrs.PlateCarree())
        ax = SET_AX(ax)
        DRAW_VAR = interplevel(VAR['FORECAST'].get[FORECASTNAME],VAR['FORECAST'].get['pressure'], PL)
        ax.set_title(f'{ORDERS[NVAR]}{VARNAME} {PL}hPa', loc='left', fontsize=55)
        contourf = ax.contourf(DRAW_VAR['XLONG'], DRAW_VAR['XLAT'], DRAW_VAR/CONTROL*1000,cmap = newcmap,transform=ccrs.PlateCarree(),levels=LEVEL, extend="both")
        if CONTROL != 1:
            ax.set_title(f'{CONTROL:.1e}', loc='right', fontsize=55)
        cb=fig.colorbar(contourf, orientation='horizontal',pad = 0.09,shrink = 0.45)
        cb.ax.tick_params(labelsize=50)
    if ANA_INS_OPTION:
        CONTROL = CONTROL*1E-2
        if ONLY_ANA_INS_OPTION:
            ax = fig.add_subplot(FIG_ROW, FIG_COLUMN, NVAR+1, projection=ccrs.PlateCarree())
        else:
            ax = fig.add_subplot(FIG_ROW, FIG_COLUMN, 2*NVAR+2, projection=ccrs.PlateCarree())
        ax = SET_AX(ax)
        DRAW_VAR = interplevel(VAR['FORECAST'].get[FORECASTNAME],VAR['FORECAST'].get['pressure'], PL) - interplevel(VAR['BAK'].get[BAKNAME],VAR['BAK'].get['pressure'], PL) 
        ax.set_title(f'{ORDERS[NVAR]}{VARNAME} {PL}hPa', loc='left', fontsize=55)
        contour = ax.contour(DRAW_VAR['XLONG'], DRAW_VAR['XLAT'],interplevel(VAR['FORECAST'].get['z'],VAR['FORECAST'].get['pressure'], PL),linewidths=2.5,linestyles='-',colors='black',levels=PLCONT)
        # plt.clabel(contour , inline=True, fontsize=12)
        contourf = ax.contourf(DRAW_VAR['XLONG'], DRAW_VAR['XLAT'], DRAW_VAR/CONTROL*1000,cmap = 'RdBu_r',transform=ccrs.PlateCarree(),levels=LEVEL_INS, extend="both")

        if CONTROL != 1:
            ax.set_title(f'{CONTROL:.1e}', loc='right', fontsize=55)
        cb=fig.colorbar(contourf, orientation='horizontal',pad = 0.09,shrink = 0.45)
        cb.ax.tick_params(labelsize=50)

    fig.subplots_adjust(wspace=-0.5,hspace=0.05)
    # fig.subplots_adjust(left=-0.4,right=1.4,top=0.88,bottom=0.05,wspace=-0.8,hspace=0.05)
    plt.savefig(f'/public20/ERA5/KONGY/script/python/CV_Q5_{FORECAST_DATE}.png')