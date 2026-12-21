# This hook creates the wordsize specific libdir symlink.

hook() {
	if [ -L ${PKGDESTDIR}/opt/lib${XBPS_TARGET_WORDSIZE} ]; then
		return 0
	elif [ "${pkgname}" != "base-files" ]; then
		vmkdir opt/lib
		ln -sf lib ${PKGDESTDIR}/opt/lib${XBPS_TARGET_WORDSIZE}
	fi
}
