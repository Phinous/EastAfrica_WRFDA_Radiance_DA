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
import matplotlib.colors as mcolors
import cartopy.io.shapereader as shpreader
import matplotlib.patches as mpatches
names = locals()
plot_histo = False
plot_scatt = False
plot_emiss = True
DATE = 2021080300
TIME = os.popen(f'/public20/ERA5/KONGY/advance_cymdh {DATE} +0h -w').read().replace("\n", "")
nc_obj_1 = Dataset(f'/public20/ERA5/KONGY/Test_da_disk/draw/diags_fy4-1-agri_2021080300.nc')
nc_obj_2 = Dataset(f'/public20/ERA5/KONGY/Test_da_disk/draw/diags_fy4-1-giirs_2021080300.nc')
nc_obj_3 = Dataset(f'/public20/ERA5/KONGY/Test_da_disk/draw/diags_himawari-8-ahi_2021080300.nc')
obfile = f"/public20/ERA5/KONGY/WRFDA_V421_pol_reg_giirs_agri_gnu/var/obsproc/obs_gts_{TIME}.3DVAR"
# obfile = "/public20/ERA5/KONGY/script/python/gts"
D01_path = "/public20/ERA5/KONGY/Test_forecast_da/2021080300/wrfout_d01_2021-08-03_00:00:00"
fig = plt.figure(figsize=(60,60))
RANGE_OPTION = True
DRAW_RANGE = [95,130,-15,30]
FIG_ROW = 2
FIG_COLUMN = 2
XINTERVAL = 10
YINTERVAL = 5
def SET_AX(ax):
    if RANGE_OPTION:
        ax.set_extent(DRAW_RANGE, crs=ccrs.PlateCarree())
        ax.set_xticks(np.arange(DRAW_RANGE[0], DRAW_RANGE[1]+1, XINTERVAL), crs=ccrs.PlateCarree())
        ax.set_yticks(np.arange(DRAW_RANGE[2], DRAW_RANGE[3]+1, YINTERVAL), crs=ccrs.PlateCarree())
    ax.xaxis.set_minor_locator(ticker.AutoMinorLocator(2))
    ax.yaxis.set_minor_locator(ticker.AutoMinorLocator(1))
    ax.tick_params(axis="x", direction="out", which="major", labelsize=60, length=20, width=10)
    ax.tick_params(axis="y", direction="out", which="major", labelsize=60, length=20, width=10)
    ax.tick_params(axis="x", direction="out", which="minor", length=12,width=7)
    ax.tick_params(axis="y", direction="out", which="minor", length=12,width=7)
    ax.add_feature(cfeature.LAKES, alpha=0.5, linewidth=1.5)
    # ax.add_feature(cfeature.COASTLINE.with_scale('10m'), linewidth=3,color='k')
    ax.add_feature(cfeature.LAND,facecolor='#DCDCDC')
    ax.xaxis.set_major_formatter(cticker.LongitudeFormatter())
    ax.yaxis.set_major_formatter(cticker.LatitudeFormatter())
    plt.setp(ax.spines.values(), linewidth=6, edgecolor='black')
    return ax
ORDERS = ['(a)','(b)','(c)','(d)','(e)','(f)','(g)','(h)','(i)','(j)','(k)','(l)','(m)','(n)','(o)']
order = 0
NAMES = ['GTS','FY-4A AGRI','FY-4A GIIRS','Himawari-8 AHI']
def isInterArea(testPoint_x, testPoint_y, AreaPoint):  # testPoint为待测点[x,y]
    LBPoint = AreaPoint[0]  # AreaPoint为按顺时针顺序的4个点[[x1,y1],[x2,y2],[x3,y3],[x4,y4]]
    LTPoint = AreaPoint[1]
    RTPoint = AreaPoint[2]
    RBPoint = AreaPoint[3]
    a = (LTPoint[0] - LBPoint[0]) * (testPoint_y - LBPoint[1]) - (LTPoint[1] - LBPoint[1]) * (
            testPoint_x - LBPoint[0])
    b = (RTPoint[0] - LTPoint[0]) * (testPoint_y - LTPoint[1]) - (RTPoint[1] - LTPoint[1]) * (
            testPoint_x - LTPoint[0])
    c = (RBPoint[0] - RTPoint[0]) * (testPoint_y - RTPoint[1]) - (RBPoint[1] - RTPoint[1]) * (
            testPoint_x - RTPoint[0])
    d = (LBPoint[0] - RBPoint[0]) * (testPoint_y - RBPoint[1]) - (LBPoint[1] - RBPoint[1]) * (
            testPoint_x - RBPoint[0])
    index = (np.array(a * b > 0, dtype=int) +
             np.array(a * c > 0, dtype=int) +
             np.array(a * d > 0, dtype=int) +
             np.array(b * c > 0, dtype=int) +
             np.array(b * d > 0, dtype=int) +
             np.array(c * d > 0, dtype=int)
             ) == 6
    return index
