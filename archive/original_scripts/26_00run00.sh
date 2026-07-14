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

 hh=0$analhr

###########################################################################
 
START_DATE=2023-10-26_00
echo Start Date: $START_DATE
DATE=${START_DATE}
END_DATE=${year}-${month}-29_12
echo End Date: $END_DATE

echo time_window_min: "2023-10-25_22:00:00.0000",
echo analysis_date:   "${START_DATE}:00:00.0000",
echo time_window_max: "2023-10-26_02:00:00.0000",

sleep 5

export home_path=/data1/chen/phinous/FY
export WRFDA_DIR=${home_path}/WRFDA
export BUILD_DIR=${home_path}/WRFDA/var/build
export WPS_DIR=${home_path}/WPS
export WRF_DIR=${home_path}/WRF/run
#################################################################################################################



#                      ****************NEXT





 ########################################################  WPS only once ####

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

rm fnl* met_em*

cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231026* .
cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231027* .
cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231028* .
cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231029* .


cd ../

./link_grib.csh fnls/fnl*

./ungrib.exe

./metgrid.exe

###############################################################################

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
  start_hour                          = ${hh}, ${hh}, 
  end_year                            = ${year}, ${year}, 
  end_month                           = ${month}, ${month}, 
  end_day                             = ${day1}, ${day1},
  end_hour                            = 06, 06,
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

rm wrfbdy_d01 wrfinput_d0* wrfout_d01

rm met_em*

ln -sf /data1/chen/phinous/FY/WPS/met_em* .

mpirun -np 100 ./real.exe

mkdir -p ../00${year}${month}${day1}${hh}

cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr fg dmw* mw* FY3D_MWTSX* FY3D_MWHSX* VARBC.in

cd /data1/chen/phinous/FY/WRF/00${year}${month}${day1}${hh}

