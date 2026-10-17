#!/bin/bash
#
# Build a kernel in CI

set -e

function help() {
    cat <<EOF
Build a kernel in CI

Usage:

  CI_COMMIT_TAG=\$(git describe HEAD --match='bengalos/*') CROSS_COMPILE=aarch64-linux-gnu- DEFCONFIG="defconfig sdm845.config" ARCH=arm64 $0
EOF
}

while [ -n "$1" ]; do
  case "$1" in
    -h|-\?|--help)
       help
       exit 0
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
fi

if [ -n "$CI_COMMIT_TAG" ]; then
  KDEB_PKGVERSION="${CI_COMMIT_TAG//bengalos\/}"
  export KDEB_PKGVERSION
  echo "Using package version ${KDEB_PKGVERSION}"
else
  echo "Not setting package version"
fi

# shellcheck disable=SC2086
make ARCH="${ARCH}" CROSS_COMPILE="${CROSS_COMPILE}" ${DEFCONFIG} bengalos.config
make -j"$(nproc)" ARCH="${ARCH}" CROSS_COMPILE="${CROSS_COMPILE}" bindeb-pkg
