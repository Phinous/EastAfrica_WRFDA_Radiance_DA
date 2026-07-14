#!/bin/bash

source ./setup_env.sh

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



















