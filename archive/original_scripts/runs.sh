cd /data1/chen/phinous/FY/WRF/run

mpirun -np 115 ./wrf.exe > /dev/null 2>&1 &

cd /data1/chen/phinous/FY/WRF/runams

mpirun -np 115 ./wrf.exe > /dev/null 2>&1 &

cd /data1/chen/phinous/FY/WRF/runens

mpirun -np 115 ./wrf.exe > /dev/null 2>&1 &

cd /data1/chen/phinous/FY/WRF/

ls

exit
