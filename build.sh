#!/bin/bash
set -u
set -e

if [[ ${UID} -ne 0 ]]; then
  echo "Run the script from root account"
  exit 0
fi

ORG=simagotchi
IMAGE_NAME=kernel-builder
TAG=latest
BUILDROOT_PATH="../buildroot"

BUILD_DOCKER=n
BUILD_KERNEL=n
RUN_MENUCONFIG=n
CLEAN_KERNEL=n
COPY_TO_BUILDROOT=n

if [[ $# -eq 0 ]]; then
  echo "$0 docker|build|menuconfig|clean|copy|bash"
  exit 0
fi

function rebuild_docker()
{
  docker rmi ${ORG}/${IMAGE_NAME}:${TAG} || true
  docker build -t ${ORG}/${IMAGE_NAME}:${TAG} .
}

function run_bash()
{
  docker run -it --user 1000:1000 --rm -v $(pwd)/output:/out -v $(pwd)/linux:/src -w /src ${ORG}/${IMAGE_NAME}:${TAG} bash
}

function run_menuconfig()
{
  docker run -it --user 1000:1000 --rm -v $(pwd)/linux:/src -w /src ${ORG}/${IMAGE_NAME}:${TAG} ./menuconfig.sh
}

function run_build()
{
  [[ -e "output" ]] && rm -r output
  mkdir -p output && chown 1000:1000 output
  docker run --rm --user 1000:1000 -v $(pwd)/output:/out -v $(pwd)/linux:/src -w /src ${ORG}/${IMAGE_NAME}:${TAG} ./build.sh
}

function run_clean()
{
  docker run -it --rm --user 1000:1000 -v $(pwd)/linux:/src -w /src ${ORG}/${IMAGE_NAME}:${TAG} make mrproper
}

function copy_to_buildroot()
{
  cp output/kernel.itb ${BUILDROOT_PATH}/board/simagotchi/kernel.itb
  [[ -e ${BUILDROOT_PATH}/board/simagotchi/rootfs_overlay/ ]] || mkdir -p ${BUILDROOT_PATH}/board/simagotchi/rootfs_overlay/
  rm -rf ${BUILDROOT_PATH}/board/simagotchi/rootfs_overlay/lib/modules || true
  rm -rf ${BUILDROOT_PATH}/board/simagotchi/rootfs_overlay/lib/firmware || true
  cp -r output/modules/* ${BUILDROOT_PATH}/board/simagotchi/rootfs_overlay/
}

function process_args()
{
  while [ $# -gt 0 ]; do
    echo $1
    case $1 in
      docker)
        BUILD_DOCKER=y
        shift 1
      ;;
      clean)
        CLEAN_KERNEL=y
        shift 1
        ;;
      build)
        BUILD_KERNEL=y
        COPY_TO_BUILDROOT=y
        shift 1
      ;;
      menuconfig)
        RUN_MENUCONFIG=y
        shift 1
      ;;
      bash)
        run_bash
        shift 1
      ;;
      dts)
        sudo -u sergey nvim linux/arch/arm/boot/dts/rv1106-simagotchi-maxsim.dts
        exit 0
      ;;
      copy)
        COPY_TO_BUILDROOT=y
        shift 1
      ;;
    esac
  done
}


process_args $*

docker image inspect ${ORG}/${IMAGE_NAME}:${TAG} >/dev/null 2>&1
[[ $? -eq 0 ]] || BUILD_DOCKER=y

[[ "${BUILD_DOCKER}" = "y" ]] && rebuild_docker
[[ "${CLEAN_KERNEL}" = "y" ]] && run_clean
[[ "${RUN_MENUCONFIG}" = "y" ]] && run_menuconfig
[[ "${BUILD_KERNEL}" = "y" ]] && run_build
[[ "${COPY_TO_BUILDROOT}" = "y" ]] && copy_to_buildroot

