# The one place that says what is built. Every script here reads it.
LUANTI_VERSION=5.18.1
LUANTI_COMMIT=d4692a50d06084b2ad422a8c6b050693563225af
# Empty for the first build of a Luanti version; 1, 2... for a rebuild of it (docs/launcher-contract.md, rule 3).
LUANVIL_REVISION=
RELEASE=$LUANTI_VERSION${LUANVIL_REVISION:+.$LUANVIL_REVISION}
# libpq for Windows, and the server the Mac's check runs. For Linux and Mac vcpkg builds libpq, in the version its commit has.
POSTGRESQL_VERSION=18.7
POSTGRESQL_SHA256=441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd
# The library recipes: the commit Luanti's own vcpkg.json names. manifest/vcpkg.json says it too.
VCPKG_COMMIT=ddf0518c31a259dcc359fd4c7bcb1ce8a27e9855
# The old system the portable Linux zip is built on, for the processor of this computer: AlmaLinux 8, glibc 2.28.
case $(uname -m) in
	aarch64 | arm64) # the second is what a Mac says
		PROCESSOR=arm64
		LINUX_IMAGE=quay.io/pypa/manylinux_2_28_aarch64@sha256:26d6f1dc5123defd732bff3c3684b6b641176f73f1fedd14bf232193169de671 ;;
	*)
		PROCESSOR=x64
		LINUX_IMAGE=quay.io/pypa/manylinux_2_28_x86_64@sha256:277f0f39fe27975b3e40beaab66f459089f574bd0429b84baa319052a9fada8a ;;
esac
# Ubuntu 24.04, and the PostgreSQL 17 the checks use.
WINDOWS_IMAGE=ubuntu@sha256:008173c23f95b170204355c12626cb5a965d779a7e1283b09e9cffbb1bf33ca3
POSTGRES_IMAGE=postgres@sha256:84962f84a57fd2e6333de040999ad81cb6497e10bbf428579955fec06c5db325
# Ours, after Luanti's version in a .deb's: it sorts below the distribution's own 5.18.1-1.
DEB_REVISION=0luanvil1
# What packages are made for, each built on itself, by deb.sh, rpm.sh and arch.sh. Arch and openSUSE
# Tumbleweed have only today's version of everything; Arch is brought up to date first.
declare -A PACKAGE_IMAGES=(
	[ubuntu-24.04]=$WINDOWS_IMAGE
	[ubuntu-26.04]=ubuntu@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd
	[debian-12]=debian@sha256:b67460dbc208490b4a9bc304fbf64bdbba683ac535343686e2fe5639eeffd9e6
	[debian-13]=debian@sha256:db311a288aef4e4e0a3c2c1de9a948150774c7a16ac449fc117c899faff8902c
	[arch]=archlinux@sha256:754e5935939a70ad97ee24578ecab61bd0d04575d9d6ad0a4063bda57c825d36
	[fedora-45]=fedora@sha256:a7d72ba2745b100a3351087472e5ee7b2450af7cf331e7673007e3817612839c
	[opensuse-tumbleweed]=opensuse/tumbleweed@sha256:132a1a56a2023327a8bcaabf65a689b2d9d2062c4749d8be837889d26ce29619
)
# Luanti's source, unpacked. Everything made is kept by version, so a new version never meets old parts.
SOURCE=work/luanti-$LUANTI_VERSION