ax = fig.add_subplot(FIG_ROW, FIG_COLUMN,  1, projection=ccrs.PlateCarree())
obj1 = Dataset(D01_path)
obj1 = getvar(obj1, "pressure")
cart_proj1 = get_cartopy(obj1)
xlat, xlon = latlon_coords(obj1)
xlim = ax.set_xlim(cartopy_xlim(obj1))
ylim = ax.set_ylim(cartopy_ylim(obj1))

lat_ll = xlat[0, 0].data.tolist()
lat_ul = xlat[-1, 0].data.tolist()
lat_rl = xlat[0, -1].data.tolist()
lat_ur = xlat[-1, -1].data.tolist()
lon_ll = xlon[0, 0].data.tolist()
lon_ul = xlon[-1, 0].data.tolist()
lon_rl = xlon[0, -1].data.tolist()
lon_ur = xlon[-1, -1].data.tolist()
# GTS
def get_obs():
    with open(obfile, 'r') as f:
        info = f.readlines()
        data = np.array([(x.split()) for x in info], dtype=list)
        index = [x[0][0:2] == 'FM' for x in data]
        data = data[index]
        num_obs = {}
        lat_obs = {}
        lon_obs = {}
        #  find out the number of each observation type
        for i, obs_type in enumerate(obs_types):
            print(obs_type)
            num_obs[obs_type] = 0
            lon_obs_0 = []
            lat_obs_0 = []
            for idata in data:
                # print(idata)
                if int(idata[0][3:]) in type_keys[i]:
                    lat_0 = float(idata[5])
                    lon_0 = float(idata[6])
                    # print(lat_0)
                    lat_obs_0.append(lat_0)
                    lon_obs_0.append(lon_0)
            # find data in area

            lon_obs_0 = np.array(lon_obs_0)
            lat_obs_0 = np.array(lat_obs_0)

            region = [(lon_ll + lon_ul) / 2, (lon_rl + lon_ur) / 2, (lat_rl + lat_ur) / 2, (lat_ll + lat_ul) / 2]
            # print([[lon_ul, lat_ul], [lon_ll, lat_ll], [lon_rl, lat_rl], [lon_ur, lat_ur]])
            inbox = isInterArea(lon_obs_0, lat_obs_0,
                                [[lon_ul, lat_ul], [lon_ll, lat_ll], [lon_rl, lat_rl], [lon_ur, lat_ur]])
            lon_obs_0 = lon_obs_0[inbox]
            lat_obs_0 = lat_obs_0[inbox]

            lon_obs[obs_type] = np.array(lon_obs_0)
            lat_obs[obs_type] = np.array(lat_obs_0)
            num_obs[obs_type] = len(lat_obs[obs_type])

    return num_obs, lat_obs, lon_obs

obs_types = ['synop',
             'metar',
             'ship',
             'buoy',
             'bogus',
             'sound',
             'airep',
             'tamdar',
             'pilot',
             'satem',
             'satob',
             'gpspw',
             'gpsrf',
             'qscat',
             'profl',
             'airsr',
             'radar']
type_keys = [[12],
             [15, 16],
             [13],
             [18, 19],
             [135],
             [35, 36],
             [42, 97, 96],
             [101],
             [32],
             [86],
             [88],
             [111],
             [116],
             [281],
             [132],
             [133],
             [128]]

