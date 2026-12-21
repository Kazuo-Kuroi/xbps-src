# Helper function for calling sed on files and checking if the
# file is actually changed
#
# NOTE: this will not check if the input is valid, you can problably
# make it execute arbirtrary commands via passing '; cmd' to a vsed
# call.

vsed() {
	local files=() regexes=() operands=() has_inline= i f rx

	# Options may follow files, as with GNU getopt.
	while [ $# -gt 0 ]; do
		case "$1" in
			-i) has_inline=1 ;;
			-e) regexes+=("$2"); shift ;;
			-e*) regexes+=("${1#-e}") ;;
			-ie) has_inline=1; regexes+=("$2"); shift ;;
			--) shift; operands+=("$@"); break ;;
			*) operands+=("$1") ;;
		esac
		shift
	done
	set -- "${operands[@]}"

	if ! [ "$has_inline" ]; then
		msg_red "$pkgver: vsed: you must specify -i.\n"
		return 1
	fi

	if [ ${#regexes[@]} -eq 0 ] && [ $# -ge 2 ]; then
		regexes+=("$1")
		shift
	fi

	if [ ${#regexes[@]} -eq 0 ]; then
		msg_red "$pkgver: vsed: no regexes specified.\n"
		return 1
	fi

	for i; do
		files+=("$i")
	done

	if [ ${#files[@]} -eq 0 ]; then
		msg_red "$pkgver: vsed: no files specified.\n"
		return 1
	fi

	for f in "${files[@]}"; do
		olddigest="$($XBPS_DIGEST_CMD "$f")"
		olddigest="${olddigest%% *}"

		for rx in "${regexes[@]}"; do
			sed -i -e "$rx" "$f" || {
				msg_red "$pkgver: vsed: sed call failed with regex \"$rx\" on file \"$f\"\n"
				return 1
			}

			newdigest="$($XBPS_DIGEST_CMD "$f")"
			newdigest="${newdigest%% *}"

			msgfunc=msg_warn
			if [ -n "$XBPS_STRICT" ]; then
				msgfunc=msg_error
			fi

			if [ "$olddigest" = "$newdigest" ]; then
				$msgfunc "$pkgver: vsed: regex \"$rx\" didn't change file \"$f\"\n"
			fi
			olddigest="${newdigest}"
		done
	done
}
