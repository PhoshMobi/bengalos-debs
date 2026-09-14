#!/bin/bash
#
# Create a kernel tag based on the kernel release and the current date Use this
# after syncing our kernel trees with upstream.

KVER=$(make -s kernelversion)
DATE=$(date +%Y%m%d)

VERSION="${KVER}-bengalos.${DATE}"

echo "Tagging $VERSION"

git tag -s -m "BengalOS kernel ${VERSION}" "bengalos/${VERSION}"
