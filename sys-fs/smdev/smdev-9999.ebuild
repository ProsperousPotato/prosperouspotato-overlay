# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit savedconfig toolchain-funcs

DESCRIPTION="A (mostly) mdev-compatible program to manage device nodes."
HOMEPAGE="https://git.adamsucks.me/${PN}/about
https://git.suckless.org/${PN}/file/README.html
"

RESTRICT="mirror"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://git.adamsucks.me/smdev"
else
	SRC_URI="https://git.adamsucks.me/${PN}/snapshot/${PN}-${PV}.tar.xz"
	KEYWORDS="amd64"
fi
IUSE="-static scripts -lvm selinux"
REQUIRED_USE="lvm? ( scripts )"

LICENSE="MIT"
SLOT="0"

DEPEND="
	sys-kernel/linux-headers
	!sys-apps/systemd-utils[udev]
	acct-group/audio
	acct-group/cdrom
	acct-group/dialout
	acct-group/disk
	acct-group/floppy
	acct-group/input
	acct-group/kmem
	acct-group/netdev
	acct-group/render
	acct-group/sgx
	acct-group/tape
	acct-group/tty
	acct-group/usb
	acct-group/video
	selinux? (
		static? ( sys-libs/libselinux[static-libs(+)] )
		sys-libs/libselinux
	)
"

RDEPEND="${DEPEND}"

BDEPEND="
	selinux? ( virtual/pkgconfig )
"

src_prepare() {
	default

	restore_config config.h
}

src_compile() {
	emake CC="$(tc-getCC)" \
		CFLAGS="${CFLAGS} $() $(usev selinux -DHAVE_SELINUX) $(usev static -static)" \
		LDFLAGS="${LDFLAGS} -s $(usev selinux -lselinux) $(usev static -static)"
}

src_install() {
	dobin ${PN}

	if use scripts; then
		if use lvm; then
			newinitd "${FILESDIR}/${PN}-lvm" ${PN}
		else
			newinitd "${FILESDIR}/${PN}" ${PN}
		fi

	fi

	save_config config.h
}
