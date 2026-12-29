# How the builds are made

The scripts in `build/` are the recipe, and those in `check/` try what it made. "Measured" below was seen on 2026-12-27 with Luanti 5.18.1; "not
tried" means just that. All versions are in `build/versions`.

| Script | Makes |
|---|---|
| `build/source` | `work/luanti-<version>`: Luanti's source, refused if it isn't the pinned commit. The others call it |
| `build/linux` | `dist/luanti-<release>-linux-x64.zip`, or `-arm64.zip` on an ARM computer |
| `build/windows` | `dist/luanti-<release>-win64.zip`, and the installer `-win64-setup.exe` (`build/installer.nsi`; "Windows x64" below) |
| `build/deb <system>` | `dist/luanti_….deb`, `luanti-server_….deb` and `luanti-data_….deb` for one Debian or Ubuntu; the systems are in `build/versions` |
| `check/linux` | nothing: runs the Linux zip on eight distributions, each with a PostgreSQL of its own |
| `check/windows` | nothing: runs the Windows zip and the installer, under Wine or on Windows itself, with a PostgreSQL |
| `build/rpm <system>` | `dist/luanti-….rpm`, the server's and `luanti-data-….rpm` for Fedora or openSUSE |
| `build/arch` | `dist/luanti….pkg.tar.zst`: `luanti`, `luanti-server` and `luanti-common` for Arch |
| `build/mac`, `check/mac` | on a Mac: `dist/luanti_<release>_macos_arm64.zip` or `_x86_64.zip`; and tries it |
| `check/package <system>` | nothing: installs the packages over that system's own Luanti and runs client and server, with a PostgreSQL |
| `build/licences` | the licences for the zips, the Mac app and the packages ("Licences" below); the builds call it |
| `build/update [<version>]` | the recipe itself: brings it to Luanti's newest release, or stops and says what a person must do |
| `build/notes <folder>` | the release page's text, with a link to each file in the folder |
| `build/repository <packages> <folder>` | the package server's files for every system with packages, signed with the key gpg has |
| `build/cask <folder>` | `Casks/luanvil.rb`, by which Homebrew installs the Mac app |
| `build/winget <folder> <folder to make>` | the three files by which `winget` runs the installer |
| `check/repository <address or folder>` | nothing: installs client and server from that package server on each of them, and sees that they stay ours |
| `check/try` | nothing: the tests that `check/linux` and `check/package` share |

`<release>` is Luanti's version, and a fourth number when `LUANVIL_REVISION` is set. Only the zip's name has
that number: the folder in it and the program's `--version` keep Luanti's own.

What is in `work/`:

| Folder | Holds |
|---|---|
| `linux-<version>`, `windows-<version>` | each build and its logs (`configure.log`, `build.log`) |
| `vcpkg-<commit>` | vcpkg at the pinned commit |
| `vcpkg-cache` | the Linux libraries once built. Keep it: they are most of the time |
| `check-linux`, `check-windows` | the zip unpacked, and what each check said (`<number>.log`, in the order of the list in the script; `tests.log`, `server.log`) |
| `wine` | the Wine folder of the Windows check |

Each finished part is kept for the next run, so a second build is quick. To build from nothing, move
`work/` away. If a library's settings change, vcpkg notices by itself; Windows' libpq and compiler are
only made again when their folder is gone.

`work/` and `dist/` aren't in git. The containers the two builds leave behind (`luanvil-linux-<number>`,
`luanvil-windows-<number>`) can be removed with `docker rm`.

## Windows x64

Luanti's own script for its official zip (`util/buildbot/buildwin64.sh`), run in Ubuntu 24.04, plus libpq.

**Measured:** the zip holds the same files as the official one, with `bin/libpq.dll` more and `bin/libleveldb.dll` less. On real
Windows 10 and under Wine it starts, and every unit test passes but one that the official zip fails too
(`luanti-facts.md`). Under Wine its map and mod storage tests pass against PostgreSQL 17. A real game with
a window hasn't been played with it yet.

Traps, each met once:

- PostgreSQL's configuring stops without `bison` and `flex`.
- Clang stops at `src/common/pg_get_line.c` over a pointer type. libpq never calls that code;
  `-Wno-error=incompatible-pointer-types` makes it a warning.
