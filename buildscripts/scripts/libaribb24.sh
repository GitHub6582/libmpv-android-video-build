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

# Upstream master is the LGPLv3 line but still calls itself 1.0.3,
# while the v1.0.3 tag is GPLv3. FFmpeg's configure accepts a
# GPL-free libaribb24 only when its version is higher than 1.0.3,
# so label this post-1.0.3 snapshot 1.0.4.
sed -i 's/\[aribb24\], \[1\.0\.3\]/[aribb24], [1.0.4]/' configure.ac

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
