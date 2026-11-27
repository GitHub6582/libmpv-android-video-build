# Fork notes

This fork of media-kit/libmpv-android-video-build builds the libmpv
used by torne mobile HB. It reproduces the author's custom build
(released as `libmpv-android-v1.1.7-arib1`) and adds the deinterlace
filters that build lacks.

## Changes from upstream

- libaribb24 (upstream master, labelled 1.0.4 — the v1.0.3 tag is
  GPLv3 while master is LGPLv3, and FFmpeg only accepts a GPL-free
  libaribb24 above version 1.0.3) is built as a new dependency
  (`buildscripts/scripts/libaribb24.sh`) and wired into FFmpeg with
  `--enable-libaribb24` and `--enable-decoder=libaribb24`, for ARIB
  caption decoding. It is built without libpng, matching the custom
  build's contents. (Upstream's `configure.ac` treats a missing
  libpng as a hard error, so `libaribb24.sh` first rewrites that
  check into a warning.)
- `--enable-filter=yadif` and `--enable-filter=bwdif` are enabled in
  `buildscripts/flavors/default.sh`. Both filters are LGPL in
  FFmpeg 6.0, so the `--disable-gpl` configuration is unchanged.
- The upload route used for this fork does not preserve executable
  bits, and two runs failed with "Permission denied" (first on
  `include/download-deps.sh`, then on `download.sh` itself). Two
  guards are in place: `buildscripts/download.sh` invokes
  `include/download-deps.sh` through `bash` explicitly, and each
  bundle script restores the executable bit on every buildscripts
  shell script when it starts.

## Releases

Builds from this fork are published under the tag
`libmpv-android-v1.1.7-arib-deint1`, with the same jar names as
upstream (`default-arm64-v8a.jar`, `default-armeabi-v7a.jar`,
`default-x86_64.jar`, `default-x86.jar`).
