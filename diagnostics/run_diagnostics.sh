#!/bin/bash
#
# WRFDA Radiance Assimilation Diagnostics
# East Africa LAM
# Built by Phinous 
#

set -e


###############################################
# Experiment configuration
###############################################

year=2023
month=11


###############################################
# User input
###############################################

read -p "Enter forecast date (DD): " day1
read -p "Enter analysis cycle (UTC): " hh


day1=$(printf "%02d" ${day1})
hh=$(printf "%02d" ${hh})


cycle=${year}${month}${day1}${hh}


echo "Running diagnostics for ${cycle}"


###############################################
# Directory configuration
###############################################

root_dir=root_dir=$(cd "$(dirname "$0")/.." && pwd)

data_dir=/media/nwp/PHINOUS/DATA

product_dir=${root_dir}/products/${cycle}

sat_dir=${root_dir}/diagnostics/FengYun_Satellites/${cycle}



###############################################
# Prepare output directory
###############################################

mkdir -p ${product_dir}

rm -f ${product_dir}/*



###############################################
# Prepare satellite radiance diagnostics input
###############################################

mkdir -p ${sat_dir}


if [ -d ${data_dir}/${hh}${year}${month}${day1}${hh}/fy1 ]; then

cp ${data_dir}/${hh}${year}${month}${day1}${hh}/fy1/* \
${sat_dir}/

fi



###############################################
# Prepare first guess field
###############################################

if [ -f ${data_dir}/${hh}${year}${month}${day1}${hh}/wrfinput_d01 ]; then

cp ${data_dir}/${hh}${year}${month}${day1}${hh}/wrfinput_d01 \
${sat_dir}/fg

fi



###############################################
# ERA5 precipitation verification
###############################################



ncl diagnostics/ncl/12_24h.ncl



###############################################
# Archive diagnostic products
###############################################

cp ERA5_T+12+24h.pdf ${product_dir}/

###############################################
# Archive diagnostic products
###############################################

if [ -f ERA5_T+12+24h.pdf ]; then

cp ERA5_T+12+24h.pdf ${product_dir}/

fi

echo "Diagnostics completed: ${product_dir}"
