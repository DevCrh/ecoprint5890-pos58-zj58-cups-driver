#!/bin/sh
set -e

echo "Building DevCrh EcoPrint ECO-5890 CUPS driver"
echo "--------------------------------------"

rm -rf build
mkdir build
cd build

cmake ..
make
