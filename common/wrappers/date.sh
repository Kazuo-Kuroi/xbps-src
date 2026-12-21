#!/bin/sh
# date-wrapper - the time of the package's sources, not of its building
#
# Belka: date(1) there can show only the present time.
[ "$SOURCE_DATE_EPOCH" ] || exec /usr/bin/date "$@"
for f; do
	case "$f" in
	+*)	format=${f#+} ;;
	esac
done
exec /usr/bin/env TZ=UTC0 /usr/bin/zsh -fc 'zmodload zsh/datetime &&
	strftime "$1" "$SOURCE_DATE_EPOCH"' date "${format:-%a %b %e %H:%M:%S UTC %Y}"
