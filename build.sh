#!/bin/sh
set -eu
cd "$(dirname "$0")"

: "${THEOS:?Set THEOS to a compatible Theos toolchain first}"

make clean
make package FINALPACKAGE=1