- Building only libpq needs `src/include`, `src/common` and `src/port` first, then `src/interfaces/libpq`.
- The library to link with is called `libpq.a`, not `libpq.dll.a`.
- `-DEXTRA_DLL` on the command line replaces the list Luanti's script made. Name the compiler's three
  (`libc++`, `libunwind`, `libwinpthread-1`) again, or the program won't start.
- `ENABLE_LEVELDB=OFF` isn't enough: Luanti's script names the DLL apart, and it would still be packed. Hence
  `-DLEVELDB_DLL=`.
- The zip appears in `<build folder>/build/`.

**A zip and an installer from one build.** The zip keeps worlds in its own folder, as the official one does
(`RUN_IN_PLACE=TRUE`). The installer's program is built with `RUN_IN_PLACE=FALSE`, as Luanti's own `.exe` is, and keeps them in
`%APPDATA%\Minetest`. Luanti's `.exe` can't serve `winget`: it unpacks, starts the game and leaves nothing to uninstall.

`winget` can take a zip too, but two things go wrong at an upgrade, both **measured** on Windows Server 2025, 2026-12-29:

- It deletes the old version's folder. With the official Luanti, 5.17.0 to 5.18.0, a world in it was gone.
- The command `luanti` is gone, and a zip gets no Start menu entry. So it was with the official Luanti and with ours. Microsoft
  closed the report (<https://github.com/microsoft/winget-cli/issues/4044>), but it still happens with `winget` of that day.

**The installer measured,** on a real Windows 10, silently: it installs without administrator's rights, refuses to touch
anything while the game runs, upgrades, and uninstalls leaving nothing but the worlds. Its windows haven't been looked at yet.
Through `winget`, on Windows Server 2025, 5.18.0 to 5.18.1 (the same recipe under two numbers): installed, upgraded and uninstalled; the Start menu
entry stayed through the upgrade, and the world through everything.

- **It isn't signed, and SmartScreen asks** when it comes from the internet; `winget` installing from local files hangs on that
  question where nobody can answer. `winget`'s source marks files from Microsoft's own list as trusted, so there it shouldn't ask:
  believed, until we are on the list. The trial had its address marked as trusted.
- **It is 64-bit** (`Target amd64-unicode`), as a 32-bit one doesn't run in the 64-bit Wine of GitHub's Ubuntu. Ubuntu's NSIS can make
  it; the one from Chocolatey, for Windows, wasn't tried.

**Its libpq has no encryption.** Good for a database on the same computer or a trusted network. A server
that demands SSL refuses it. Adding OpenSSL means building that for Windows too, or taking the MSVC way:
Luanti tests an MSVC build with vcpkg on every change, and vcpkg has libpq with OpenSSL. Not tried.

## Debian and Ubuntu packages

The usual Debian way: `build/debian/` holds the description and the rules, and `dpkg-buildpackage` does the
rest inside a container of the release the packages are for. The libraries are the release's own, so
`apt` brings them and renews them.

- **What is in** is read from the finished packages' `Depends`: `build/deb` stops when LuaJIT, libpq or another
  is missing there, or LevelDB is present.
- **They replace** the distribution's own packages, `minetest` or `luanti`. `check/package` installs that one
  first, then ours over it.
  Each file must therefore be in the package Debian has it in: with the icons in `luanti` and not in
  `luanti-data`, installing over Debian 13's stopped ("trying to overwrite").
- **The version** `5.18.1-0luanvil1~ubuntu24.04` sorts below a distribution's own `5.18.1-1`, so the
  distribution's wins once it has the same Luanti.
- `-DCMAKE_BUILD_TYPE=Release` is given because debhelper would say `None`.

**Measured:** on Ubuntu 24.04 both programs pass every test (`plan.md`). The build took 8 minutes beside another.

## Fedora and openSUSE packages

One `build/luanti.spec` for both, with each one's own names for the packages and for the libraries. Traps:

- openSUSE keeps the debug information in the programs unless told otherwise: 59 MB instead of about 5, and
  a build of half an hour. Hence `-g0` and `strip`.
- `zypper` installs each package as a transaction of its own, and all that is recommended with it: the check
  ran out of its 15 minutes. Hence `ZYPP_SINGLE_RPMTRANS=1` and `--no-recommends`.
- Fedora's packages are obsoleted below `5.18.1-2`, as its own is `5.18.1-1`. Look at that with each new version.

## Arch packages

`build/PKGBUILD`, run by `makepkg` in Arch's own image, brought up to date first: Arch has only today's
versions, so its packages have to be made again when a library they need changes. `pkgrel` is 0.1, below Arch's own.

## Linux x64, the portable zip

Built in `manylinux_2_28` (AlmaLinux 8, glibc 2.28, GCC 14). vcpkg builds the libraries as static ones
from the list in `build/manifest/vcpkg.json`: Luanti's own list, and libpq.

**Three groups of libraries:**

| Group | Which | How |
|---|---|---|
| Inside the program | SQLite, libpq, LuaJIT, curl, OpenSSL, SDL2, OpenAL Soft, FreeType, PNG, JPEG, Vorbis, Ogg, zip, zstd, zlib, GMP, JsonCpp, the C++ runtime | static, from vcpkg |
| Opened when the game runs | X11, Wayland, PulseAudio (PipeWire answers for it), ALSA, D-Bus, IBus | SDL and OpenAL look for the player's own |
| Needed from the start | glibc and `libGL.so.1` | every desktop has them |

The empty packages in `build/ports/` keep the middle group out of vcpkg's hands. Without them it builds
PulseAudio, D-Bus and then systemd, which fails on so old a system and would be wrong anyway.

**Measured:** a game of 30 MB and a server of 19 MB, in a zip of 28 MB. All unit tests
pass on eight distributions, PostgreSQL's too, and https works on each. A game with a window started on
Ubuntu 24.04. For comparison, the Luanti 5.17.0 for Ubuntu 24.04 from Luanti's PPA needs 19 libraries
directly, 94 in all, and glibc 2.38.

Traps, each met once:

- **Autotools:** the image has newer ones in `/usr/local`. Installing the system's `libtool` or
  `automake` mixes the two and GMP fails with "Version mismatch". Only `autoconf-archive` is taken from
  the system, and its files copied to where the image's own look.
- **Python:** the system's 3.6 is too old for vcpkg's meson; the image has newer ones in `/opt/python`.
- **LuaJIT:** Luanti looks for vcpkg's under the name `lua51`, which is only right on Windows. Hence
  `-DLUA_LIBRARY`.
- **zstd isn't found** without `-pthread`, as glibc older than 2.34 keeps threads in a library of their own.
- **Undefined references** to curl, fmt, bzip2 and brotli: Luanti names only what it calls itself. The
  rest is in `CMAKE_CXX_STANDARD_LIBRARIES`.
- **`libOpenGL.so.0`** was missing on openSUSE. `-DOpenGL_GL_PREFERENCE=LEGACY` asks for `libGL.so.1`.
- **Certificates:** curl remembers where the computer it was built on keeps them, here
  `/etc/pki/tls/certs/ca-bundle.crt`, and every https download failed on Debian, Ubuntu, Fedora and Arch.
  The triplet file tells curl to remember none; OpenSSL then looks in `/etc/ssl/cert.pem` and
  `/etc/ssl/certs`. All eight distributions have at least one of the two in the form it needs.
- **OpenSSL's settings file:** ours read the player's `/etc/ssl/openssl.cnf`, which is written for the
  system's own OpenSSL. On openSUSE every https download failed with "Out of memory".
  `OPENSSL_NO_AUTOLOAD_CONFIG` in the triplet file makes it read none, and https works there now. A player's own OpenSSL settings
  therefore don't reach the game.
- **The links `bin/minetest` and `bin/minetestserver`** are removed: the launcher takes no links.
- **Luanti's Linux build writes its program into its source folder** (`bin/`) before installing it. So two
  Linux builds must not share one source folder at the same time. The Windows build doesn't write there.
- **Translations** need the `gettext` tools, which the manifest has.

Trap in the check: in a Docker network without IPv6, "localhost" gives the same address twice and
`TestAddress` fails. `check/linux` makes its network with `--ipv6`.

**Time,** on a computer with 24 threads, both at once: Linux about 10 minutes from nothing, Windows about 4.
Most of Linux's is the libraries, which are kept in `work/vcpkg-cache` for the next time.

## The two carry different versions

Linux's libraries come from vcpkg, Windows' from Luanti's ready-made ones, so the same hole can be in one
and not in the other. In these builds:

| | Linux | Windows |
|---|---|---|
| libpq | 18.4 | 18.7 |
| curl | 8.21.0 | 8.23.0 |
| SQLite | 3.53.4 | 3.54.1 |
| zstd | 1.5.7 | 1.6.0 |

## Linux ARM64

The same scripts, run on an ARM computer (GitHub has them): `build/versions` picks the image by the processor, and
the triplet `arm64-linux-luanvil` takes everything but the processor from x64's. The packages are built and
checked this way. So is the zip.

## Mac

Built on GitHub by `build/mac` in the second of these ways; it worked at once for Apple Silicon. There is no Mac
here. The two ways that were considered:

1. **As Luanti does it:** `util/ci/build_macos.sh` with its ready-made libraries, plus a static libpq built
   for the same oldest macOS. Closest to the official app. That script sets `ENABLE_POSTGRESQL=OFF` and
   `ENABLE_LEVELDB=OFF` and takes no options from outside, so its list of options has to be copied here.
2. **As Linux here:** the same vcpkg manifest with the triplets `arm64-osx` and `x64-osx` (the second is a
   community one). One list of libraries for all, but new ground.

What holds either way:

- `RUN_IN_PLACE=FALSE`, and `CMAKE_OSX_DEPLOYMENT_TARGET` set: the official 5.18.1 files are for macOS 12.3
  and newer by their names, though Luanti's build job sets 11.3. Look at the program itself (`otool -l`). The libraries need the same target, which a triplet sets with `VCPKG_OSX_DEPLOYMENT_TARGET`.
- **On Intel the program needs its frame pointers.** The first Intel build crashed in its unit tests at the first
  C++ exception thrown from a function with a large stack (`decompressZlib`). Luanti asks for
  `-fomit-frame-pointer`; for such functions Apple's compiler then writes an unwind table that doesn't fit the
  code, and the crash is in the Mac's unwinder. Measured with a program of ten lines on `macos-15-intel` (Apple
  clang 17): it dies without `-Xclang -mframe-pointer=all`, and catches its exception with it. A plain
  `-fno-omit-frame-pointer` would lose to Luanti's flag, which comes later. The official 5.18.1 Intel program has
  25 functions of the same shape, so it may crash too; that wasn't tried.
