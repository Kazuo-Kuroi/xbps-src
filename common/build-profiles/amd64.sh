# Belka. Packages are under /opt, and find what they are built with there.
# The compiler does not define __belka__; the base system is built with it
# given like this too.
XBPS_TARGET_CFLAGS="-mtune=generic -D__belka__"
XBPS_TARGET_CXXFLAGS="$XBPS_TARGET_CFLAGS"
XBPS_TARGET_FFLAGS="$XBPS_TARGET_CFLAGS"
XBPS_TRIPLET="x86_64-unknown-belka"
XBPS_RUST_TARGET="${XBPS_TRIPLET}"

export C_INCLUDE_PATH="/opt/include"
export CPLUS_INCLUDE_PATH="/opt/include"
export LIBRARY_PATH="/opt/lib"
export PKG_CONFIG_PATH="/opt/lib/pkgconfig:/opt/share/pkgconfig"
