# !/usr/bin/env python
# encoding= utf-8

from netCDF4 import Dataset as nc
import numpy as np
import math
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
from matplotlib.backends.backend_pdf import PdfPages
import numpy.ma as ma  # 掩膜
import seaborn as sns
import warnings
import cartopy.crs as ccrs
import cartopy.feature as cfeature  # 世界地图信息
import cartopy.mpl.ticker as cticker
from cartopy.io.shapereader import Reader
from cartopy.mpl.gridliner import LATITUDE_FORMATTER, LONGITUDE_FORMATTER
from wrf import (getvar, latlon_coords, get_cartopy, cartopy_xlim, cartopy_ylim, interplevel, to_np)

# plt.rcParams["font.family"] = 'Arial'
QC_select = True
Clwp = True
only_sea = False

# 中国地图
shp_path = r'/data1/chen/zhengh/china_shp/'
# --设置地图属�?
provinces = cfeature.ShapelyFeature(
    Reader(shp_path + '/' + 'china.shp').geometries(),
    ccrs.PlateCarree(), edgecolor='k',
    facecolor='none'
)
china_nine_dotted_line = cfeature.ShapelyFeature(
    Reader(shp_path + '/' + 'china_nine_dotted_line.shp').geometries(),
    ccrs.PlateCarree(), edgecolor='k',
    facecolor='none')

# ############获得三个统计量，没有数据就都会mask#######
def stast(Omb_bc, Omb_nobc, Oma, ):
    #:param Omb_bc: 导入的通道偏差订正后的数组
    #:param Omb_nobc: 导入的没有通道偏差订正后的数组
    #:param Oma: 导入的观测�?分析�?
    #:return: 各个通道的统计量:数量、均值、标准差、均方根
    num, nchan = np.shape(Omb_bc)
    omb_bc_statistic = np.zeros((nchan, 4))  #
    for i in range(0, nchan):
        data = Omb_bc[:, i]
        # data.mask mask的位置是True,返回逻辑数组
        data = data[np.logical_not(data.mask)]
        num_c = len(data)
        if num_c != 0:  # 没有数据，就�?
            mean = np.mean(data)
            std = np.std(data)
            rms = np.sqrt(np.sum(data ** 2) / num_c)
            omb_bc_statistic[i, 0] = num_c
            omb_bc_statistic[i, 1] = mean
            omb_bc_statistic[i, 2] = std
            omb_bc_statistic[i, 3] = rms

    num, nchan = np.shape(Omb_nobc)
    omb_nobc_statistic = np.zeros((nchan, 4))  #
    for i in range(0, nchan):
        data = Omb_nobc[:, i]
        data = data[np.logical_not(data.mask)]
        num_c = len(data)
        if num_c != 0:
            mean = np.mean(data)
            std = np.std(data)
            rms = np.sqrt(np.sum(data ** 2) / num_c)
            omb_nobc_statistic[i, 0] = num_c
            omb_nobc_statistic[i, 1] = mean
            omb_nobc_statistic[i, 2] = std
            omb_nobc_statistic[i, 3] = rms

    num, nchan = np.shape(Oma)
    oma_statistic = np.zeros((nchan, 4))  #
    for i in range(0, nchan):
        data = Oma[:, i]
        data = data[np.logical_not(data.mask)]
        num_c = len(data)
        if num_c != 0:
            mean = np.mean(data)
            std = np.std(data)
            rms = np.sqrt(np.sum(data ** 2) / num_c)
            oma_statistic[i, 0] = num_c
            oma_statistic[i, 1] = mean
            oma_statistic[i, 2] = std
            oma_statistic[i, 3] = rms
    # 把有0的mask�?
    mask2 = (omb_bc_statistic[:, 0] == 0)
    omb_bc_statistic = ma.array(omb_bc_statistic, mask=np.array([mask2, mask2, mask2, mask2]).T)
    mask2 = (omb_nobc_statistic[:, 0] == 0)
    omb_nobc_statistic = ma.array(omb_nobc_statistic, mask=np.array([mask2, mask2, mask2, mask2]).T)
    mask2 = (oma_statistic[:, 0] == 0)
    oma_statistic = ma.array(oma_statistic, mask=np.array([mask2, mask2, mask2, mask2]).T)
    return omb_bc_statistic, omb_nobc_statistic, oma_statistic


