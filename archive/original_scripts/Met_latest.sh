#!/bin/bash -e
export BIN_DIR=/data1/chen/phinous
export UPP_DIR=/data/public/app/UPPV4.1
export WORK_DIR=$BIN_DIR/met-tutorial
export START_DATE=2021091000
export RUN_HOUR=12
export INTERVAL=6
export WRFOUT_DA_PATH=$BIN_DIR/model/results
export WRFOUT_NODA_PATH=$BIN_DIR/model/results
export COMPARISON_PATH=/data/public/Data/fnl
export MET_ROOT=/data/public/app/met-10.0.0
#-----------------------------------------------------------------
export  START_TIME=`${BIN_DIR}/advance_cymdh ${START_DATE} +0h -w`
export  START_YEAR=`echo ${START_TIME}|cut -c1-4`
export  START_MONTH=`echo ${START_TIME}|cut -c6-7`
export  START_DAY=`echo ${START_TIME}|cut -c9-10`
export  START_HOUR=`echo ${START_TIME}|cut -c12-13`
export  START_MINUTE=`echo ${START_TIME}|cut -c15-16`
export  START_SECOND=`echo ${START_TIME}|cut -c18-19`
export  END_TIME=`${BIN_DIR}/advance_cymdh ${START_DATE} +${RUN_HOUR}h -w`
export  END_YEAR=`echo ${END_TIME}|cut -c1-4`
export  END_MONTH=`echo ${END_TIME}|cut -c6-7`
export  END_DAY=`echo ${END_TIME}|cut -c9-10`
export  END_HOUR=`echo ${END_TIME}|cut -c12-13`
export  END_MINUTE=`echo ${END_TIME}|cut -c15-16`
export  END_SECOND=`echo ${END_TIME}|cut -c18-19`

export  UPP_OPTION=true
export  MET_OPTION=false
export  REGRID_OPTION=false
#------------------------------------------------------------------
if [ ! -d $WORK_DIR  ]; then mkdir -p $WORK_DIR; fi
cd $WORK_DIR
if [ ! -d wrfprd  ];        then mkdir wrfprd; fi
if [ ! -d postprd  ];       then mkdir postprd; fi
if [ ! -d parm  ];          then mkdir parm; fi
if [ ! -d diag  ];          then mkdir diag; fi
if [ ! -d diag_noda  ];     then mkdir diag_noda; fi
if [ ! -d obsprd  ];        then mkdir obsprd; fi
if [ ! -d wrfprd_noda ];    then mkdir wrfprd_noda; fi
if [ ! -d wrfgrib  ];       then mkdir wrfgrib; fi
if [ ! -d wrfgrib_noda ];   then mkdir wrfgrib_noda; fi
rm ./wrfprd/*
rm ./wrfprd_noda/*
rm ./obsprd/*
ln -sf $WRFOUT_DA_PATH/$START_DATE/wrfout_* wrfprd/ # 链接wrfout
ln -sf $WRFOUT_NODA_PATH/$START_DATE/wrfout_* wrfprd_noda/ # 链接wrfout
ln -sf $COMPARISON_PATH/$START_YEAR/$START_YEAR$START_MONTH/* obsprd/   # 链接era5
if [ ! -e parm/postxconfig-NT-WRF.txt  ]; then  cp $UPP_DIR/parm/postxconfig-NT-WRF.txt parm/; fi # 拷贝控制文件
if [ ! -e parm/params_grib2_tbl_new  ]; then  cp $UPP_DIR/parm/params_grib2_tbl_new parm/; fi # 拷贝 grib2 表
if [ ! -e run_unipost ]; then  cp $UPP_DIR/scripts/run_unipost ./run_unipost; fi # 拷贝默认脚本
if [ $UPP_OPTION = true ]; then
    sed -i "/^set -x/c set -x" run_unipost
    sed -i "/export DOMAINPATH=/c export DOMAINPATH=$WORK_DIR" run_unipost
    sed -i "/export UNIPOST_HOME=/c export UNIPOST_HOME=$UPP_DIR" run_unipost
    sed -i "/export startdate=/c export startdate=$START_DATE" run_unipost # 设置预报的开始时间，格式YYYYMMDDHH
    sed -i "/export fhr=/c export fhr=00" run_unipost # 第一个被处理的预报时间，例如 00
    sed -i "/export lastfhr=/c export lastfhr=$RUN_HOUR" run_unipost # 最后一个被处理的预报时间，例如12，24，36，48？
    sed -i "/export incrementhr=/c export incrementhr=$INTERVAL" run_unipost # 预报间隔
    sed -i "/export domain_list/c export domain_list='d01'" run_unipost # 评估区域，可选 d01 d02 d03 ...
    sed -i "/export modelDataPath=/c export modelDataPath=$WORK_DIR/wrfprd" run_unipost
    ./run_unipost
    mv ${WORK_DIR}/postprd/WRFPRS_*  ${WORK_DIR}/wrfgrib/
    sed -i "/export modelDataPath=/c export modelDataPath=$WORK_DIR/wrfprd_noda" run_unipost
    ./run_unipost
    mv ${WORK_DIR}/postprd/WRFPRS_*  ${WORK_DIR}/wrfgrib_noda/
fi
if [ ! -e $WORK_DIR/GridStatConfig_default  ]; then  cp $MET_ROOT/share/met/config/GridStatConfig_default . ; fi
export INTERVAL_TEMP=0
export DATE_TEMP=$START_DATE
while [[ $INTERVAL_TEMP -le $RUN_HOUR ]]; do
    INTERVAL_TEMP=`printf "%02d\n" ${INTERVAL_TEMP}`
    if [ $MET_OPTION = true ]; then
        grid_stat wrfgrib/WRFPRS_d01.$INTERVAL_TEMP obsprd/$DATE_TEMP.grib GridStatConfig_default # 评估00时预报
        mv grid_stat*.txt ${DATE_TEMP}_${INTERVAL_TEMP}.txt
        mv ${DATE_TEMP}_${INTERVAL_TEMP}.txt diag/
        grid_stat wrfgrib_noda/WRFPRS_d01.$INTERVAL_TEMP obsprd/$DATE_TEMP.grib GridStatConfig_default # 评估00时预报
        mv grid_stat*.txt ${DATE_TEMP}_${INTERVAL_TEMP}.txt
        mv ${DATE_TEMP}_${INTERVAL_TEMP}.txt diag_noda/
        rm grid_stat*
    fi
    if [ $REGRID_OPTION = true ]; then
        ${BIN_DIR}/script/called/regrid.sh
        mv ${DATE_TEMP}_${INTERVAL_TEMP}.nc ./regrid2wrfout
    fi
    export  DATE_TEMP=`${BIN_DIR}/advance_cymdh ${DATE_TEMP} +${INTERVAL}h`
    export  INTERVAL_TEMP=`expr $INTERVAL_TEMP + $INTERVAL`
done
