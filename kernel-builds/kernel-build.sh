#!/bin/bash
#
# Build a kernel in CI

set -e

# shellcheck disable=SC2086
make ARCH="${ARCH}" CROSS_COMPILE="${CROSS_COMPILE}" ${DEFCONFIG} bengalos.config
make -j"$(nproc)" ARCH="${ARCH}" CROSS_COMPILE="${CROSS_COMPILE}" bindeb-pkg
