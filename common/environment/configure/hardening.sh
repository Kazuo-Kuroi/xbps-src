# Belka: illumos ld's as-needed, and where packages' libraries are.
LDFLAGS="-Wl,-z,ignore -Wl,-R/opt/lib ${LDFLAGS}"

# The link-editor strips what it links: GNU strip damages its programs
# and shared libraries, so the strip hook leaves those alone.
if [ -z "$nostrip$nostrip_files$XBPS_DEBUG_PKGS" ]; then
	LDFLAGS="-Wl,-s ${LDFLAGS}"
fi

# Programs are not position-independent on Belka, whose compilers do not
# default to it: no flag says so, as -no-pie would undo a -shared.
nopie=yes

if [ -z "$nopie" ]; then
	# Our compilers use --enable-default-pie and --enable-default-ssp,
	# but the bootstrap host compiler may not, force them.
	if [ -z "$CHROOT_READY" ]; then
		CFLAGS="-fstack-protector-strong -D_FORTIFY_SOURCE=2 ${CFLAGS}"
		CXXFLAGS="-fstack-protector-strong -D_FORTIFY_SOURCE=2 ${CXXFLAGS}"
		_GCCSPECSDIR=${XBPS_COMMONDIR}/environment/configure/gccspecs
		case "$XBPS_TARGET_MACHINE" in
			mips*) _GCCSPECSFILE="${_GCCSPECSDIR}/hardened-mips-cc1" ;;
			*) _GCCSPECSFILE="${_GCCSPECSDIR}/hardened-cc1" ;;
		esac
		CFLAGS="-specs=${_GCCSPECSFILE} ${CFLAGS}"
		CXXFLAGS="-specs=${_GCCSPECSFILE} ${CXXFLAGS}"
		LDFLAGS="-specs=${_GCCSPECSDIR}/hardened-ld -Wl,-z,relro -Wl,-z,now ${LDFLAGS}"
	else
		# Enable FORITFY_SOURCE=2
		CFLAGS="-fstack-clash-protection -D_FORTIFY_SOURCE=2 ${CFLAGS}"
		CXXFLAGS="-fstack-clash-protection -D_FORTIFY_SOURCE=2 ${CXXFLAGS}"
		FFLAGS="-fstack-clash-protection ${FFLAGS}"
		LDFLAGS="-Wl,-z,relro -Wl,-z,now ${LDFLAGS}"
	fi
else
	CFLAGS="-fstack-clash-protection ${CFLAGS}"
	CXXFLAGS="-fstack-clash-protection ${CXXFLAGS}"
	LDFLAGS="-Wl,-z,now ${LDFLAGS}"
fi
