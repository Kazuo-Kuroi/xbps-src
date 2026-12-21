# Belka: what bash gives that zsh does not, for xbps-src and templates
# written for bash. Every script of xbps-src's that zsh runs reads this
# first; what is read after it is parsed with these options.
emulate -R ksh
setopt KSH_ARRAYS SH_WORD_SPLIT BASH_REMATCH BSD_ECHO NO_NOMATCH \
	TYPESET_SILENT KSH_GLOB POSIX_BUILTINS NO_MULTIOS \
	OCTAL_ZEROES NO_LOCAL_OPTIONS NO_LOCAL_TRAPS
zmodload zsh/parameter zsh/system zsh/datetime

# The options xbps-src and templates set.
shopt() {
	local set= quiet= o zo rc=0
	while [[ $1 == -* ]]; do
		case $1 in
		-s) set=1;; -u) set=0;; -q) quiet=1;; *) ;;
		esac
		shift
	done
	for o; do
		case $o in
		nullglob) zo=NULL_GLOB;; dotglob) zo=GLOB_DOTS;;
		extglob) zo=KSH_GLOB;; globstar) zo=;;
		expand_aliases) zo=ALIASES;; nocasematch) zo=NO_CASE_MATCH;;
		*) print -u2 "shopt: $o: not emulated"; rc=1; continue;;
		esac
		[[ -z $zo ]] && continue
		case $set in
		1) setopt $zo;; 0) unsetopt $zo;;
		*) [[ -o $zo ]] || rc=1;;
		esac
	done
	return $rc
}

# bash's "unset -f name" is silent when name is no function, and
# "unset -v" with no names does nothing.
unset() {
	local mode= f
	while [[ $1 == -[fv] ]]; do mode=$1; shift; done
	(( $# == 0 )) && return 0
	if [[ $mode == -f ]]; then
		for f; do
			(( ${+functions[$f]} )) && builtin unfunction -- "$f"
		done
		return 0
	fi
	builtin unset "$@"
}

mapfile() {
	while [[ $1 == -* ]]; do shift; done
	local __n=${1:-MAPFILE} __l
	set -A $__n
	while IFS= builtin read -r __l; do
		set -A $__n "${(@P)__n}" "$__l"
	done
	[[ -n $__l ]] && set -A $__n "${(@P)__n}" "$__l"
	return 0
}
readarray() { mapfile "$@"; }

# read -a NAME is zsh's -A NAME, and read -nN its -kN of the standard
# input, which otherwise means the terminal.
read() {
	local a __i
	a=()
	for __i; do
		case $__i in
		-a)		a+=(-A) ;;
		-n[0-9]*)	a+=(-u0 -k${__i#-n}) ;;
		*)		a+=("$__i") ;;
		esac
	done
	builtin read "${a[@]}"
}

# flock(1) as the fetch hook uses it: [-n] [-w SECONDS] FILE COMMAND...
flock() {
	local wait= file __fd rc
	while [[ $1 == -* ]]; do
		case $1 in
		-n)	wait="-t 0"; shift ;;
		-w)	wait="-t $2"; shift 2 ;;
		*)	return 64 ;;
		esac
	done
	file=$1
	shift
	(
		: >> "$file" && zsystem flock $wait -f __fd "$file" || exit 1
		"$@"
	)
}
