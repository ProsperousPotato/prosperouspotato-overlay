# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="A simple init program written in zig"
HOMEPAGE="https://git.adamsucks.me/init/about/"

RESTRICT="mirror strip"

SRC_URI="https://git.adamsucks.me/${PN}/snapshot/${PN}-${PV}.tar.xz"
KEYWORDS="amd64"
IUSE="-selinux -split-usr"

ZIG_SLOT="0.17"

inherit zig savedconfig

LICENSE="GPL-3"
SLOT="0"

RDEPEND="
	sys-apps/zbase[init]
	!sys-apps/sysvinit
	|| (
		dev-lang/zig:${ZIG_SLOT}
		dev-lang/zig-bin:${ZIG_SLOT}
	)
	selinux? ( sys-libs/libselinux )
"

src_prepare() {
	zig_src_prepare

	restore_config config.zig
}

src_configure() {
	local my_zbs_args=( -Dselinux=$(usex selinux true false) )

	if use split-usr; then
		my_zbs_args+=( -p / )
	else
		my_zbs_args+=( -p /usr/ )
	fi

	zig_src_configure
}

src_compile() {
	zig_src_compile
}

src_install() {
	zig_src_install

	insinto /etc
	newins rc rc
	fperms 0755 /etc/rc

	newins shutdown shutdown
	fperms 0755 /etc/shutdown

	dobin ${S}/poweroff
	dobin ${S}/reboot

	save_config config.zig
}
