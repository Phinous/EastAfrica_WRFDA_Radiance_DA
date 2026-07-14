#!/bin/ksh
#########################################################################
# Script: da_rad_diags.ksh  (radiance time-series diagnostics)
#
#!/bin/bash
#####################################
####For ALL PBS RUN

export home_path=/data1/chen/phinous/FY
export WRFDA_DIR=${home_path}/WRFDA
export BUILD_DIR=${home_path}/WRFDA/var/build
export WPS_DIR=${home_path}/WPS
export WRF_DIR=${home_path}/WRF/run
#           cd /data1/chen/phinous/FY/FengYun_Satellites

 year=2023
 month=11
 
###########################################################################
 
#take input from user and calculate sum.
read -p "Enter First Date: " dy1
read -p "Enter Min. Analysis Month: " monthy
read -p "Enter Analysis hour: " analhr


if [[ dy1 == 1 ]]; then
day1=0$(( $dy1))
day2=0$(( $dy1 + 1 ))
day3=0$(( $dy1 + 2 ))
day4=0$(( $dy1 + 3 ))

elif [[ dy1 -lt 7 ]]; then
day1=0$(( $dy1))
day2=0$(( $dy1 + 1 ))
day3=0$(( $dy1 + 2 ))
day4=0$(( $dy1 + 3 ))

elif [[ dy1 == 7 ]]; then
day1=0$(( $dy1))
day2=0$(( $dy1 + 1 ))
day3=0$(( $dy1 + 2 ))
day4=$(( $dy1 + 3 ))

elif [[ dy1 == 8  ]]; then
day1=0$(( $dy1))
day2=0$(( $dy1 + 1 ))
day3=$(( $dy1 + 2 ))
day4=$(( $dy1 + 3 ))

elif [[ dy1 == 9 ]]; then
day1=0$(( $dy1))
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






if [ $dy1 = 1 ]; then

day0=$(($dy1 + 30 ))

elif [ $dy1 -lt 11 ]; then

day0=0$(($dy1 - 1))

else

day0=$(( $dy1 - 1 ))

fi













############################################################################

if [ $monthy -lt 10 ]; then

 month0=0$monthy

 else
 
 month0=$monthy

fi

###########################################################################


if [ $analhr -lt 10 ]; then

 hh=0$analhr

 else
 
 hh=$analhr

fi

###########################################################################
 
START_DATE=${year}-${month}-${day1}_${hh}
echo Start Date: $START_DATE
DATE=${START_DATE}
END_DATE=${year}-${month}-${day2}_${hh}
echo End Date: $END_DATE

echo time_window_min: "${year}-${month0}-${day0}_22:00:00.0000",
echo analysis_date:   "${START_DATE}:00:00.0000",
echo time_window_max: "${year}-${month}-${day1}_02:00:00.0000",

sleep 20

export home_path=/data1/chen/phinous/FY
export WRFDA_DIR=${home_path}/WRFDA
export BUILD_DIR=${home_path}/WRFDA/var/build
export WPS_DIR=${home_path}/WPS
export WRF_DIR=${home_path}/WRF/run
 ########################################################
#
# Description:
#
### Data processing:
#
# input files: (1)  namelist.da_rad_diags
#                   &record1
#                    nproc = 16   (the proc numbers WRF-Var used)
#                    instid = 'noaa-17-amsub', 'dmsp-16-ssmis'  (inst names)
#                    file_prefix = "inv"       (either "inv", or "oma")
#                    start_date = '2005082000'
#                    end_date   = '2005083018'
#                    cycle_period  = 6
#                   /
#              (2) inv_* or oma_* from WRF-Var
#                  (note: da_rad_diags.f90 expects the files are in the date directory
#                   in the program working directory, therefore, it's necessary to link
#                   or copy inv_* or oma_* to the required dirctory structure.)
#
### plotting                   
#
# plot_rad_diags.ncl is the main NCL script.
# A date advancing NCL script, advance_cymdh.ncl, is loaded in plot_rad_diags.ncl.
#
#set -x
#---------------------------------------------------------------------
# user-defined options
#---------------------------------------------------------------------
#
export START_DATE=2023110100
export END_DATE=2023110100