def get_2d_interp(point_lat, point_lon, input_lat, input_lon, input_var):
    #  F----+----F   ij2
    #  |    |    |
    #  +----T----+
    #  |    |    |
    # F----+----F   ij1
    #
    #  ii1      ij2
    #:param point_lat:观测点的纬度，（一个点�?
    #:param point_lon:
    #:param input_lat:模式的纬度，二维的！！！
    #:param input_lon:
    #:param input_var:输入变量
    #:return: 插值后的结�?
    # nx �?ny
    ny, nx = input_lat.shape
    # print()
    # 得到最小的距离索引
    dis = (point_lat - input_lat) ** 2 + (point_lon - input_lon) ** 2
    index = np.argmin(dis)
    ii1 = index // nx
    ij1 = index % nx
    # print(index, ii1, ij1)
    # 避免碰壁
    if ii1 == 0:
        ii1 = 1
    elif ii1 == ny - 1:
        ii1 = ny-2
        
    if ij1 == 0:
        ij1 = 1
    elif ij1 == nx - 1:
        ij1 = nx-2
        
    # print(ny, nx, ii1, ij1)
    # 得到观测点最近的网格的另外点坐标 
    if abs(point_lon - input_lon[ii1 + 1, ij1]) <= abs(point_lon - input_lon[ii1 - 1, ij1]):
        ii2 = ii1 + 1
    else:
        ii2 = ii1 - 1
    if abs(point_lat - input_lat[ii1, ij1 + 1]) <= abs(point_lat - input_lat[ii1, ij1 - 1]):
        ij2 = ij1 + 1
    else:
        ij2 = ij1 - 1 

    lx = (point_lat - input_lat[ii1, ij1]) / (input_lat[ii2, ij1] - input_lat[ii1, ij1]) + ii1
    ly = (point_lon - input_lon[ii1, ij1]) / (input_lon[ii1, ij2] - input_lon[ii1, ij1]) + ij1
    # print(lx, ly, ii1, ij1)
    # 避免碰壁
    if lx <= 0.0:
        lx = 0.5
    elif lx >= ny-1 or lx != lx:
        lx = ny - 1.5
    if ly <= 0.0:
        ly = 0.5
    elif ly >= nx-1 or ly != ly:
        ly = nx - 1.5

    i = int(lx) 
    j = int(ly)
    dx = lx - i
    dxm = 1.0 - dx
    dy = ly - j
    dym = 1.0 - dy
    return dym * (dxm * input_var[i, j] + dx * input_var[i + 1, j]) + \
           dy * (dxm * input_var[i, j + 1] + dx * input_var[i + 1, j + 1])


