hostmakedepends+=" cargo"

_cre='^cargo-auditable(-bootstrap)?$'
if ! [[ "$pkgname" =~ $_cre ]]; then
	hostmakedepends+=" cargo-auditable"
fi

if [ "$CROSS_BUILD" ]; then
	makedepends+=" rust-std"
fi

build_helper+=" rust"