- **Homebrew compiles much of what it installs on Intel.** With its PostgreSQL that took 85 minutes, 26 of them for
  cmake. So `check/mac` builds the pinned PostgreSQL itself, without extras; the installing now takes 8 minutes
  and the whole job 46.
- `ENABLE_LTO` stays off, its default there.
- The zip has `luanti.app` at its top and no links. The official one has none.
- An Apple Silicon program must be signed at least "ad hoc"; the linker does that by itself. Changing the
  program afterwards (`strip`) breaks it: sign again with `codesign -s -`.
- A program downloaded by a browser and not signed by a known developer is stopped by macOS. One fetched
  by the launcher isn't marked as downloaded, so it should start. Try this on a real Mac.

## Licences

`build/licences` fills the folder for all: Luanti's own licence, the LGPL's text, those of the parts in Luanti's `lib/`
that its `LICENSE.txt` leaves out, and `sources.txt`, which says where the source and this recipe are.

- **Linux and Mac:** vcpkg keeps a licence for each library it builds; those that can be linked are copied.
- **Windows:** the ready-made libraries come without (only SDL's has one). `licences-windows/` holds them, taken on
  2026-12-28 from each library's own source at that version. LuaJIT's comes from its `v2.1` branch, because its
  version is only a date, and `mini-gmp.txt` is what vcpkg keeps for GMP. Each file is named as the library's zip, so a new
  version finds no file and stops the build; `build/update` fetches it.
- **Packages:** only the part for all, where each system keeps licences; the libraries are the distribution's own.
- Believed, not checked by a lawyer: naming the exact version and public source of each LGPL library (OpenAL Soft, GMP,
  gettext's libintl, libiconv) is enough for the LGPL.

## A new Luanti version

`update.yml` does steps 1 and 3 every day (`github.md`); step 2 is for when it says so, or for care.

1. `build/update`. It brings the version, the commit, vcpkg's commit and the Windows licences.
2. When it stops because Luanti's `vcpkg.json` changed: put what is new into `build/manifest/vcpkg.json`, and look whether the
   packages need it too. Go through `luanti-facts.md` against the new source.
3. Build, and run every check.

## A security fix in a library

Linux and Mac: move the vcpkg baseline to a commit that has the fix, in both places. That can move other
libraries too; to move only one, give it an `overrides` entry in the manifest. libpq on Windows: change its
version and checksum. Luanti's ready-made Windows libraries: wait for Luanti to renew them, or build that
one here. Then set `LUANVIL_REVISION` in `build/versions` to the next
number and release (`launcher-contract.md`, rules 1 and 3).
