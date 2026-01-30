#!/bin/bash
source build.env
make ${DEFCONFIG}
make menuconfig

cp .config arch/arm/configs/${DEFCONFIG}