def da_predictor_rttov(pf, temp, hum, t_skin):
    
   # temp - RTM level temperatures (k)
   # hum  - RTM level moistures    (kg/kg)
   # t-skin - model skin temperature (k)
   # nlevels - number of RTM levels (1:nlevels)
   # pf   - RTM full level pressure  (hpa)
   # pred(1) - 1000-300 thickness
   # pred(2) - 200-50 thickness
   # pred(3) - t_skin
   # pred(4) - total column precipitable water
    
    gas_constant = 287.0
    gravity = 9.81
    Keilvn = 273.15
    kth = gas_constant / gravity
    kpc = 100.0 / gravity
    nlevels = len(temp)

    # init
    qm = np.zeros((nlevels - 1))
    dlp = np.zeros((nlevels - 1))
    dp = np.zeros((nlevels - 1))
    tv = np.zeros((nlevels - 1))
    pred = np.zeros(4)
    index1000 = np.argmin(abs(pf - 1000))
    index300 = np.argmin(abs(pf - 300))
    index200 = np.argmin(abs(pf - 200))
    index50 = np.argmin(abs(pf - 50))

    for k in range(nlevels - 1):
        qm[k] = 0.5 * (hum[k] + hum[k + 1])
    dlp = np.log(pf[1:]) - np.log(pf[:-1])
    dp = pf[1:] - pf[:-1]
    for k in range(nlevels - 1):
        tv[k] = 0.5 * (temp[k] + temp[k + 1] + Keilvn*2) * (1.0 + 0.608 * qm[k])
    if pf[0] < 1000:
        add_thk = kth * tv[0] * np.log(1000.0 / pf[0])
    else:
        add_thk = 0.0
    # print(add_thk)
    pred[0] = - kth * np.sum(tv[index1000:index300] * dlp[index1000:index300]) + add_thk
    pred[1] = - kth * np.sum(tv[index200:index50] * dlp[index200:index50])
    pred[2] = t_skin
    pred[3] = - kpc * np.sum(qm * dp)

    return pred[0], pred[1], pred[2], pred[3]


def read_variable(ncfile):
    p = getvar(ncfile, 'pressure', timeidx=0, method='cat', squeeze=True, meta=True)
    z = getvar(ncfile, "z", units="dm")
    ua = getvar(ncfile, "ua", units="m s-1")
    va = getvar(ncfile, "va", units="m s-1")
    t = getvar(ncfile, 'tc')
    rh = getvar(ncfile, 'rh')  # 相对湿度
    qvapor = ncfile.variables['QVAPOR'][:]
    qcloud = ncfile.variables['QCLOUD'][:]
    qrain = ncfile.variables['QRAIN'][:]
    qice = ncfile.variables['QICE'][:]
    qsnow = ncfile.variables['QSNOW'][:]
    qgraup = ncfile.variables['QGRAUP'][:]
    # moistures = qcloud + qrain + qice + qsnow + qgraup + qvapor
    moistures = qvapor
    # 'QCLOUD' 'QRAIN' 'QICE' 'QSNOW' 'QGRAUP'

    return p.squeeze(), z.squeeze(), ua.squeeze(), va.squeeze(), t.squeeze(), rh.squeeze(), moistures.squeeze()


def draw_scatter(ax, X, Y):
    #:param X_data: 观测数据
    #:param Y_data: 背景or分析
    #:param nchan: 要画的通道,列变�?5,6,7,8,9,10
    #:return: �?
    area = np.pi * 0.5 ** 2  # 点面�?
    ax.scatter(X, Y, s=area, c='b', alpha=1)
    global lim0, lim1
    limx1 = math.ceil(max(np.max(X), np.max(X)))
    limx0 = math.floor(max(np.min(X), np.min(X)))
    limy1 = math.ceil(max(np.max(Y), np.max(Y)))
    limy0 = math.floor(max(np.min(Y), np.min(Y)))
    limx = (limx0, limx1)
    limy = (limy0, limy1)
    ax.set_xlim(limx)
    ax.set_ylim(limy)
    ax.plot((0, 1), (0, 1), transform=ax.transAxes, ls='-', c='r')
    ax.set_xlabel('OMB tb(K)', fontsize=15)  # 纵坐标轴标题
    ax.set_ylabel('1000 - 300hPa Thickness', fontsize=15)  # 纵坐标轴标题
    # ax.set_ylabel('BAK tb(K)', fontsize=15)  # 纵坐标轴标题
    thinx = math.ceil((limx1 - limx0) / 5)
    thiny = math.ceil((limy1 - limy0) / 5)
    yminorLocator = mticker.MultipleLocator(thinx/2)  # 1为一个间�?
    ax.yaxis.set_minor_locator(yminorLocator)
    xminorLocator = mticker.MultipleLocator(thinx/2)  # thin的五分之一，为一个间隔（实际坐标间隔�?
    ax.xaxis.set_minor_locator(xminorLocator)

    ymajorLocator = mticker.MultipleLocator(thiny)  # 2为一个间�?
    ax.yaxis.set_major_locator(ymajorLocator)
    xmajorLocator = mticker.MultipleLocator(thinx)  # thin的五分之一，为一个间隔（实际坐标间隔�?
    ax.xaxis.set_major_locator(xmajorLocator)
    ax.tick_params(which='major', labelsize=15, length=5, width=1, gridOn=True, grid_linestyle=':'
                   )  # !!!!!
    # # 使每个子图标注的位置相同
    # ax.text(ax.get_xlim()[0] + (ax.get_xlim()[1] - ax.get_xlim()[0]) / 12,
    #         ax.get_ylim()[1] - (ax.get_ylim()[1] - ax.get_ylim()[0]) / 4,
    #         f'mean: {stats_data_all[nchan - 1, 1]:10.3f}\nstd:     {stats_data_all[nchan - 1, 2]:10.3f}'
    #         f'\nrms:    {stats_data_all[nchan - 1, 3]:10.3f}',
    #         size=15, color="k", weight="light",
    #         # bbox=dict(facecolor="w", alpha=1)
    #         )
    ax.spines['left'].set_linewidth(1.5)
    ax.spines['right'].set_linewidth(1.5)
    ax.spines['bottom'].set_linewidth(1.5)
    ax.spines['top'].set_linewidth(1.5)



