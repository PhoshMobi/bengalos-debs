#!/bin/bash
#
# Copyright (C) 2026 Phosh.mobi e.V.
#
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Build a kernel in CI

set -e

function help() {
    cat <<EOF
Build a kernel in CI

Usage:

  CI_COMMIT_TAG=\$(git describe HEAD --match='bengalos/*') $0 [-R] [--rk3399|--sc7280|--sdm670|--sdm845]

  -R : Refetch bengalos config fragment
  --rk3399: Use kernel configs for RK3399 tree
  --sc7280: Use kernel configs for SC7280 tree
  --sdm670: Use kernel configs for SDM670 tree
  --sdm845: Use kernel configs for SDM845 tree

EOF
}

while [ -n "$1" ]; do
  case "$1" in
    -h|-\?|--help)
       help
       exit 0
       ;;
    -R)
       refresh=1
       ;;
    --rk3399)
       DEFCONFIG="defconfig rk3399.config"
       ;;
    --sc7280)
       DEFCONFIG="defconfig sc7280.config"
       ;;
    --sdm670)
       DEFCONFIG="defconfig sdm845.config sdm670.config"
       ;;
    --sdm845)
       DEFCONFIG="defconfig sdm845.config"
       ;;
    *)
       help
       exit 1
       ;;
  esac
  shift
done

ARCH=${ARCH:-arm64}
CROSS_COMPILE=${CROSS_COMPILE:-aarch64-linux-gnu-}

if [ -z "${DEFCONFIG}" ]; then
  echo "DEFCONFIG not set" 1>&2
  exit 1
else
  echo "Using config ${DEFCONFIG}"
fi

if [ -n "$CI_COMMIT_TAG" ]; then
  KDEB_PKGVERSION="${CI_COMMIT_TAG//bengalos\/}"
  export KDEB_PKGVERSION
  echo "Using package version ${KDEB_PKGVERSION}"
else
  echo "Not setting package version"
fi

bengalos_fragment="arch/${ARCH}/configs/bengalos.config"
[ -z "${refresh}" ] || rm -f "${bengalos_fragment}"

# Fetch BengalOS config fragment if missing
if [ ! -f arch/arm64/configs/bengalos.config ]; then
  echo "Fetching BengalOS config fragment to ${bengalos_fragment}…"
  wget -O "${bengalos_fragment}" https://salsa.debian.org/BengalOS-team/bengalos-debs/raw/main/kernel-configs/bengalos.config
fi

# shellcheck disable=SC2086
make ARCH="${ARCH}" CROSS_COMPILE="${CROSS_COMPILE}" ${DEFCONFIG} bengalos.config

localversion=$(sed -n 's/^CONFIG_LOCALVERSION="\(.*\)"/\1/p' .config)
KDEB_SOURCENAME=${KDEB_SOURCENAME:-"linux${localversion}"}
export KDEB_SOURCENAME
echo "Using source package name ${KDEB_SOURCENAME}"

make -j"$(nproc)" ARCH="${ARCH}" CROSS_COMPILE="${CROSS_COMPILE}" bindeb-pkg
