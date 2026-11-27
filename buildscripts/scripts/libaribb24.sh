#!/bin/bash -e

. ../../include/depinfo.sh
. ../../include/path.sh

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	rm -rf _build$ndk_suffix
	exit 0
else
	exit 255
fi

# Upstream configure.ac treats a missing libpng as fatal: the empty
# action-if-not-found of PKG_CHECK_MODULES falls back to an error.
# The reference build has no libpng, so make it genuinely optional.
sed -i 's/\], \[\])$/], [AC_MSG_WARN([libpng not found - building aribb24 without PNG support])])/' configure.ac

[ -f configure ] || ./bootstrap

mkdir -p _build$ndk_suffix
cd _build$ndk_suffix

../configure \
    CFLAGS=-fPIC CXXFLAGS=-fPIC \
	--host=$ndk_triple \
    --disable-shared \
    --enable-static

make -j$cores
make DESTDIR="$prefix_dir" install
