# This hook removes the wordsize specific libdir symlink.

hook() {
	if [ "${pkgname}" != "base-files" ]; then
		rm -f ${PKGDESTDIR}/opt/lib64
	fi
}
