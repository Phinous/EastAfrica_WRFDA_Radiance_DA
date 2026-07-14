export PATH="/data/lsf/9.1/linux2.6-glibc2.3-x86_64/etc:/data/lsf/9.1/linux2.6-glibc2.3-x86_64/bin:/usr/local/bin:/usr/bin:/usr/local/sbin:/usr/sbin:$HOME/.local/bin:$HOME/bin"

export LIB_DIR=/data1/chen/phinous/FY/model
export TAR_DIR=/data1/chen/phinous/FY/tarfiles
export SRC_DIR=${LIB_DIR}/src
export INSTALL_DIR=${LIB_DIR}
export NETCDF=$LIB_DIR
export CC=gcc
export CXX=g++
export FC=gfortran
export FCFLAGS=-m64
export F77=gfortran
export F90=gfortran
export FFLAGS=-m64
export NETCDF=$LIB_DIR
export JASPERLIB=$LIB_DIR/lib
export JASPERINC=$LIB_DIR/include
export LDFLAGS=-L$LIB_DIR/lib
export CPPFLAGS=-I$LIB_DIR/include
export LD_LIBRARY_PATH=${LIB_DIR}/src/wgrib2/grib2/lib:${LIB_DIR}/rttov/lib:${LD_LIBRARY_PATH}
export PATH=${LIB_DIR}/bin:$PATH
export HDF5=${LIB_DIR}
export RTTOV=${LIB_DIR}/src/rttov121
export NCEPLIBS_DIR=${LIB_DIR}/NCEPLIBS
TMOUT=600000
export TMOUT
### WRF
export WRF_DIR=/data/chen/phinous/FY/WRF
export Software=/data/public/Software
###WRFDA
export WRFDA_DIR=${LIB_DIR}/WRFDA
#export WRFDA_DIR=${env_path}/FY/WRFDA

export NCARG_ROOT=$Software/ncl/6.5.0
export PATH=$NCARG_ROOT/bin:$PATH
###Netcdf
export NETCDF_LIB=$NETCDF/lib
export NETCDF_INC=$NETCDF/include
export MANPATH=$NETCDF/share/man
export PATH=$NETCDF/bin:$PATH
export WRF_EM_CORE=1

###Grib2
export GRIB2=$Software/grib2/gnu
export JASPERLIB=$GRIB2/lib
export JASPERINC=$GRIB2/include
export LDFLAGS=-L$GRIB2/lib
export CPPFLAGS=-I$GRIB2/include
export LD_LIBRARY_PATH=$GRIB2/lib:$LD_LIBRARY_PATH
export LD_LIBRARY_PATH=$NETCDF/lib:$LD_LIBRARY_PATH
export LD_LIBRARY_PATH=${HDF5}/lib:$LD_LIBRARY_PATH


export PATH="${LIB_DIR}"/bin:.:"$PATH"
export CXXFLAGS=-I"${LIB_DIR}"/include
export LD_LIBRARY_PATH=${LIB_DIR}/lib:${LD_LIBRARY_PATH}
export BUFR=1
export CRTM=1
export LD_LIBRARY_PATH=${LIB_DIR}/src/wgrib2/grib2/lib:${LD_LIBRARY_PATH}
export GRIB2CLIB_NAME=-lgrib2c
export CXXFLAGS=-I"${LIB_DIR}"/include
export LD_LIBRARY_PATH=${LIB_DIR}/lib:${LIB_DIR}/rttov/lib:${LD_LIBRARY_PATH}
export HDF5=$LIB_DIR
export LDFLAGS="${LDFLAGS} -Wl,-rpath,${LIB_DIR}/lib:${MET_NETCDF}/lib:${MET_HDF5}/lib:${MET_BUFRLIB}:${MET_GRIB2CLIB}:${MET_PYTHON}/lib:${LIB_JASPER}:${LIB_LIBPNG}:${LIB_Z}"


#==============================================================================================================


#TRASH

export trash_path=/home/chen/phinous/.trash
mkdir -p $trash_path
alias rm=trash
alias r=trash
alias rl='ls ${trash_path}'
alias ur=undelfile
undelfile()
{
mv -i ${trash_path}/$@ ./
}
trash()
{
mv $@ ${trash_path}
}
cleartrash()
{
read -p "clear sure?[n]" confirm
[ $confirm == 'y' ] || [ $confirm == 'Y' ]  && /bin/rm -rf ${trash_path}/*
}


alias s4cut=s4Remove
s4Remove()
{
export s4name_org=$@
s4name_new=${s4name_org%\.*}_noedge.png
convert -trim +repage $s4name_org $s4name_new && rm $s4name_org
}


#============================================================================================================
#INTERFACE

# Edited by Phinous
# PS1="\[\033[1;36m\]\u\[\033[1;32m\][\w]\[\033[1;33m\]->\[\033[0m\]"
get_ps1()
{
Date=$(date +%F)
Time=$(date -R | cut -c 18-25 |sed 's/,//')

dn=$(ls -l | grep ^d | wc -l);fn=$(expr $(ls | wc -l) - ${dn})

PS1="\342\224\214[\[\e[1;32m\]${Date}   ${space}${Time}\[\e[00m\]]\n\
\342\224\234[\[\e[1;34m\]${dn}\[\e[00m\]+${fn}][\[\e[1;34m\]\w\[\e[00m\]]\n\
\342\224\224[${debian_chroot:+($debian_chroot)}\[\e[1;33m\]\u@\h \[\e[00m\]]\[\e[5;35m\]->>\[\e[0;37m\] "
}
PROMPT_COMMAND=get_ps1

echo "PATH:!!!!!!!!"