# 导入诊断的变�?
ncfile = r'/home/student/chen/zhengh/work/cyc_da/diag_7/diags_himawari-8-ahi_2019071700.nc'
obj_path = r'/home/student/chen/zhengh/work/cyc_da/2019071700/fg'
ff2 = nc(obj_path, 'r')
obj = getvar(ff2, 'tc')
proj = get_cartopy(obj)
p, z, ua, va, t, rh, moistures = read_variable(ff2)


ff = nc(ncfile, 'r')
print(ff)
Vars = list(ff.variables.keys())
print(Vars)
lat_npiexl = ff.variables['lat'][:]
lon_npiexl = ff.variables['lon'][:]
date = ff.variables['date'][:]
u10 = ff.variables['u10'][:]
v10 = ff.variables['v10'][:]
isflg = ff.variables['isflg'][:]  # 地表识别
scanpos = ff.variables['scanpos'][:]  # 观测地表高度
clwp = ff.variables['clwp'][:]  # 云水数据
ts = ff.variables['ts'][:]
ems = ff.variables['ems'][:]  # 地表辐射�?
obs = ff.variables['tb_obs'][:]  # 观测
bak = ff.variables['tb_bak'][:]  # 背景�?
oma = ff.variables['tb_oma'][:]
omb_bc = ff.variables['tb_inv'][:]
# python中，和掩码计算的结果始终是掩�?
omb_nobc = obs - bak  # 没有进行偏差订正的OMB
obs_bc = bak + omb_bc  # 经过偏差订正的OBS
ana = obs_bc - oma  # 分析�?
# 以上没有区分质量控制舍弃的和留下的，因为偏差是最先计算的计算的，质控是订正之后进行的，理论上所有观测点上都有诊断量

qc = ff.variables['tb_qc'][:]  # 质控掩膜�?1表示丢掉�?

