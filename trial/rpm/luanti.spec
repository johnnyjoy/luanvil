# Luanti with SQLite and PostgreSQL, for Fedora and openSUSE, divided and named as each has it.
# trial/rpm.sh runs this: it puts Luanti's source, unchanged, in SOURCES/luanti and gives the version.
# No debug information: it isn't shipped, and makes openSUSE's build slow and its programs ten times the size.
%global debug_package %{nil}
%global optflags %{optflags} -g0
%if 0%{?suse_version}
%global server luantiserver
%else
%global server luanti-server
%endif

Name:           luanti
Version:        %{luanti_release}
# Below the distribution's own, which wins when it has the same Luanti.
Release:        0.luanvil1%{?dist}%{?suse_version:.suse}
Summary:        Voxel game client, with SQLite and PostgreSQL (unofficial build)
License:        LGPL-2.1-or-later AND CC-BY-SA-3.0 AND Apache-2.0 AND MIT AND OpenSSL
URL:            https://github.com/johnnyjoy/luanvil
Requires:       luanti-data = %{version}-%{release}
BuildRequires:  cmake gcc-c++ libcurl-devel sdl2-compat-devel libzip-devel libzstd-devel openal-soft-devel
BuildRequires:  jsoncpp-devel gmp-devel libvorbis-devel libogg-devel zlib-devel luajit-devel
%if 0%{?suse_version}
BuildRequires:  gettext-tools libjpeg8-devel libpng16-devel freetype2-devel Mesa-libGL-devel
BuildRequires:  libopenssl-devel postgresql-devel sqlite3-devel
%else
BuildRequires:  gettext libjpeg-turbo-devel libpng-devel freetype-devel libglvnd-devel
BuildRequires:  openssl-devel libpq-devel sqlite-devel
# Fedora still calls it minetest: ours answers to that name and takes its place.
Provides:       minetest = %{version}
Obsoletes:      minetest < %{version}-2
%endif

%description
Luanti, formerly Minetest, plays and hosts voxel games made by its community.

This is Luanti's own source, unchanged, built by Luanvil with LuaJIT and with
worlds in SQLite or PostgreSQL. It isn't made or approved by the Luanti team.

%package -n %{server}
Summary:        Voxel game server, with SQLite and PostgreSQL (unofficial build)
Requires:       luanti-data = %{version}-%{release}
%if 0%{?suse_version}
Provides:       luanti-server = %{version}
%else
Provides:       minetest-server = %{version}
Obsoletes:      minetest-server < %{version}-2
%endif

%description -n %{server}
The server of Luanti, formerly Minetest, for a computer without a screen. It is
the program alone: no service is set up and no game comes with it.

%package data
Summary:        Files the Luanti client and server share
BuildArch:      noarch
%if 0%{?suse_version}
Obsoletes:      luanti-lang < %{version}-3
%else
Provides:       minetest-data-common = %{version}
Obsoletes:      minetest-data-common < %{version}-2
%endif

%description data
What the Luanti client and server both need.

%prep
%setup -q -c -T
cp -a %{_sourcedir}/luanti/. .

%build
%cmake -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DBUILD_SERVER=TRUE -DRUN_IN_PLACE=FALSE \
	-DREQUIRE_LUAJIT=TRUE -DENABLE_LEVELDB=OFF -DENABLE_REDIS=OFF -DENABLE_SPATIAL=OFF \
	-DENABLE_CURSES=OFF -DENABLE_UPDATE_CHECKER=FALSE -DCUSTOM_DOCDIR=%{_datadir}/doc/luanti-data
%cmake_build

%install
%cmake_install
strip %{buildroot}%{_bindir}/luanti %{buildroot}%{_bindir}/luantiserver

%files
%license licences/*
%{_bindir}/luanti
%{_bindir}/minetest
%{_datadir}/applications/org.luanti.luanti.desktop
%{_datadir}/icons/hicolor/*/apps/luanti.*
%{_datadir}/metainfo/org.luanti.luanti.metainfo.xml
%{_mandir}/man6/luanti.6*

%files -n %{server}
%license licences/*
%{_bindir}/luantiserver
%{_bindir}/minetestserver
%{_mandir}/man6/luantiserver.6*

%files data
%license licences/*
%{_datadir}/luanti
%{_datadir}/locale/*/LC_MESSAGES/luanti.mo
%{_datadir}/doc/luanti-data
