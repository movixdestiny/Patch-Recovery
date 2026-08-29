#!/bin/bash

set -e

echo "========================================"
echo "START"
echo "========================================"

echo "Current directory:"
pwd

echo
echo "Repository files:"
ls -lah

if [ ! -f "../r.img" ] && [ ! -f "r.img" ]; then
    echo "ERROR: r.img not found."
    exit 1
fi

# We are initially in repository root
if [ -f "r.img" ]; then
    RIMG="$(pwd)/r.img"
else
    RIMG="$(pwd)/../r.img"
fi

echo
echo "r.img:"
ls -lh "$RIMG"

echo
echo "r.img size:"
stat -c "%s bytes" "$RIMG"

echo
echo "========================================"
echo "UNPACK"
echo "========================================"

rm -rf unpack
mkdir unpack
cd unpack

../magiskboot unpack "$RIMG"

echo
echo "Files after unpack:"
ls -lah

echo
echo "========================================"
echo "RAMDISK"
echo "========================================"

ramdisk="ramdisk.cpio"

if [ -f vendor_ramdisk/recovery.cpio ]; then
    ramdisk="vendor_ramdisk/recovery.cpio"
elif [ -f vendor_ramdisk_recovery.cpio ]; then
    ramdisk="vendor_ramdisk_recovery.cpio"
fi

echo "Selected ramdisk:"
echo "$ramdisk"

if [ ! -f "$ramdisk" ]; then
    echo "ERROR: Ramdisk not found."
    exit 1
fi

echo
echo "Ramdisk size BEFORE:"
stat -c "%s bytes" "$ramdisk"

echo
echo "========================================"
echo "EXTRACT"
echo "========================================"

../magiskboot cpio "$ramdisk" extract

echo
echo "Recovery binary:"
ls -lh system/bin/recovery

echo
echo "Recovery binary size:"
stat -c "%s bytes" system/bin/recovery

echo
echo "========================================"
echo "PATCH"
echo "========================================"

set +e
../magiskboot hexpatch system/bin/recovery e10313aaf40300aa6ecc009420010034 e10313aaf40300aa6ecc0094
../magiskboot hexpatch system/bin/recovery eec3009420010034 eec3009420010035
../magiskboot hexpatch system/bin/recovery 3ad3009420010034 3ad3009420010035
../magiskboot hexpatch system/bin/recovery 50c0009420010034 50c0009420010035
../magiskboot hexpatch system/bin/recovery 080109aae80000b4 080109aae80000b5
../magiskboot hexpatch system/bin/recovery 20f0a6ef38b1681c 20f0a6ef38b9681c
../magiskboot hexpatch system/bin/recovery 23f03aed38b1681c 23f03aed38b9681c
../magiskboot hexpatch system/bin/recovery 20f09eef38b1681c 20f09eef38b9681c
../magiskboot hexpatch system/bin/recovery 26f0ceec30b1681c 26f0ceec30b9681c
../magiskboot hexpatch system/bin/recovery 24f0fcee30b1681c 24f0fcee30b9681c
../magiskboot hexpatch system/bin/recovery 27f02eeb30b1681c 27f02eeb30b9681c
../magiskboot hexpatch system/bin/recovery b4f082ee28b1701c b4f082ee28b970c1
../magiskboot hexpatch system/bin/recovery 9ef0f4ec28b1701c 9ef0f4ec28b9701c
../magiskboot hexpatch system/bin/recovery 9ef00ced28b1701c 9ef00ced28b9701c
../magiskboot hexpatch system/bin/recovery 2001597ae0000054 2001597ae1000054
../magiskboot hexpatch system/bin/recovery 2001597ac0000054 2001597ac1000054
../magiskboot hexpatch system/bin/recovery 9ef0fcec28b1701c 9ef0fced28b1701c
../magiskboot hexpatch system/bin/recovery 9ef00ced28b1701c 9ef00ced28b9701c
../magiskboot hexpatch system/bin/recovery 24f0f2ea30b1681c 24f0f2ea30b9681c
../magiskboot hexpatch system/bin/recovery e0031f2a8e000014 200080528e000014
../magiskboot hexpatch system/bin/recovery 41010054a0020012f44f48a9 4101005420008052f44f48a9
set -e

echo
echo "Recovery binary size AFTER:"
stat -c "%s bytes" system/bin/recovery

echo
echo "========================================"
echo "REBUILD RAMDISK"
echo "========================================"

../magiskboot cpio "$ramdisk" \
    'add 0755 system/bin/recovery system/bin/recovery'

echo
echo "Ramdisk size AFTER:"
stat -c "%s bytes" "$ramdisk"

echo
echo "========================================"
echo "REPACK"
echo "========================================"

../magiskboot repack "$RIMG" new-boot.img

echo
echo "new-boot.img:"
ls -lh new-boot.img

echo
echo "new-boot.img size:"
stat -c "%s bytes" new-boot.img

cp new-boot.img ../r-patched.img

echo
echo "========================================"
echo "DONE"
echo "========================================"

ls -lh ../r-patched.img
stat -c "%s bytes" ../r-patched.img
