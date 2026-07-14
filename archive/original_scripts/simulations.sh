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

elif [[ dy1 -lt 9 ]]; then
day1=0$(( $dy1))
day2=0$(( $dy1 + 1 ))
day3=0$(( $dy1 + 2 ))
day4=0$(( $dy1 + 3 ))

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
###########################################################################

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

day1=0$(( $dy1))

###########################################################################
 

sleep 5

export home_path=/data1/chen/phinous/FY
export WRFDA_DIR=${home_path}/WRFDA
export BUILD_DIR=${home_path}/WRFDA/var/build
export WPS_DIR=${home_path}/WPS
export WRF_DIR=${home_path}/WRF/run
 ######################################################## ########################################################

#                           3. RUNNING THE MODEL: CNTRL

###################################################################################################

cd /data1/chen/phinous/FY/WRF/run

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
 
cp cntrl* ../002023110800

###################################################################################################

###################################################################################################

#                           3. RUNNING THE MODEL: FY

###################################################################################################



###################################################################################################

#                            5. RUNNING THE MODEL: ENSEMBLE

###################################################################################################

cd /data1/chen/phinous/FY/WRF/runens

  i=0
  
  for name in `ls  wrfout_d01*`
 
  do
    i=$(( ${i} + 1 ))
    mv $name ens$name
  done

cd /data1/chen/phinous/FY/WRF/runens

  i=0
  
  for name in `ls  wrfout_d02*`
 
  do
    i=$(( ${i} + 1 ))
    mv $name ens$name
  
  done
 
cp ens* ../002023110800

###################################################################################################

###################################################################################################

cd /data1/chen/phinous/FY/WRF/runams

  i=0
  
  for name in `ls  wrfout_d01*`
 
  do
    i=$(( ${i} + 1 ))
    mv $name ams$name
  done

cd /data1/chen/phinous/FY/WRF/runfy

  i=0
  
  for name in `ls  wrfout_d02*`
 
  do
    i=$(( ${i} + 1 ))
    mv $name fy$name
  
  done
 
cp fy* ../002023110800

###################################################################################################

###################################################################################################

###################################################################################################
