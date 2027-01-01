# Belka: cmake is the cmake port (there is no cmake-bootstrap), and it
# writes Makefiles for the compiler package's GNU make (there is no ninja).
if [ "$CHROOT_READY" ]; then
	if [ "$pkgname" != cmake ]; then
		hostmakedepends+=" cmake"
	fi
	if [ "${make_cmd:-make}" = ninja ]; then
		hostmakedepends+=" ninja"
	fi
fi

export CTEST_OUTPUT_ON_FAILURE=TRUE
PATH="$PATH:/usr/libexec/xbps-src/bin"