draw_obs = ['satob','synop', 'metar', 'ship', 'buoy', 'sound', 'airep', 'pilot', 'satem', 'gpsrf','profl','buoy']
# draw_obs = ['synop']
color_all = ["lime","purple", "grey", "blue", 'grey', "teal", "red", "y", 'yellow',  'yellowgreen','orange','yellow']
num_obs, lat_obs, lon_obs = get_obs()
use_colors = []
larger = []
draw_obs2 = []
for i, iobs in enumerate(draw_obs):
    if num_obs[iobs] > 0:
        lons_new = lon_obs[iobs]
        lats_new = lat_obs[iobs]
        cc = color_all[i]
        g0 = ax.scatter(lons_new, lats_new, c=cc, s=50, zorder=2, transform=ccrs.PlateCarree())
        larger.append(g0)
        use_colors.append(cc)
        draw_obs2.append(iobs )
ax = SET_AX(ax)
ax.set_title(f'{ORDERS[order]} {NAMES[0]}', loc='left', fontsize=80)
order += 1
for nnc in [1,2,3]:
    ichan = (names[f'nc_obj_{nnc}'].variables['ichan'][:])
    scanpos = (names[f'nc_obj_{nnc}'].variables['scanpos'][:])
    lat = (names[f'nc_obj_{nnc}'].variables['lat'][:])
    lon = (names[f'nc_obj_{nnc}'].variables['lon'][:])
    isflg = (names[f'nc_obj_{nnc}'].variables['isflg'][:])
    clwp = (names[f'nc_obj_{nnc}'].variables['clwp'][:])
    ems = (names[f'nc_obj_{nnc}'].variables['ems'][:])
    obs = (names[f'nc_obj_{nnc}'].variables['tb_obs'][:])
    bak = (names[f'nc_obj_{nnc}'].variables['tb_bak'][:])
    oma = (names[f'nc_obj_{nnc}'].variables['tb_oma'][:])
    omb = obs - bak
    omb_bc = (names[f'nc_obj_{nnc}'].variables['tb_inv'][:])
    qc = (names[f'nc_obj_{nnc}'].variables['tb_qc'][:])
    obs_qc = np.where(qc == -1, np.nan, obs)
    bak_qc = np.where(qc == -1, np.nan, bak)
    omb_qc = np.where(qc == -1, np.nan, omb)
    oma_qc = np.where(qc == -1, np.nan, oma)
    omb_bc_qc = np.where(qc == -1, np.nan, omb_bc)
    oma_qc = np.where(qc == -1, np.nan, oma)
    obs_bc_qc = bak_qc+omb_bc_qc
    ana_qc = obs_bc_qc-oma_qc

    # plt.suptitle(f'FY4A AGRI\nTime:{TIME}',fontweight ='bold',fontsize=80,x=0.5, y=0.96)
    nfontsize = 80
    norm = mcolors.TwoSlopeNorm(vmin=-1.8, vcenter=0, vmax=1.8)
    ax1 = fig.add_subplot(FIG_ROW, FIG_COLUMN,  nnc+1, projection=ccrs.PlateCarree())
    ax1 = SET_AX(ax1)
    ax1.set_title(f'{ORDERS[order]} {NAMES[nnc]}', loc='left', fontsize=nfontsize)
    # ax1.set_title(f'{ORDERS[order]} OMB NoBC', loc='left', fontsize=nfontsize)
    order += 1
    S1 = ax1.scatter(lon,lat,s =50,c = 'hotpink',transform=ccrs.PlateCarree())
use_colors.append('hotpink')
larger.append(S1)
draw_obs2.append('satellite')
    #-----------------------------------------------------------------------------------------------------------------------
handles = []
for ic in use_colors:  # ((0, 0), 1, 1, facecolor='#00FF00')
    temp = mpatches.Rectangle((0, 0), 1, 1, facecolor=ic)
    handles.append(temp)
# draw_obs2.append('FY4A' + '(' + str(len(agrilon)**2) + ')')
plt.legend(handles=handles, labels=draw_obs2, fontsize=70, facecolor='white', frameon=False,
           ncol=int(len(draw_obs2) / 2 + 0.5), bbox_to_anchor=(-0.23, -0.25), loc='lower center')    
plt.suptitle(f'Observation Distribution\n{TIME}',fontweight ='bold',fontsize=80,x=0.5, y=0.96) 
plt.savefig(f'/public20/ERA5/KONGY/script/python/test.png')
