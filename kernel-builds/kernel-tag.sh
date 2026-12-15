#!/bin/bash
#
# Create a kernel tag based on the kernel release and the current date Use this
# after syncing our kernel trees with upstream.

KVER=$(make -s kernelversion)
DATE=$(date +%Y%m%d)

while [ -n "$1" ]; do
  case "$1" in
    -s)
      shift
      SUFFIX=".$1"
      ;;
    "--")
      shift
      break
      ;;
    *)
      echo "Illegal option $1"
      exit 1
      ;;
  esac
  shift
done

VERSION="${KVER}-bengalos.${DATE}${SUFFIX}"
echo "Tagging $VERSION"

# shellcheck disable=SC2068
git tag -s -m "BengalOS kernel ${VERSION}" "bengalos/${VERSION}" $@
