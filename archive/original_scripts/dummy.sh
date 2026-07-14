#!/bin/bash
#####################################
####For ALL PBS RUN

export home_path=/data1/chen/phinous/FY
export WRFDA_DIR=${home_path}/WRFDA
export BUILD_DIR=${home_path}/WRFDA/var/build
export WPS_DIR=${home_path}/WPS
export WRF_DIR=${home_path}/WRF/run
#           cd /data1/chen/phinous/FY/FengYun_Satellites
#                  cp /data1/chen/phinous/FY/data/3D_MWTS/FY3D_MWTSX_ORBT_L2_ATP_MLT_NUL_20231101_2215_033KM_MS.L1c.1 ./mwts2.obs01
#                  cp /data1/chen/phinous/FY/data/3D_MWTS/FY3D_MWTSX_ORBT_L2_ATP_MLT_NUL_20231101_2357_033KM_MS.L1c.1 ./mwts2.obs02

 year=2023
 month=10
 
###########################################################################
 
#take input from user and calculate sum.
read -p "Enter First Date: " dy1
read -p "Enter Min. Analysis Month: " monthy
read -p "Enter Analysis hour: " analhr


if [[ dy1 == 1 ]]; then
day1=$(( $dy1))
day2=$(( $dy1 + 1 ))
day3=$(( $dy1 + 2 ))
day4=$(( $dy1 + 3 ))

elif [[ dy1 -lt 10 ]]; then
day1=$(( $dy1))
day2=$(( $dy1 + 1 ))
day3=$(( $dy1 + 2 ))
day4=$(( $dy1 + 3 ))

elif [[ dy1 == 9 ]]; then
day1=$(( $dy1))
day2=$(( $dy1 + 1 ))
day3=$(( $dy1 + 2 ))
day4=$(( $dy1 + 3 ))

elif [[ dy1 == 10 ]]; then
day1=$(( $dy1))
day2=$(( $dy1 + 1 ))
day3=$(( $dy1 + 2 ))
day4=$(( $dy1 + 3 ))

else
day1=$(( $dy1))
day2=$(( $dy1 + 1 ))
day3=$(( $dy1 + 2 ))
day4=$(( $dy1 + 3 ))

fi

day1=$(( $dy1))
day2=$(( $dy1 + 1 ))
###########################################################################

day0=$(($dy1 - 1 ))


############################################################################

 month0=$monthy

###########################################################################

 hh=06

#                               WPS FOR 06 BEGINS HERE













#  Dates 


############################################################################

START_DATE=2023-10-28_06
echo Start Date: $START_DATE
DATE=${START_DATE}
END_DATE=${year}-${month}-28_12
echo End Date: $END_DATE

echo time_window_min: "2023-10-28_04:00:00.0000",
echo analysis_date:   "${START_DATE}:00:00.0000",
echo time_window_max: "2023-10-28_08:00:00.0000",



 hh=06

###########################################################################






#                       06 WPS










#######################################################  WPS only once ####

cd $WPS_DIR

rm GRIBFILE.A* FILE* met_em.d0* PFILE* GRIBFILE.AAM*
   
  # WPS
cat > namelist.wps << EOF
    &time_control
    &share
    wrf_core = 'ARW',
    max_dom = 2,
    start_date = '${START_DATE}:00:00','${START_DATE}:00:00',
    end_date   = '${END_DATE}:00:00','${END_DATE}:00:00',
 interval_seconds = 21600,
 io_form_geogrid = 2,
 opt_output_from_geogrid_path = '$WPS_DIR',
 debug_level = 0,
/

&geogrid
 parent_id         = 1,1,
 parent_grid_ratio = 1,3,
 i_parent_start    = 1,52,
 j_parent_start    = 1,24,
 e_we          = 300,463,
 e_sn          = 260,505,
 geog_data_res = '10m','10m',
 dx = 12000,
 dy = 12000,
 map_proj =  'mercator',
 ref_lat   = 1.653,
 ref_lon   = 37.578,
 truelat1  = 1.653,
 truelat2  = 0,
 stand_lon = 37.578,
 geog_data_path = '/data1/chen/phinous/model/WPS_GEOG',
 opt_geogrid_tbl_path = '$WPS_DIR',
 ref_x = 150.0,
 ref_y = 130.0,
/

&ungrib
 out_format = 'WPS',
 prefix = 'FILE',
/

&metgrid
 fg_name = 'FILE',
 io_form_metgrid = 2,
 opt_output_from_metgrid_path = '$WPS_DIR',
 opt_metgrid_tbl_path = '$WPS_DIR',
/

&mod_levs
 press_pa = 201300 , 200100 , 100000 ,
             95000 ,  90000 ,
             85000 ,  80000 ,
             75000 ,  70000 ,
             65000 ,  60000 ,
             55000 ,  50000 ,
             45000 ,  40000 ,
             35000 ,  30000 ,
             25000 ,  20000 ,
             15000 ,  10000 ,
              5000 ,   1000
 /


