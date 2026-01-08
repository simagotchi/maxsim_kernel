#!/bin/bash
MODULES_PATH=/out/modules
set -e

# Build the kernel
make simagotchi_defconfig
make -j$(nproc --all)

# Copy files to output
cp arch/arm/boot/zImage /out
cp arch/arm/boot/dts/rv1106-simagotchi-maxsim.dtb /out

# Install modules
[[ -e ${MODULES_PATH} ]] && rm -rf ${MODULES_PATH}
make INSTALL_MOD_PATH=${MODULES_PATH} modules_install
KERNEL_NAME=$( ls -1 ${MODULES_PATH}/lib/modules | head -n 1 )
echo Kernel version ${KERNEL_NAME}
cp Module.symvers ${MODULES_PATH}/lib/modules/${KERNEL_NAME}/Module.symvers
rm ${MODULES_PATH}/lib/modules/${KERNEL_NAME}/build
rm ${MODULES_PATH}/lib/modules/${KERNEL_NAME}/source
ln -s /usr/src/linux ${MODULES_PATH}/lib/modules/${KERNEL_NAME}/build
ln -s /usr/src/linux ${MODULES_PATH}/lib/modules/${KERNEL_NAME}/source

# Create FIT image
cp kernel.its /out
cd /out
mkimage -f kernel.its -E -p 0x800 kernel.itb
rm kernel.its
