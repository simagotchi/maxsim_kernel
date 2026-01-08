#!/bin/sh
make simagotchi_defconfig
make menuconfig

cp .config arch/arm/configs/simagotchi_defconfig
