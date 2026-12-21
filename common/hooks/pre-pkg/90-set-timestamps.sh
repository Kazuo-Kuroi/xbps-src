# This hook executes the following tasks:
#	- sets the timestamps in a package to the commit date

hook() {
	# If SOURCE_DATE_EPOCH is set, set mtimes to that timestamp.
	if [ -n "$SOURCE_DATE_EPOCH" ]; then
		# Belka: touch(1) has -t only, in local time, and follows links.
		local stamp
		TZ=UTC0 strftime -s stamp %Y%m%d%H%M.%S $SOURCE_DATE_EPOCH
		msg_normal "$pkgver: setting mtimes to $stamp UTC\n"
		find $PKGDESTDIR ! -type l -print0 | TZ=UTC0 xargs -0 touch -t $stamp
	fi
}
