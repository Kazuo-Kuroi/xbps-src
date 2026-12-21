#!/bin/sh
# install-wrapper - run install(1), but never strip or chown
#
# Belka: install(1) there takes each option by itself and has no -D, so
# what GNU install takes is taken apart here.
mode= dir= parents= target= notarget=
while [ $# -gt 0 ]; do
	case "$1" in
	--)			shift; break ;;
	--strip|--compare|--preserve-timestamps|--verbose|--strip-program=*) ;;
	--owner|--group|--strip-program)	shift ;;
	--owner=*|--group=*)	;;
	--directory)		dir=1 ;;
	--mode)			mode=$2; shift ;;
	--mode=*)		mode=${1#*=} ;;
	--target-directory)	target=$2; shift ;;
	--target-directory=*)	target=${1#*=} ;;
	--no-target-directory)	notarget=1 ;;
	--*)	echo "install-wrapper: $1: unknown option" >&2; exit 1 ;;
	-?*)
		word=${1#-}
		while [ -n "$word" ]; do
			rest=${word#?}
			opt=${word%"$rest"}
			word=$rest
			case "$opt" in
			b|c|C|p|s|v|Z)	continue ;;
			d)		dir=1; continue ;;
			D)		parents=1; continue ;;
			T)		notarget=1; continue ;;
			g|m|o|S|t)	;;
			*)	echo "install-wrapper: -$opt: unknown option" >&2
				exit 1 ;;
			esac
			[ -n "$word" ] || { word=$2; shift; }
			case "$opt" in
			m)	mode=$word ;;
			t)	target=$word ;;
			esac
			word=
		done ;;
	*)	break ;;
	esac
	shift
done

if [ -n "$dir" ]; then
	for d; do
		mkdir -p "$d" && chmod "${mode:-755}" "$d" || exit 1
	done
	exit 0
fi
if [ -z "$target" ]; then
	[ $# -ge 2 ] || { echo "install-wrapper: no destination" >&2; exit 1; }
	for last; do :; done
	if [ $# -eq 2 ] && { [ -n "$notarget" ] || [ ! -d "$last" ]; }; then
		[ -z "$parents" ] || case "$last" in
		*/*)	mkdir -p "${last%/*}" || exit 1 ;;
		esac
		rm -f "$last" && cp "$1" "$last" && chmod "${mode:-755}" "$last"
		exit
	fi
	target=$last
elif [ -n "$parents" ]; then
	mkdir -p "$target" || exit 1
fi
[ -d "$target" ] || { echo "install-wrapper: $target: not a directory" >&2; exit 1; }
for f; do
	# With no -t, the directory is the last of them.
	[ "$f" = "$target" ] && [ -n "$last" ] && break
	to=$target/${f##*/}
	rm -f "$to" && cp "$f" "$to" && chmod "${mode:-755}" "$to" || exit 1
done
