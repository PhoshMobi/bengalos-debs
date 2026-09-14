#!/bin/bash
#
# Build a kernel in CI

set -e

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