cd /data1/chen/phinous/FY/draw

mkdir ${year}${month}${day1}${hh}

cd ${year}${month}${day1}${hh}

cp /data1/chen/phinous/FY/FengYun_Satellites/* .

cp -f /data1/chen/phinous/FY/WRF/00${year}${month}${day1}${hh}/wrfinput_d01 ./fg

export CYCLE_PERIOD=12
#
export NUM_PROCS=115  # number of processors used in running WRF-Var
export WRFVAR_DIR=/data1/chen/phinous/FY/WRFDA
export BUILD_DIR=${WRFVAR_DIR}/var/da
export VAR_RUN_DIR1=/data1/chen/phinous/FY/FengYun_Satellites

export FGFILE=/data1/chen/phinous/FY/WRF/00${year}${month}${day1}${hh}/fg

#
export DIAG_RUN_DIR=/data1/chen/phinous/FY/draw
export FILE_PREFIX=01_oma    # or oma

# set -A INSTIDS noaa-15-amsua noaa-15-amsub noaa-16-amsua noaa-16-amsub
# set -A INSTIDS fy4-1-agri fy4-1-giirs
set -A INSTIDS noaa-18-amsua noaa-19-amsua 
#set -A INSTIDS eos-2-airs noaa-15-amsua noaa-15-amsub noaa-16-amsua noaa-16-amsub noaa-16-hirs noaa-17-amsub noaa-18-amsua  noaa-18-hirs noaa-18-mhs
#
export LINK_DATA=true   # link inv* or oma* files in wrfvar/working directory to be in $DIAG_RUN_DIR/$DATE
export PROC_DATA=true   # collect and convert ascii files to netcdf files
export PROC_PLOT=true   # make plots
#
# environment variables to be passed to the plotting NCL script
#
export OUT_TYPE=pdf            # ncgm, pdf (pdf will be much slower than ncgm and 
                                #            generate huge output if plots are not splitted)
                                # pdf will generated plots in higher resolution
export PLOT_STATS_ONLY=false
export PLOT_OPT=all        # all, sea_only, land_only
export PLOT_QCED=true           # true, false.
export PLOT_HISTO=true         # true, false. switch for histogram plot
export PLOT_SCATT=true          # true, false. switch for scatter plot
export PLOT_EMISS=true         # true, false. switch for emissivity plot
export PLOT_SPLIT=false         # true, false. Set true to plot one frame in one file.
export PLOT_CLOUDY=false        # true, false. If plotting cloudy points.
                                # cloudy points are defined by the following 
                                # PLOT_CLOUDY_OPT, CLWP_VALUE, SI_VALUE settings.
if $PLOT_CLOUDY; then           # setup cloudy criteria
   export PLOT_CLOUDY_OPT=si    # clwp (cloud liquid water path from model), 
                                # si (scatter index from obs, only amsua, amsub and mhs)
                                # si_clwp
   export CLWP_VALUE=0.2        # only plot points with clwp >= clwp_value (when clwp_value > 0)
                                #                       clwp >  clwp_value (when clwp_value = 0)
   export SI_VALUE=3.0
fi

export DATDIR=$DIAG_RUN_DIR/    # the tailing / is necessary
export PLOTDIR=$DIAG_RUN_DIR/   # the tailing / is necessary
#
# set up mapping info for plotting
#
# for typical application, just set the following
# 3 variables to let the scripts extract mapping info
# from the first-guess file used in WRF-Var

export MAPINFO_FROM_FILE=true   # true, false
export SUBDOMAIN=true          # true, false

if ! $MAPINFO_FROM_FILE; then   # MAPINFO_FROM_FILE=false
#
# manually set the plotting area here
#
   if ! $SUBDOMAIN; then  # SUBDOMAIN=false, the map is bounded by corner points
      export MAP_PROJ=3     # for now, only 1 (lambert) or 3 (mercator)
      if [[ $MAP_PROJ == 1 ]]; then
         export TRUELAT1=30.
         export TRUELAT2=60.
         export STAND_LON=-98.
      fi
      export LAT_LL=-5  # Lower-Left corner latitude
      export LON_LL=90    # Lower-Left corner longitude
      export LAT_UR=45    # Upper-Right corner latitude
      export LON_UR=140    # Upper-Right corner longitude
   else   # SUBDOMAIN = True, map is defined by lat/lon box 
      export MAXLAT=30
      export MINLAT=10
      export MAXLON=125
      export MINLON=105
   fi
else   # MAPINFO_FROM_FILE = true
   export MAP_PROJ=$(ncdump -h $FGFILE | grep "MAP_PROJ =" | awk '{print $3}')
   if $SUBDOMAIN; then
      if [[ $MAP_PROJ == 1 ]]; then
         export MAPINFO_FROM_FILE=false # subdomain has to be a latlon box
                                        # Lambert projection (MAP_PROJ=1)
                                        # can not be used to set a subdomain.
                                        # MAXLAT, MINLAT, MAXLON, MINLON have
                                        # to be set.
         export MAXLAT=20.0
         export MINLAT=-20.5
         export MAXLON=53.0
         export MINLON=20.0
      fi
   fi
fi
#
#---------------------------------------------------------------------
# linking inv/oma data to be in the form required by the data processing program
# for example, 2005082700/inv*
#---------------------------------------------------------------------
#
if $LINK_DATA; then
   DATE=$START_DATE
   while [[ $DATE -le $END_DATE ]]; do
      if [[ ! -d $DIAG_RUN_DIR/$DATE ]]; then
         mkdir -p $DIAG_RUN_DIR/$DATE
      fi
      cd $DIAG_RUN_DIR/$DATE
      ln -sf $VAR_RUN_DIR1/$DATE/$FILE_PREFIX* .
      DATE=$($BUILD_DIR/da_advance_time.exe $DATE $CYCLE_PERIOD)
   done
fi

cd $DIAG_RUN_DIR
#
#---------------------------------------------------------------------
# inv/oma data processing section
#---------------------------------------------------------------------
#
if $PROC_DATA; then
   ln -sf $BUILD_DIR/da_rad_diags.exe ./da_rad_diags.exe
#
# create namelist
#
   n=0
   INSTID=''
   for instID in ${INSTIDS[*]}; do
      let n=$n+1
      INSTID=" ${INSTID} '${instID}', "
   done

   if [[ -e namelist.da_rad_diags ]]; then
      rm -f namelist.da_rad_diags
   fi
   cat > namelist.da_rad_diags << EOF
&record1
nproc = ${NUM_PROCS}
instid = ${INSTID}
file_prefix = '$FILE_PREFIX'
start_date = '$START_DATE'
end_date   = '$END_DATE'
cycle_period  = $CYCLE_PERIOD
/
EOF
#
# run the format convertor
#
   ./da_rad_diags.exe

fi
#
#---------------------------------------------------------------------
# plot
#---------------------------------------------------------------------
#
ln -sf $WRFVAR_DIR/var/graphics/ncl/advance_cymdh.ncl ./advance_cymdh.ncl
if [ ! -e ./plot_rad_diags.ncl  ]; then
cp -p $WRFVAR_DIR/var/graphics/ncl/plot_rad_diags.ncl ./plot_rad_diags.ncl
fi

if $PROC_PLOT; then
   if $MAPINFO_FROM_FILE; then
      export MAP_PROJ=$(ncdump -h $FGFILE | grep "MAP_PROJ =" | awk '{print $3}')
      export TRUELAT1=$(ncdump -h $FGFILE | grep "TRUELAT1 =" | awk '{print $3}')
      export TRUELAT2=$(ncdump -h $FGFILE | grep "TRUELAT2 =" | awk '{print $3}')
      export STAND_LON=$(ncdump -h $FGFILE | grep "STAND_LON =" | awk '{print $3}')
      export CEN_LON=$(ncdump -h $FGFILE | grep "CEN_LON =" | awk '{print $3}')
      export CEN_LAT=$(ncdump -h $FGFILE | grep "CEN_LAT =" | awk '{print $3}')
   fi
   for instID in ${INSTIDS[*]}; do    # loop for instruments
      export INSTRUMENT=$instID
      ncl plot_rad_diags.ncl
   done
fi

exit
