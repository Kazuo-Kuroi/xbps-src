# This hook tells libtool about Belka, which it knows nothing of: without
# it, it makes no shared libraries. Belka's linker is illumos ld, so in
# what a configure script and ltmain.sh ask of the system, Belka is as
# Solaris, but -R goes to the linker, as gcc does not know it. Only
# libtool's own part of a configure script is changed.

hook() {
	local f

	find "${wrksrc}" -type f \( -name configure -o -name ltmain.sh \) |
	while read -r f; do
		grep -q -e 'macro_version=' -e 'func_mode_link' "$f" || continue
		case "$f" in
		*/configure)
			sed -e '/^macro_version=/,/^macro_version=\$macro_version$/{' \
			    -e 's/| solaris\*/| belka* | solaris*/' \
			    -e 's/^\([ 	]*\)solaris\*/\1belka* | solaris*/' \
			    -e "s/_flag_spec='-R\\\$libdir'/_flag_spec='\\\${wl}-R\\\$libdir'/" \
			    -e '}' "$f" > "$f.belka"
			;;
		*)
			sed -e 's/\*-\*-solaris\*/*-*-belka* | *-*-solaris*/' \
			    "$f" > "$f.belka"
			;;
		esac
		# Only if it differs, and with the time it had, or make would run
		# autoconf again.
		if ! cmp -s "$f" "$f.belka"; then
			touch -r "$f" "$f.belka"
			chmod 755 "$f.belka"
			mv -f "$f.belka" "$f"
		else
			rm -f "$f.belka"
		fi
	done
}