&domain_wizard
 grib_data_path = 'null',
 grib_vtable = 'null',
 dwiz_name    =eaDA
 dwiz_desc    =
 dwiz_user_rect_x1 =4559
 dwiz_user_rect_y1 =1670
 dwiz_user_rect_x2 =5233
 dwiz_user_rect_y2 =2306
 dwiz_show_political =true
 dwiz_center_over_gmt =true
 dwiz_latlon_space_in_deg =10
 dwiz_latlon_linecolor =-8355712
 dwiz_map_scale_pct =50.0
 dwiz_map_vert_scrollbar_pos =1555
 dwiz_map_horiz_scrollbar_pos =4111
 dwiz_gridpt_dist_km =12.0
 dwiz_mpi_command =null
 dwiz_tcvitals =null
 dwiz_bigmap =Y
/

EOF

cd $WPS_DIR

./geogrid.exe

#./link_grib.csh /data1/chen/phinous/ARCHIVE_GFS/${year}${month}${day}/${hour}z/gfs*

cd fnls

rm fnl*


cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231028* .

cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231028* .
cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231029* .
cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231030* .


cd ../

./link_grib.csh fnls/fnl*

./ungrib.exe

./metgrid.exe

###################################################################################

#WRF_

###################################################################################


cd /data1/chen/phinous/FY/WRF/run/
  
cat > namelist.input << EOF
  &time_control
  run_days                            = 0,
  run_hours                           = 6,
  run_minutes                         = 0,
  run_seconds                         = 0,
  start_year                          = ${year}, ${year},
  start_month                         = ${month}, ${month},
  start_day                           = ${day1}, ${day1},
  start_hour                          = 06, 06, 
  end_year                            = ${year}, ${year}, 
  end_month                           = ${month}, ${month}, 
  end_day                             = ${day1}, ${day1},
  end_hour                            = 12, 12,
interval_seconds         = 21600,
input_from_file          = .true.,   .true.,
history_interval         = 360,        360,
frames_per_outfile       = 1,     1,
restart                  = .false.,
restart_interval         = 5000,
io_form_history          = 2,
io_form_restart          = 2,
io_form_input            = 2,
io_form_boundary         = 2,
debug_level              = 0,
/

&domains                 
time_step                = 72,
time_step_fract_num      = 0,
time_step_fract_den      = 1,
max_dom                  = 2,
e_we                     = 300,      463,
e_sn                     = 260,      505,
e_vert                   = 42,       42,
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 12000,     4000,
dy                       = 12000,     4000,
grid_id                  = 1,        2,
parent_id                = 1,        1,
i_parent_start           = 1,       52,
j_parent_start           = 1,       24,
parent_grid_ratio        = 1,        3,
parent_time_step_ratio   = 1,        3,
feedback                 = 1,
smooth_option            = 2,
/

&physics                 
mp_physics               = 6,        6,
ra_lw_physics            = 1,        1,
ra_sw_physics            = 1,        1,
radt                     = 30,       30,
sf_sfclay_physics        = 1,        1,
sf_surface_physics       = 2,        2,
bl_pbl_physics           = 1,        1,
bldt                     = 0,        0,
cu_physics               = 1,        0,
cudt                     = 5,        5,
isfflx                   = 1,
ifsnow                   = 0,
icloud                   = 1,
surface_input_source     = 1,
num_soil_layers          = 4,
sf_urban_physics         = 0,        0,
maxiens                  = 1,
maxens                   = 3,
maxens2                  = 3,
maxens3                  = 16,
ensdim                   = 144,
/

&fdda                    
/

&dynamics                
w_damping                = 0,
diff_opt                 = 1,
km_opt                   = 4,
diff_6th_opt             = 0,        0,
diff_6th_factor          = 0.12,     0.12,
base_temp                = 290.,
damp_opt                 = 0,
zdamp                    = 5000.,    5000.,
dampcoef                 = 0.2,      0.2,
khdif                    = 0,        0,
kvdif                    = 0,        0,
non_hydrostatic          = .true.,   .true.,
moist_adv_opt            = 1,        1,
scalar_adv_opt           = 1,        1,
/

&bdy_control             
spec_bdy_width           = 5,
spec_zone                = 1,
relax_zone               = 4,
specified                = .true.,  .false.,
nested                   = .false.,   .true.,
/

&grib2                   
/

&namelist_quilt          
nio_tasks_per_group      = 0,
nio_groups               = 1,

/ 

EOF

rm wrfbdy_d01 wrfinput_d0* 

rm met_em*

ln -sf /data1/chen/phinous/FY/WPS/met_em* .

mpirun -np 100 ./real.exe

mkdir -p ../0620231028${hh}

cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr fg dmw* mw* FY3D_MWTSX* FY3D_MWHSX* VARBC.in

cd /data1/chen/phinous/FY/WRF/0620231028${hh}

rm /data1/chen/phinous/FY/WRF/0620231028${hh}/*

cp ../run/wrfbdy_d01 .
cp ../run/wrfinput_d01 .
cp ../run/wrfinput_d02 .

###########################################################################################################