rm /data1/chen/phinous/FY/WRF/00${year}${month}${day1}${hh}/*

cp ../run/wrfbdy_d01 .
cp ../run/wrfinput_d01 .
cp ../run/wrfinput_d02 .

############################################################################












#                            00Z          ASSIMILATIONS     











##############################################################################################
# PREPBUFR 1
##############################################################################################
#UPDATE LOWER BOUNDARY CONDITIONS
##############################################################################################


  cd /data1/chen/phinous/FY/FengYun_Satellites
  
  rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* fg ob.ascii
  
  cp /data1/chen/phinous/FY/WRF/0020231026${hh}/wrfinput_d01 ./fg
  ln -sf /data1/chen/phinous/model/2024/prepbufr/prepbufr.20231026.nr/prepbufr.gdas.20231026${hh}.nr ./ob.bufr

cat > namelist.input << EOF
&domains                 
e_we                     = 300,     
e_sn                     = 260,   
e_vert                   = 42,     
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 12000,
dy                       = 12000, 
/ 
&wrfvar1
var4d=false,
print_detail_grad=false,
/
&wrfvar2
/
&wrfvar3
ob_format=1,
/
&wrfvar4
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="${year}-${month0}-${day0}_22:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_02:00:00.0000",
 /
 &wrfvar23
 /

EOF


cp -f /data1/chen/phinous/model/DAVars/obserr.txt .
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

mkdir /data1/chen/phinous/FY/WRF/0020231026${hh}/gts1

cp gts_omb* statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/0020231026${hh}/gts1

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0020231026${hh}/gtswrfvar_output 
##################################################################################################


##################################################################################################
 #UPDATE LBC, FY
##################################################################################################
 
cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*
cp /data1/chen/phinous/FY/WRF/0020231026${hh}/wrfbdy_d01 ./wrfbdy_d01
cp /data1/chen/phinous/FY/WRF/0020231026${hh}/gtswrfvar_output ./wrfvar_output
cp -f /data1/chen/phinous/FY/WRF/0020231026${hh}/wrfinput_d01 ./wrfinput_d01
cp -f /data1/chen/phinous/model/DAVars/parame.in .
cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

#==============================================================================
# copy files
#==============================================================================

cp -f wrfbdy_d01 /data1/chen/phinous/FY/WRF/0020231026${hh}/gtswrfbdy_d01
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0020231026${hh}/d1gtswrfvar_output 
#############################################################################################





#          **************NEXT






####################################################################################################
#   PREPBUFR 2
####################################################################################################
cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* fg ob.ascii

cp /data1/chen/phinous/FY/WRF/0020231026${hh}/wrfinput_d02 ./fg
ln -sf /data1/chen/phinous/model/2024/prepbufr/prepbufr.20231026.nr/prepbufr.gdas.20231026${hh}.nr ./ob.bufr


cat > namelist.input << EOF
&domains                 
e_we                     = 463,
e_sn                     = 505,
e_vert                   = 42,
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 4000,
dy                       = 4000,
/
&wrfvar1
var4d=false,
print_detail_grad=false,
/
&wrfvar2
/
&wrfvar3
ob_format=1,
/
&wrfvar4
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="${year}-${month0}-${day0}_22:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_02:00:00.0000",
 /
 &wrfvar23
 /

EOF

cp -f /data1/chen/phinous/model/DAVars/obserr.txt .
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0020231026${hh}/d2gtswrfvar_output

mkdir /data1/chen/phinous/FY/WRF/0020231026${hh}/gts2

cp gts_omb* statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/0020231026${hh}/gts2
############################################################################################################################












# HEIFER INTERNATIONAL FENGYUN












##############################################################################################
  # FY DOMAIN 1
##############################################################################################

cd /data1/chen/phinous/FY/FengYun_Satellites
  
rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr FY3D_MWTSX* FY3D_MWHSX* fg ob.ascii

ln -sf /data1/chen/phinous/model/2024/FY3D/FY3D_MWTSX_ORBT_L2_ATP_MLT_NUL_20231026_0026_033KM_MS.L1c ./mwts2.obs01
ln -sf /data1/chen/phinous/model/2024/FY3D/FY3D_MWTSX_ORBT_L2_ATP_MLT_NUL_20231025_2245_033KM_MS.L1c ./mwts2.obs02
cp /data1/chen/phinous/FY/WRF/0020231026${hh}/d1gtswrfvar_output ./fg
  
##############################################################################################

cat > namelist.input << EOF

&domains                 
e_we                     = 300,     
e_sn                     = 260,   
e_vert                   = 42,     
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 12000,
dy                       = 12000, 
/
 &wrfvar1
 /
 &wrfvar2
 /
 &wrfvar3
 /
 &wrfvar4
 use_mwhs2obs=.true.
 use_mwts2obs=.true.
 /
 &wrfvar5
 /
 &wrfvar6
 max_ext_its=1
 ntmax=50,
 /
 &wrfvar7
 cv_options =3,
 /
 &wrfvar8
 /
 &wrfvar9
 /
 &wrfvar10
 /
 &wrfvar11
 /
 &wrfvar12
 /
 &wrfvar13
 /
 &wrfvar14
 rtminit_nsensor=2,
 rtminit_platform=23,23,
 rtminit_satid=4,4,
 rtminit_sensor=72,73,
 thinning_mesh=12,12,
 use_varbc=.true.,
 thinning = .true.,
 qc_rad = .true.,
 write_iv_rad_ascii = .true.,
 write_oa_rad_ascii = .true.,
 only_sea_rad=.false., 
 /
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="${year}-${month0}-${day0}_22:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_02:00:00.0000",
 /
 &wrfvar23
 /

EOF
  
##############################################################################
cp -f /data1/chen/phinous/model/WRFDA/var/run/VARBC.in ./VARBC.in
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

mkdir -p /data1/chen/phinous/FY/WRF/0020231026${hh}/fy1

rm /data1/chen/phinous/FY/WRF/0020231026${hh}/fy1/*

cp gts_omb* 01_inv* 01_qcstat statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/0020231026${hh}/fy1
##############################################################################################################################################

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0020231026${hh}/fywrfvar_out 
##############################################################################################################################################

# UPDATE LBC


cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*
cp /data1/chen/phinous/FY/WRF/0020231026${hh}/wrfbdy_d01 ./wrfbdy_d01
cp -f /data1/chen/phinous/FY/WRF/0020231026${hh}/fywrfvar_out ./wrfvar_output
cp -f /data1/chen/phinous/FY/WRF/0020231026${hh}/wrfinput_d01 ./wrfinput_d01
cp -f /data1/chen/phinous/model/DAVars/parame.in .
cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

#==============================================================================
# copy files
#==============================================================================

cp -f wrfbdy_d01 /data1/chen/phinous/FY/WRF/0020231026${hh}/fywrfbdy_d01
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0020231026${hh}/d1fywrfvar_output

################################################################################################





















#HEIFFER INTERNATIONAL FY DOMAIN 2


##############################################################################################
  # FY DOMAIN 2
##############################################################################################
#UPDATE LOWER BOUNDARY CONDITIONS
##############################################################################################
cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr FY3D_MWTSX* FY3D_MWHSX* ob.ascii fg

ln -sf /data1/chen/phinous/model/2024/FY3D/FY3D_MWTSX_ORBT_L2_ATP_MLT_NUL_20231026_0026_033KM_MS.L1c ./mwts2.obs01
ln -sf /data1/chen/phinous/model/2024/FY3D/FY3D_MWTSX_ORBT_L2_ATP_MLT_NUL_20231025_2245_033KM_MS.L1c ./mwts2.obs02

cp /data1/chen/phinous/FY/WRF/0020231026${hh}/d2gtswrfvar_output ./fg
  
cat > namelist.input << EOF

&domains                 
e_we                     = 463,
e_sn                     = 505,
e_vert                   = 42,
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 4000,
dy                       = 4000,
/
 &wrfvar1
 /
 &wrfvar2
 /
 &wrfvar3
 /
 &wrfvar4
 use_mwhs2obs=.true.
 use_mwts2obs=.true.
 /
 &wrfvar5
 /
 &wrfvar6
 max_ext_its=1
 ntmax=50,
 /
 &wrfvar7
 cv_options =3,
 /
 &wrfvar8
 /
 &wrfvar9
 /
 &wrfvar10
 /
 &wrfvar11
 /
 &wrfvar12
 /
 &wrfvar13
 /
 &wrfvar14
 rtminit_nsensor=2,
 rtminit_platform=23,23,
 rtminit_satid=4,4,
 rtminit_sensor=72,73,
 thinning_mesh=5,5,
 use_varbc=.true.,
 thinning = .true.,
 qc_rad = .true.,
 write_iv_rad_ascii = .true.,
 write_oa_rad_ascii = .true.,
 only_sea_rad=.false., 
 /
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="${year}-${month0}-${day0}_22:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_02:00:00.0000",
 /
 &wrfvar23
 /

EOF

##############################################################################################
  
cp -f /data1/chen/phinous/model/WRFDA/var/run/VARBC.in ./VARBC.in

mpirun -np 115 ./da_wrfvar.exe 

mkdir -p /data1/chen/phinous/FY/WRF/0020231026${hh}/fy2

rm /data1/chen/phinous/FY/WRF/0020231026${hh}/fy2/*

cp gts_omb* 01_inv* 01_qcstat statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/0020231026${hh}/fy2
  
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0020231026${hh}/d2fywrfvar_output
################################################################################################ 









#                          6H SIMULATION










###############################################################################################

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
  start_hour                          = 00, 00, 
  end_year                            = ${year}, ${year}, 
  end_month                           = ${month}, ${month}, 
  end_day                             = ${day1}, ${day1},
  end_hour                            = 06, 06,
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

cp -f /data1/chen/phinous/FY/WRF/0020231026${hh}/fywrfbdy_d01 ./wrfbdy_d01
cp -f /data1/chen/phinous/FY/WRF/0020231026${hh}/d1fywrfvar_output ./wrfinput_d01
cp -f /data1/chen/phinous/FY/WRF/0020231026${hh}/d2fywrfvar_output ./wrfinput_d02

                               mpirun -np 110 ./wrf.exe 
                               
cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d01_2023-10-26_06:00:00 /data1/chen/phinous/FY/FengYun_Satellites/2023-10-26_06fg1
cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d01_2023-10-26_06:00:00 /data1/chen/phinous/FY/WRF/0020231026${hh}/2023-10-26_06fg1

cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d02_2023-10-26_06:00:00 /data1/chen/phinous/FY/FengYun_Satellites/2023-10-26_06fg2
cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d02_2023-10-26_06:00:00 /data1/chen/phinous/FY/WRF/0020231026${hh}/2023-10-26_06fg2
######################################################################################################################################



















#                               WPS FOR 06 BEGINS HERE













#  Dates 


############################################################################

START_DATE=2023-10-26_06
echo Start Date: $START_DATE
DATE=${START_DATE}
END_DATE=${year}-${month}-${day2}_06
echo End Date: $END_DATE

echo time_window_min: "2023-10-26_04:00:00.0000",
echo analysis_date:   "${START_DATE}:00:00.0000",
echo time_window_max: "2023-10-26_08:00:00.0000",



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

cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231026* .
cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231027* .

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

mkdir -p ../0620231026${hh}

cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr fg dmw* mw* FY3D_MWTSX* FY3D_MWHSX* VARBC.in

cd /data1/chen/phinous/FY/WRF/0620231026${hh}

rm /data1/chen/phinous/FY/WRF/0620231026${hh}/*

cp ../run/wrfbdy_d01 .
cp ../run/wrfinput_d01 .
cp ../run/wrfinput_d02 .

###########################################################################################################








#      06 DA    PREPBUFR





##########################################################################################################
#UPDATE LBCs  D1

###########################################################################################################

cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*

cp /data1/chen/phinous/FY/WRF/002023102600/2023-10-26_06fg1 ./fg
cp /data1/chen/phinous/FY/WRF/0620231026${hh}/wrfinput_d01 ./fg

cat > parame.in << EOF 
&control_param
da_file            = './fg'
wrf_input          = './wrfinput_d01'
domain_id          = 1
debug   = .true.
update_lateral_bdy = .false.
update_low_bdy = .true.
iswater = 16
/

EOF

cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

cp -f fg /data1/chen/phinous/FY/FengYun_Satellites/
################################################################################


##############################################################################################
# PREPBUFR 1
##############################################################################################
##############################################################################################


cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/prepbufr/prepbufr.20231026.nr/prepbufr.gdas.20231026${hh}.nr ./ob.bufr

cat > namelist.input << EOF
&domains                 
e_we                     = 300,     
e_sn                     = 260,   
e_vert                   = 42,     
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 12000,
dy                       = 12000, 
/ 
&wrfvar1
var4d=false,
print_detail_grad=false,
/
&wrfvar2
/
&wrfvar3
ob_format=1,
/
&wrfvar4
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_10:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_14:00:00.0000",
 /
 &wrfvar23
 /

EOF


cp -f /data1/chen/phinous/model/DAVars/obserr.txt .
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

mkdir /data1/chen/phinous/FY/WRF/0620231026${hh}/gts1

cp gts_omb* statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/0620231026${hh}/gts1

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0620231026${hh}/gtswrfvar_output 
################################################################################################


##################################################################################################
 #UPDATE LBC, FY
#################################################################################################
 
cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*
cp /data1/chen/phinous/FY/WRF/0620231026${hh}/wrfbdy_d01 ./wrfbdy_d01
cp /data1/chen/phinous/FY/WRF/0620231026${hh}/gtswrfvar_output ./wrfvar_output
cp -f /data1/chen/phinous/FY/WRF/0620231026${hh}/wrfinput_d01 ./wrfinput_d01
cp -f /data1/chen/phinous/model/DAVars/parame.in .
cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

#==============================================================================
# copy files
#==============================================================================

cp -f wrfbdy_d01 /data1/chen/phinous/FY/WRF/0620231026${hh}/gtswrfbdy_d01
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0620231026${hh}/d1gtswrfvar_output 
#############################################################################################







#          **************NEXt   PREPBUFR 2







##############################################################################################
##UPDATE LBC  at 06Z
##############################################################################################
##############################################################################################

#UPDATE LBCs

###########################################################################################################

cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*

cp /data1/chen/phinous/FY/WRF/002023102600/2023-10-26_06fg2 ./fg
cp /data1/chen/phinous/FY/WRF/0620231026${hh}/wrfinput_d02 .

cat > parame.in << EOF 
&control_param
da_file            = './fg'
wrf_input          = './wrfinput_d02'
domain_id          = 2
debug   = .true.
update_lateral_bdy = .false.
update_low_bdy = .true.
iswater = 16
/

EOF

cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

cp -f fg /data1/chen/phinous/FY/FengYun_Satellites/
################################################################################



cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/prepbufr/prepbufr.20231026.nr/prepbufr.gdas.20231026${hh}.nr ./ob.bufr


cat > namelist.input << EOF
&domains                 
e_we                     = 463,
e_sn                     = 505,
e_vert                   = 42,
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 4000,
dy                       = 4000,
/
&wrfvar1
var4d=false,
print_detail_grad=false,
/
&wrfvar2
/
&wrfvar3
ob_format=1,
/
&wrfvar4
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_05:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_07:00:00.0000",
 /
 &wrfvar23
 /

EOF

cp -f /data1/chen/phinous/model/DAVars/obserr.txt .
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0620231026${hh}/d2gtswrfvar_output

mkdir /data1/chen/phinous/FY/WRF/0620231026${hh}/gts2

cp gts_omb* statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/0620231026${hh}/gts2
############################################################################################################################












#                                 THEN, AMSUA AT 06Z













###########################################################################################################################################################
  # AMS OBS DOMAIN 1
###########################################################################################################################################################

cd /data1/chen/phinous/FY/FengYun_Satellites
  
rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/amsua/1bamua.20231026/gdas.1bamua.t06z* ./amsua.bufr
cp /data1/chen/phinous/FY/WRF/0620231026${hh}/d1gtswrfvar_output ./fg
############################################################################################################################################################

cat > namelist.input << EOF
&domains                 
e_we                     = 300,     
e_sn                     = 260,   
e_vert                   = 42,     
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 12000,
dy                       = 12000, 
/   
&wrfvar1
/
&wrfvar2
 /
&wrfvar3
/
&wrfvar4
use_amsuaobs=.true.
use_mwhsobs=.true.
 use_synopobs=true,
 use_metarobs=true,
 use_geoamvobs=true,
 use_soundobs=true,
 use_shipsobs=true,
 use_pilotobs=true,
 use_buoyobs=true,
 use_profilerobs=true,
 use_qscatobs=true,
 use_airepobs=true,
 use_gpspwobs=true,
 use_gpsrefobs=true,
 use_ahiobs = ,
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
 rtminit_nsensor=6,
 rtminit_platform=1,1,1,1,1,1,
 rtminit_satid=15,16,18,19,18,19,
 rtminit_sensor=3,3,3,3,15,15,
 thinning_mesh=12.0,12.0,12.0,12.0,12.0,12.0,
 thinning=true,
 qc_rad=true,
 write_iv_rad_ascii=true,
 write_oa_rad_ascii=true,
 rtm_option=1,
 only_sea_rad=false,
 use_varbc=true,
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="2023-10-26_06:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_05:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_07:00:00.0000",
 /
 &wrfvar23
 /

EOF
 
#################################################################################################

ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .
cp -f /data1/chen/phinous/model/WRFDA/var/run/VARBC.in ./VARBC.in

mpirun -np 115 ./da_wrfvar.exe 
mv VARBC.out VARBC_ams1.in
mkdir /data1/chen/phinous/FY/WRF/062023102606/ams1

cp gts_omb* 01_am* gts_om* 01_inv* 01_qcstat statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/062023102606/ams1
 
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/062023102606/amswrfvar_output
##############################################################################################################################################################


 
 

##################################################################################################
 #UPDATE LBC, FY
#################################################################################################
 
cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*
cp /data1/chen/phinous/FY/WRF/0620231026${hh}/wrfbdy_d01 ./wrfbdy_d01
cp /data1/chen/phinous/FY/WRF/0620231026${hh}/amswrfvar_output ./wrfvar_output
cp -f /data1/chen/phinous/FY/WRF/0620231026${hh}/wrfinput_d01 ./wrfinput_d01
cp -f /data1/chen/phinous/model/DAVars/parame.in .
cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

#==============================================================================
# copy files
#==============================================================================

cp -f wrfbdy_d01 /data1/chen/phinous/FY/WRF/0620231026${hh}/amswrfbdy_d01
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/0620231026${hh}/d1amswrfvar_output 
#############################################################################################
 
 
 
 
 
 
 
 
#                       **********AMSU-A DOMAIN2
 
 
 
 
 
 
 
 
 
##############################################################################################
#AMSU-A
##############################################################################################
##############################################################################################

##############################################################################################

cd /data1/chen/phinous/FY/FengYun_Satellites
  
rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/amsua/1bamua.20231026/gdas.1bamua.t06z* ./amsua.bufr
cp /data1/chen/phinous/FY/WRF/0620231026${hh}/d2gtswrfvar_output ./fg
##############################################################################################

cat > namelist.input << EOF
&domains                 
e_we                     = 463,
e_sn                     = 505,
e_vert                   = 42,
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 4000,
dy                       = 4000,
/  
&wrfvar1
/
&wrfvar2
 /
&wrfvar3
/
&wrfvar4
use_amsuaobs=.true.
use_mwhsobs=.true.
 use_synopobs=true,
 use_metarobs=true,
 use_geoamvobs=true,
 use_soundobs=true,
 use_shipsobs=true,
 use_pilotobs=true,
 use_buoyobs=true,
 use_profilerobs=true,
 use_qscatobs=true,
 use_airepobs=true,
 use_gpspwobs=true,
 use_gpsrefobs=true,
 use_ahiobs = ,
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
 rtminit_nsensor=6,
 rtminit_platform=1,1,1,1,1,1,
 rtminit_satid=15,16,18,19,18,19,
 rtminit_sensor=3,3,3,3,15,15,
 thinning_mesh=12.0,12.0,12.0,12.0,12.0,12.0,
 thinning=true,
 qc_rad=true,
 write_iv_rad_ascii=true,
 write_oa_rad_ascii=true,
 rtm_option=1,
 only_sea_rad=false,
 use_varbc=true,
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="2023-10-26_06:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_05:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_07:00:00.0000",
 /
 &wrfvar23
 /

EOF
 
###########################################################################################################

ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .
cp -f /data1/chen/phinous/model/WRFDA/var/run/VARBC.in ./VARBC.in

mpirun -np 115 ./da_wrfvar.exe 
mv VARBC.out VARBC_ams2.in
mkdir /data1/chen/phinous/FY/WRF/062023102606/ams2

cp gts_omb* 01_am* gts_om* 01_inv* 01_qcstat statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/062023102606/ams2
 
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/062023102606/d2amswrfvar_output

###########################################################################################################








#                          6H SIMULATION










###############################################################################################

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

cp -f /data1/chen/phinous/FY/WRF/0620231026${hh}/amswrfbdy_d01 ./wrfbdy_d01
cp -f /data1/chen/phinous/FY/WRF/0620231026${hh}/d1amswrfvar_output ./wrfinput_d01
cp -f /data1/chen/phinous/FY/WRF/0620231026${hh}/d2amswrfvar_output ./wrfinput_d02

                               mpirun -np 110 ./wrf.exe
                               
cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d01_2023-10-26_12:00:00 /data1/chen/phinous/FY/FengYun_Satellites/2023-10-26_12fg1
cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d01_2023-10-26_12:00:00 /data1/chen/phinous/FY/WRF/0620231026${hh}/2023-10-26_12fg1

cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d02_2023-10-26_12:00:00 /data1/chen/phinous/FY/FengYun_Satellites/2023-10-26_12fg2
cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d02_2023-10-26_12:00:00 /data1/chen/phinous/FY/WRF/0620231026${hh}/2023-10-26_12fg2
######################################################################################################################################






























#                               WPS FOR 12 BEGINS HERE




























#  Dates 


############################################################################

START_DATE=2023-10-26_12
echo Start Date: $START_DATE
DATE=${START_DATE}
END_DATE=${year}-${month}-${day1}_18
echo End Date: $END_DATE

echo time_window_min: "2023-10-26_10:00:00.0000",
echo analysis_date:   "${START_DATE}:00:00.0000",
echo time_window_max: "2023-10-26_14:00:00.0000",



 hh=12

###########################################################################






#                       12 WPS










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

cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231026* .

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
  start_hour                          = 12, 12, 
  end_year                            = ${year}, ${year}, 
  end_month                           = ${month}, ${month}, 
  end_day                             = ${day1}, ${day1},
  end_hour                            = 18, 18,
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

mkdir -p ../1220231026${hh}

cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr fg dmw* mw* FY3D_MWTSX* FY3D_MWHSX* VARBC.in

cd /data1/chen/phinous/FY/WRF/1220231026${hh}

rm /data1/chen/phinous/FY/WRF/1220231026${hh}/*

cp ../run/wrfbdy_d01 .
cp ../run/wrfinput_d01 .
cp ../run/wrfinput_d02 .

###########################################################################################################







#                  PREPBUFR ASSIMILATION   D1   AT   12Z






##############################################################################################
##UPDATE LBC 
##############################################################################################
##############################################################################################

cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*

cp /data1/chen/phinous/FY/WRF/062023102606/2023-10-26_12fg1 ./fg
cp /data1/chen/phinous/FY/WRF/1220231026${hh}/wrfinput_d01 .

cat > parame.in << EOF 
&control_param
da_file            = './fg'
wrf_input          = './wrfinput_d01'
domain_id          = 1
debug   = .true.
update_lateral_bdy = .false.
update_low_bdy = .true.
iswater = 16
/

EOF

cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

cp -f fg /data1/chen/phinous/FY/FengYun_Satellites/
#############################################################################################



#      DA


##############################################################################################
# PREPBUFR 1
##############################################################################################



cd /data1/chen/phinous/FY/FengYun_Satellites
rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/prepbufr/prepbufr.20231026.nr/prepbufr.gdas.20231026${hh}.nr ./ob.bufr

cat > namelist.input << EOF
&domains                 
e_we                     = 300,     
e_sn                     = 260,   
e_vert                   = 42,     
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 12000,
dy                       = 12000, 
/ 
&wrfvar1
var4d=false,
print_detail_grad=false,
/
&wrfvar2
/
&wrfvar3
ob_format=1,
/
&wrfvar4
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_10:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_14:00:00.0000",
 /
 &wrfvar23
 /

EOF


cp -f /data1/chen/phinous/model/DAVars/obserr.txt .
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

mkdir /data1/chen/phinous/FY/WRF/1220231026${hh}/gts1

cp gts_omb* statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/1220231026${hh}/gts1

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/1220231026${hh}/gtswrfvar_output 
################################################################################################

##################################################################################################
 #UPDATE LBC, FY
#################################################################################################
 
cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*
cp /data1/chen/phinous/FY/WRF/1220231026${hh}/wrfbdy_d01 .
cp /data1/chen/phinous/FY/WRF/1220231026${hh}/gtswrfvar_output ./wrfvar_output
cp -f /data1/chen/phinous/FY/WRF/1220231026${hh}/wrfinput_d01 .
cp -f /data1/chen/phinous/model/DAVars/parame.in .
cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

#==============================================================================
# copy files
#==============================================================================

cp -f wrfbdy_d01 /data1/chen/phinous/FY/WRF/1220231026${hh}/gtswrfbdy_d01
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/1220231026${hh}/d1gtswrfvar_output 
#############################################################################################













#          **************NEXT  PREPBUFR 2












##############################################################################################
##UPDATE LBC  at 12Z
##############################################################################################
##############################################################################################

cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*

cp /data1/chen/phinous/FY/WRF/062023102606/2023-10-26_12fg2 ./fg
cp /data1/chen/phinous/FY/WRF/1220231026${hh}/wrfinput_d02 .

cat > parame.in << EOF 
&control_param
da_file            = './fg'
wrf_input          = './wrfinput_d02'
domain_id          = 2
debug   = .true.
update_lateral_bdy = .false.
update_low_bdy = .true.
iswater = 16
/

EOF

cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

cp -f fg /data1/chen/phinous/FY/FengYun_Satellites/
#############################################################################################


#                                          THEN DA


##############################################################################################
cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/prepbufr/prepbufr.20231026.nr/prepbufr.gdas.20231026${hh}.nr ./ob.bufr


cat > namelist.input << EOF
&domains                 
e_we                     = 463,
e_sn                     = 505,
e_vert                   = 42,
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 4000,
dy                       = 4000,
/
&wrfvar1
var4d=false,
print_detail_grad=false,
/
&wrfvar2
/
&wrfvar3
ob_format=1,
/
&wrfvar4
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_10:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_14:00:00.0000",
 /
 &wrfvar23
 /

EOF

cp -f /data1/chen/phinous/model/DAVars/obserr.txt .
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/1220231026${hh}/d2gtswrfvar_output

mkdir /data1/chen/phinous/FY/WRF/1220231026${hh}/gts2

cp gts_omb* statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/1220231026${hh}/gts2
############################################################################################################################










#                  THEN FY








##############################################################################################
  # FY DOMAIN 1
##############################################################################################

cd /data1/chen/phinous/FY/FengYun_Satellites
  
rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr FY3D_MWTSX* FY3D_MWHSX* fg ob.ascii

ln -sf /data1/chen/phinous/model/2024/FY3D/FY3D_MWTSX_ORBT_L2_ATP_MLT_NUL_20231026_1035_033KM_MS.L1c ./mwts2.obs01
cp /data1/chen/phinous/FY/WRF/1220231026${hh}/d1gtswrfvar_output ./fg
  
##############################################################################################

cat > namelist.input << EOF

&domains                 
e_we                     = 300,     
e_sn                     = 260,   
e_vert                   = 42,     
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 12000,
dy                       = 12000, 
/
 &wrfvar1
 /
 &wrfvar2
 /
 &wrfvar3
 /
 &wrfvar4
 use_mwhs2obs=.true.
 use_mwts2obs=.true.
 /
 &wrfvar5
 /
 &wrfvar6
 max_ext_its=1
 ntmax=50,
 /
 &wrfvar7
 cv_options =3,
 /
 &wrfvar8
 /
 &wrfvar9
 /
 &wrfvar10
 /
 &wrfvar11
 /
 &wrfvar12
 /
 &wrfvar13
 /
 &wrfvar14
 rtminit_nsensor=2,
 rtminit_platform=23,23,
 rtminit_satid=4,4,
 rtminit_sensor=72,73,
 thinning_mesh=12,12,
 use_varbc=.true.,
 thinning = .true.,
 qc_rad = .true.,
 write_iv_rad_ascii = .true.,
 write_oa_rad_ascii = .true.,
 only_sea_rad=.false., 
 /
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_10:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_14:00:00.0000",
 /
 &wrfvar23
 /

EOF
  
##############################################################################
cp -f /data1/chen/phinous/model/WRFDA/var/run/VARBC.in ./VARBC.in
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

mkdir -p /data1/chen/phinous/FY/WRF/1220231026${hh}/fy1

rm /data1/chen/phinous/FY/WRF/1220231026${hh}/fy1/*

cp gts_omb* 01_inv* 01_qcstat statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/1220231026${hh}/fy1
##############################################################################################################################################

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/1220231026${hh}/fywrfvar_out 
##############################################################################################################################################


# UPDATE LBC


cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*
cp /data1/chen/phinous/FY/WRF/1220231026${hh}/gtswrfbdy_d01 ./wrfbdy_d01
cp -f /data1/chen/phinous/FY/WRF/1220231026${hh}/fywrfvar_out ./wrfvar_output
cp -f /data1/chen/phinous/FY/WRF/1220231026${hh}/wrfinput_d01 ./wrfinput_d01
cp -f /data1/chen/phinous/model/DAVars/parame.in .
cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

#==============================================================================
# copy files
#==============================================================================

cp -f wrfbdy_d01 /data1/chen/phinous/FY/WRF/1220231026${hh}/fywrfbdy_d01
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/1220231026${hh}/d1fywrfvar_output

################################################################################################









#HEIFFER INTERNATIONAL FY DOMAIN 2









##############################################################################################
  # FY DOMAIN 2
##############################################################################################

cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr FY3D_MWTSX* FY3D_MWHSX* ob.ascii fg

ln -sf /data1/chen/phinous/model/2024/FY3D/FY3D_MWTSX_ORBT_L2_ATP_MLT_NUL_20231026_1035_033KM_MS.L1c ./mwts2.obs01

cp /data1/chen/phinous/FY/WRF/1220231026${hh}/d2gtswrfvar_output ./fg
  
cat > namelist.input << EOF

&domains                 
e_we                     = 463,
e_sn                     = 505,
e_vert                   = 42,
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 4000,
dy                       = 4000,
/
 &wrfvar1
 /
 &wrfvar2
 /
 &wrfvar3
 /
 &wrfvar4
 use_mwhs2obs=.true.
 use_mwts2obs=.true.
 /
 &wrfvar5
 /
 &wrfvar6
 max_ext_its=1
 ntmax=50,
 /
 &wrfvar7
 cv_options =3,
 /
 &wrfvar8
 /
 &wrfvar9
 /
 &wrfvar10
 /
 &wrfvar11
 /
 &wrfvar12
 /
 &wrfvar13
 /
 &wrfvar14
 rtminit_nsensor=2,
 rtminit_platform=23,23,
 rtminit_satid=4,4,
 rtminit_sensor=72,73,
 thinning_mesh=5,5,
 use_varbc=.true.,
 thinning = .true.,
 qc_rad = .true.,
 write_iv_rad_ascii = .true.,
 write_oa_rad_ascii = .true.,
 only_sea_rad=.false., 
 /
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_10:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_14:00:00.0000",
 /
 &wrfvar23
 /

EOF

##############################################################################################
  
cp -f /data1/chen/phinous/model/WRFDA/var/run/VARBC.in ./VARBC.in

mpirun -np 115 ./da_wrfvar.exe 

mkdir -p /data1/chen/phinous/FY/WRF/1220231026${hh}/fy2

rm /data1/chen/phinous/FY/WRF/1220231026${hh}/fy2/*

cp gts_omb* 01_inv* 01_qcstat statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/1220231026${hh}/fy2
  
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/1220231026${hh}/d2fywrfvar_output
###############################################################################################################################









#                             12  HR SIMULATIONS        











###############################################################################################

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
  start_hour                          = 12, 12, 
  end_year                            = ${year}, ${year}, 
  end_month                           = ${month}, ${month}, 
  end_day                             = ${day1}, ${day1},
  end_hour                            = 18, 18,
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


cp -f /data1/chen/phinous/FY/WRF/1220231026${hh}/fywrfbdy_d01 ./wrfbdy_d01
cp -f /data1/chen/phinous/FY/WRF/122023102612/d1fywrfvar_output  ./wrfinput_d01
cp -f /data1/chen/phinous/FY/WRF/122023102612/d2fywrfvar_output  ./wrfinput_d02

                               mpirun -np 110 ./wrf.exe
                               
cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d01_2023-10-26_18:00:00 /data1/chen/phinous/FY/FengYun_Satellites/2023-10-26_18fg1
cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d01_2023-10-26_18:00:00 /data1/chen/phinous/FY/WRF/1220231026${hh}/2023-10-26_18fg1

cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d02_2023-10-26_18:00:00 /data1/chen/phinous/FY/FengYun_Satellites/2023-10-26_18fg2
cp -f /data1/chen/phinous/FY/WRF/run/wrfout_d02_2023-10-26_18:00:00 /data1/chen/phinous/FY/WRF/1220231026${hh}/2023-10-26_18fg2
######################################################################################################################################





















#                               WPS FOR 18 BEGINS HERE













#  Dates 


############################################################################

START_DATE=2023-10-26_18
echo Start Date: $START_DATE
DATE=${START_DATE}
END_DATE=2023-10-29_18
echo End Date: $END_DATE

echo time_window_min: "2023-10-26_16:00:00.0000",
echo analysis_date:   "${START_DATE}:00:00.0000",
echo time_window_max: "2023-10-26_20:00:00.0000",



 hh=18

###########################################################################






#                       18 WPS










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

cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231026* .
cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231027* .
cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231028* .
cp -f /data1/chen/phinous/model/2024/fnl/fnl_20231029* .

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
  run_days                            = 3,
  run_hours                           = 0,
  run_minutes                         = 0,
  run_seconds                         = 0,
  start_year                          = ${year}, ${year},
  start_month                         = ${month}, ${month},
  start_day                           = ${day1}, ${day1},
  start_hour                          = 18, 18, 
  end_year                            = ${year}, ${year}, 
  end_month                           = ${month}, ${month}, 
  end_day                             = 29, 29,
  end_hour                            = 18, 18,
interval_seconds         = 21600,
input_from_file          = .true.,   .true.,
history_interval         = 360,        360,
frames_per_outfile       = 10000000,     1000000,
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

mkdir -p ../1820231026${hh}

cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr fg dmw* mw* FY3D_MWTSX* FY3D_MWHSX* VARBC.in

cd /data1/chen/phinous/FY/WRF/1820231026${hh}

rm /data1/chen/phinous/FY/WRF/1820231026${hh}/*

cp ../run/wrfbdy_d01 .
cp ../run/wrfinput_d01 .
cp ../run/wrfinput_d02 .

###########################################################################################################








#      06 DA    PREPBUFR





##########################################################################################################
#UPDATE LBCs  D1

###########################################################################################################

cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*

cp /data1/chen/phinous/FY/WRF/122023102612/2023-10-26_18fg1 ./fg
cp /data1/chen/phinous/FY/WRF/1820231026${hh}/wrfinput_d01 .

cat > parame.in << EOF 
&control_param
da_file            = './fg'
wrf_input          = './wrfinput_d01'
domain_id          = 1
debug   = .true.
update_lateral_bdy = .false.
update_low_bdy = .true.
iswater = 16
/

EOF

cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

cp -f fg /data1/chen/phinous/FY/FengYun_Satellites/
################################################################################


##############################################################################################
# PREPBUFR 1
##############################################################################################
##############################################################################################


cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/prepbufr/prepbufr.20231026.nr/prepbufr.gdas.20231026${hh}.nr ./ob.bufr

cat > namelist.input << EOF
&domains                 
e_we                     = 300,     
e_sn                     = 260,   
e_vert                   = 42,     
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 12000,
dy                       = 12000, 
/ 
&wrfvar1
var4d=false,
print_detail_grad=false,
/
&wrfvar2
/
&wrfvar3
ob_format=1,
/
&wrfvar4
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_16:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_20:00:00.0000",
 /
 &wrfvar23
 /

EOF


cp -f /data1/chen/phinous/model/DAVars/obserr.txt .
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

mkdir /data1/chen/phinous/FY/WRF/1820231026${hh}/gts1

cp gts_omb* statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/1820231026${hh}/gts1

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/1820231026${hh}/gtswrfvar_output 
################################################################################################


##################################################################################################
 #UPDATE LBC, FY
#################################################################################################
 
cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*
cp /data1/chen/phinous/FY/WRF/1820231026${hh}/wrfbdy_d01 ./wrfbdy_d01
cp /data1/chen/phinous/FY/WRF/1820231026${hh}/gtswrfvar_output ./wrfvar_output
cp -f /data1/chen/phinous/FY/WRF/1820231026${hh}/wrfinput_d01 ./wrfinput_d01
cp -f /data1/chen/phinous/model/DAVars/parame.in .
cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

#==============================================================================
# copy files
#==============================================================================

cp -f wrfbdy_d01 /data1/chen/phinous/FY/WRF/182023102618/gtswrfbdy_d01
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/182023102618/d1gtswrfvar_output 
#############################################################################################







#          **************NEXt   PREPBUFR 2







##############################################################################################
##UPDATE LBC  at 18Z
##############################################################################################
##############################################################################################

#UPDATE LBCs

###########################################################################################################

cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*

cp /data1/chen/phinous/FY/WRF/122023102612/2023-10-26_18fg2 ./fg
cp /data1/chen/phinous/FY/WRF/1820231026${hh}/wrfinput_d02 .

cat > parame.in << EOF 
&control_param
da_file            = './fg'
wrf_input          = './wrfinput_d02'
domain_id          = 2
debug   = .true.
update_lateral_bdy = .false.
update_low_bdy = .true.
iswater = 16
/

EOF

cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

cp -f fg /data1/chen/phinous/FY/FengYun_Satellites/
######################################################################################################################################



cd /data1/chen/phinous/FY/FengYun_Satellites

rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/prepbufr/prepbufr.20231026.nr/prepbufr.gdas.20231026${hh}.nr ./ob.bufr


cat > namelist.input << EOF
&domains                 
e_we                     = 463,
e_sn                     = 505,
e_vert                   = 42,
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 4000,
dy                       = 4000,
/
&wrfvar1
var4d=false,
print_detail_grad=false,
/
&wrfvar2
/
&wrfvar3
ob_format=1,
/
&wrfvar4
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="${START_DATE}:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_17:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_19:00:00.0000",
 /
 &wrfvar23
 /

EOF

cp -f /data1/chen/phinous/model/DAVars/obserr.txt .
ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .

mpirun -np 115 ./da_wrfvar.exe 

cp -f wrfvar_output /data1/chen/phinous/FY/WRF/1820231026${hh}/d2gtswrfvar_output

mkdir /data1/chen/phinous/FY/WRF/1820231026${hh}/gts2

cp gts_omb* statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/1820231026${hh}/gts2
############################################################################################################################












#                                 THEN, AMSUA AT 06Z













###########################################################################################################################################################
  # AMS OBS DOMAIN 1
###########################################################################################################################################################

cd /data1/chen/phinous/FY/FengYun_Satellites
  
rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/amsua/1bamua.20231026/gdas.1bamua.t18z* ./amsua.bufr
cp /data1/chen/phinous/FY/WRF/1820231026${hh}/d1gtswrfvar_output ./fg
############################################################################################################################################################

cat > namelist.input << EOF
&domains                 
e_we                     = 300,     
e_sn                     = 260,   
e_vert                   = 42,     
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 12000,
dy                       = 12000, 
/   
&wrfvar1
/
&wrfvar2
 /
&wrfvar3
/
&wrfvar4
use_amsuaobs=.true.
use_mwhsobs=.true.
 use_synopobs=true,
 use_metarobs=true,
 use_geoamvobs=true,
 use_soundobs=true,
 use_shipsobs=true,
 use_pilotobs=true,
 use_buoyobs=true,
 use_profilerobs=true,
 use_qscatobs=true,
 use_airepobs=true,
 use_gpspwobs=true,
 use_gpsrefobs=true,
 use_ahiobs = ,
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
 rtminit_nsensor=6,
 rtminit_platform=1,1,1,1,1,1,
 rtminit_satid=15,16,18,19,18,19,
 rtminit_sensor=3,3,3,3,15,15,
 thinning_mesh=12.0,12.0,12.0,12.0,12.0,12.0,
 thinning=true,
 qc_rad=true,
 write_iv_rad_ascii=true,
 write_oa_rad_ascii=true,
 rtm_option=1,
 only_sea_rad=false,
 use_varbc=true,
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="2023-10-26_18:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_17:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_19:00:00.0000",
 /
 &wrfvar23
 /

EOF
 
#################################################################################################

ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .
cp -f /data1/chen/phinous/model/WRFDA/var/run/VARBC.in ./VARBC.in

mpirun -np 115 ./da_wrfvar.exe 
mv VARBC.out VARBC_ams1.in
mkdir /data1/chen/phinous/FY/WRF/182023102618/ams1

cp gts_omb* 01_am* gts_om* 01_inv* 01_qcstat statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/182023102618/ams1
 
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/182023102618/amswrfvar_output
#############################################################################################################################################


 
 

##################################################################################################
 #UPDATE LBC, FY
#################################################################################################
 
cd /data1/chen/phinous/model/TMPWORK/update_bc
rm /data1/chen/phinous/model/TMPWORK/update_bc/*
cp /data1/chen/phinous/FY/WRF/1820231026${hh}/wrfbdy_d01 ./wrfbdy_d01
cp /data1/chen/phinous/FY/WRF/1820231026${hh}/amswrfvar_output ./wrfvar_output
cp -f /data1/chen/phinous/FY/WRF/1820231026${hh}/wrfinput_d01 ./wrfinput_d01
cp -f /data1/chen/phinous/model/DAVars/parame.in .
cp -f /data1/chen/phinous/FY/WRFDA/var/build/da_update_bc.exe .
./da_update_bc.exe

#==============================================================================
# copy files
#==============================================================================

cp -f wrfbdy_d01 /data1/chen/phinous/FY/WRF/1820231026${hh}/amswrfbdy_d01
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/1820231026${hh}/d1amswrfvar_output 
#############################################################################################
 
 
 
 
 
 
 
 
#                       **********AMSU-A DOMAIN2
 
 
 
 
 
 
 
 
 
##############################################################################################
#AMSU-A
##############################################################################################
##############################################################################################

##############################################################################################

cd /data1/chen/phinous/FY/FengYun_Satellites
  
rm 01_am* gts_om* 01_inv* 01_qcstat amsua.bufr mhs.bufr ob.bufr 01_om* gts_om* 01_inv* 01_qcstat* *.bufr mhs.bufr ob.bufr  FY3D_MWTSX* FY3D_MWHSX* ob.ascii
ln -sf /data1/chen/phinous/model/2024/amsua/1bamua.20231026/gdas.1bamua.t06z* ./amsua.bufr
cp /data1/chen/phinous/FY/WRF/1820231026${hh}/d2gtswrfvar_output ./fg
##########################################################################################################################################

cat > namelist.input << EOF
&domains                 
e_we                     = 463,
e_sn                     = 505,
e_vert                   = 42,
p_top_requested          = 5000,
num_metgrid_levels       = 34,
num_metgrid_soil_levels  = 4,
dx                       = 4000,
dy                       = 4000,
/  
&wrfvar1
/
&wrfvar2
 /
&wrfvar3
/
&wrfvar4
use_amsuaobs=.true.
use_mwhsobs=.true.
 use_synopobs=true,
 use_metarobs=true,
 use_geoamvobs=true,
 use_soundobs=true,
 use_shipsobs=true,
 use_pilotobs=true,
 use_buoyobs=true,
 use_profilerobs=true,
 use_qscatobs=true,
 use_airepobs=true,
 use_gpspwobs=true,
 use_gpsrefobs=true,
 use_ahiobs = ,
/
&wrfvar5
/
&wrfvar6
max_ext_its=1,
ntmax=50,
orthonorm_gradient=true,
/
&wrfvar7
cv_options=3,
/
&wrfvar8
/
&wrfvar9
/
&wrfvar10
/
&wrfvar11
/
&wrfvar12
/
&wrfvar13
/
&wrfvar14
 rtminit_nsensor=6,
 rtminit_platform=1,1,1,1,1,1,
 rtminit_satid=15,16,18,19,18,19,
 rtminit_sensor=3,3,3,3,15,15,
 thinning_mesh=12.0,12.0,12.0,12.0,12.0,12.0,
 thinning=true,
 qc_rad=true,
 write_iv_rad_ascii=true,
 write_oa_rad_ascii=true,
 rtm_option=1,
 only_sea_rad=false,
 use_varbc=true,
/
 &wrfvar15
 /
 &wrfvar16
 /
 &wrfvar17
 analysis_type="3D-VAR"
 /
 &wrfvar18
 analysis_date="2023-10-26_18:00:00.0000",
 /
 &wrfvar19
 /
 &wrfvar20
 /
 &wrfvar21
 time_window_min="2023-10-26_17:00:00.0000",
 /
 &wrfvar22
 time_window_max="2023-10-26_19:00:00.0000",
 /
 &wrfvar23
 /

EOF
 
#############################################################################################################################################

ln -sf /data1/chen/phinous/FY/WRFDA/var/build/da_wrfvar.exe .
cp -f /data1/chen/phinous/model/WRFDA/var/run/VARBC.in ./VARBC.in

mpirun -np 115 ./da_wrfvar.exe 
mv VARBC.out VARBC_ams2.in
mkdir /data1/chen/phinous/FY/WRF/182023102618/ams2

cp gts_omb* 01_am* gts_om* 01_inv* 01_qcstat statistics namelist.output.da grad_fn rsl.out.0000 /data1/chen/phinous/FY/WRF/182023102618/ams2
 
cp -f wrfvar_output /data1/chen/phinous/FY/WRF/182023102618/d2amswrfvar_output

#############################################################################################################################################






#                          72H SIMULATION










###############################################################################################

cd /data1/chen/phinous/FY/WRF/run/
  
cat > namelist.input << EOF
  &time_control
  run_days                            = 3,
  run_hours                           = 0,
  run_minutes                         = 0,
  run_seconds                         = 0,
  start_year                          = ${year}, ${year},
  start_month                         = ${month}, ${month},
  start_day                           = ${day1}, ${day1},
  start_hour                          = 18, 18, 
  end_year                            = ${year}, ${year}, 
  end_month                           = ${month}, ${month}, 
  end_day                             = 29, 29,
  end_hour                            = 18, 18,
interval_seconds         = 21600,
input_from_file          = .true.,   .true.,
history_interval         = 360,        360,
frames_per_outfile       = 100000,     1000000,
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


rm wrfbdy_d01 wrfinput_d0* wrfout_d0*

cp -f /data1/chen/phinous/FY/WRF/1820231026${hh}/amswrfbdy_d01 ./wrfbdy_d01
cp -f /data1/chen/phinous/FY/WRF/1820231026${hh}/d1amswrfvar_output ./wrfinput_d01
cp -f /data1/chen/phinous/FY/WRF/1820231026${hh}/d2amswrfvar_output ./wrfinput_d02

#                               mpirun -np 110 ./wrf.exe


#                               mpirun -np 115 ./wrf.exe > /dev/null 2>&1 &


###############################################################################################

cd /data1/chen/phinous/FY/WRF/run

 hh=12

  i=0
  
  for name in `ls  wrfout_d01*`
 
  do
    i=$(( ${i} + 1 ))
    mv $name cntrl$name
  done

cd /data1/chen/phinous/FY/WRF/run

  i=0
  
  for name in `ls  wrfout_d02*`
 
  do
    i=$(( ${i} + 1 ))
    mv $name cntrl$name
  
  done
 
cp cntrl* /data1/chen/phinous/FY/WRF/1220231026${hh}/

cd /data1/chen/phinous/FY/WRF/runams

 hh=12

  i=0
  
  for name in `ls  wrfout_d01*`
 
  do
    i=$(( ${i} + 1 ))
    mv $name ens$name
  done

cd /data1/chen/phinous/FY/WRF/runams

  i=0
  
  for name in `ls  wrfout_d02*`
 
  do
    i=$(( ${i} + 1 ))
    mv $name ens$name
  
  done
 
cp ens* /data1/chen/phinous/FY/WRF/1220231026${hh}/