# 如果画质控后的执行下面的，进行质量控�?
if QC_select:
    rows, cols = np.shape(qc)
    # 质控后的的值，其他被mask
    mask = (qc.flatten() == -1)  # -1 : True就mask�?
    # u10_qc = np.reshape(ma.array(u10.flatten(), mask=mask), [rows, cols])
    # v10_qc = np.reshape(ma.array(v10.flatten(), mask=mask), [rows, cols])
    ems_qc = np.reshape(ma.array(ems.flatten(), mask=mask), [rows, cols])
    obs_qc = np.reshape(ma.array(obs.flatten(), mask=mask), [rows, cols])
    bak_qc = np.reshape(ma.array(bak.flatten(), mask=mask), [rows, cols])
    oma_qc = np.reshape(ma.array(oma.flatten(), mask=mask), [rows, cols])
    omb_bc_qc = np.reshape(ma.array(omb_bc.flatten(), mask=mask), [rows, cols])
    omb_nobc_qc = np.reshape(ma.array(omb_nobc.flatten(), mask=mask), [rows, cols])
    obs_bc_qc = np.reshape(ma.array(obs_bc.flatten(), mask=mask), [rows, cols])
    ana_qc = np.reshape(ma.array(ana.flatten(), mask=mask), [rows, cols])
    # 被丢掉的值，其他被mask
    mask = (qc == 1)  # mask另一部分
    ems_dis = np.reshape(ma.array(ems.flatten(), mask=mask), [rows, cols])
    obs_dis = np.reshape(ma.array(obs.flatten(), mask=mask), [rows, cols])
    bak_dis = np.reshape(ma.array(bak.flatten(), mask=mask), [rows, cols])
    oma_dis = np.reshape(ma.array(oma.flatten(), mask=mask), [rows, cols])
    omb_bc_dis = np.reshape(ma.array(omb_bc.flatten(), mask=mask), [rows, cols])
    omb_nobc_dis = np.reshape(ma.array(omb_nobc.flatten(), mask=mask), [rows, cols])
    obs_bc_dis = np.reshape(ma.array(obs_bc.flatten(), mask=mask), [rows, cols])
    ana_dis = np.reshape(ma.array(ana.flatten(), mask=mask), [rows, cols])
    # 其实可以直接二维数组，不想改了！�?



#omb_bc_statistic, omb_nobc_statistic, oma_statistic = stast(omb_bc, omb_nobc, oma)
#omb_bc_qc_statistic, omb_nobc_qc_statistic, oma_qc_statistic = stast(omb_bc_qc, omb_nobc_qc, oma_qc)
#omb_bc_dis_statistic, omb_nobc_dis_statistic, oma_dis_statistic = stast(omb_bc_dis, omb_nobc_dis, oma_dis)

lats, lons = latlon_coords(p)
nz, ny, nx = np.shape(p)
npiexl = len(lat_npiexl)
p_piexl = np.zeros((nz, npiexl))
t_piexl = np.zeros((nz, npiexl))
m_piexl = np.zeros((nz, npiexl))
for i in range(nz):
    for j in range(npiexl):
        p_piexl[i, j] = get_2d_interp(lat_npiexl[j], lon_npiexl[j], to_np(lats), to_np(lons), to_np(p[i, :, :]))
        t_piexl[i, j] = get_2d_interp(lat_npiexl[j], lon_npiexl[j], to_np(lats), to_np(lons), to_np(t[i, :, :]))
        m_piexl[i, j] = get_2d_interp(lat_npiexl[j], lon_npiexl[j], to_np(lats), to_np(lons),
                                          to_np(moistures[i, :, :]))

pred1 = np.zeros(npiexl)
pred2 = np.zeros(npiexl)
pred3 = np.zeros(npiexl)
pred4 = np.zeros(npiexl)
pred5 = np.zeros(npiexl)
pred6 = np.zeros(npiexl)
pred7 = np.zeros(npiexl)

for j in range(npiexl):
    pred1[j], pred2[j], pred3[j], pred4[j] = da_predictor_rttov(p_piexl[:, j], t_piexl[:, j], m_piexl[:, j], ts[j])


pred5 = scanpos
pred6 = scanpos**2
pred7 = scanpos**3
fig = plt.figure(figsize=(20, 10))  # 创建页面
ax1 = fig.add_subplot(2, 4, 1)
draw_scatter(ax1, omb_nobc[:, 1], pred1)
plt.savefig('scatter.png', bbox_inches='tight')
