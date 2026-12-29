# Luanvil

Unofficial builds of [Luanti](https://www.luanti.org), the free voxel game engine, with both SQLite and
PostgreSQL, for Linux, Windows and Mac.

Luanvil is a recipe, not a fork: Luanti's own source at a fixed version, with everything
needed to build it the same way again. It is unchanged, but for one folder's name in the zip for `winget`. It isn't made or approved by the Luanti team. Please bring
problems with these builds here, not to them.

**[Download the newest release](https://github.com/johnnyjoy/luanvil/releases/latest)**: its page says which file is for whom.
On Debian, Ubuntu, Fedora, openSUSE, Arch and, with Homebrew, the Mac, [add ours once](https://johnnyjoy.github.io/luanvil/),
and Luanti comes and is kept up to date with everything else.

## What differs from Luanti's own downloads

- PostgreSQL can keep a world's map, players, passwords and mod data. That is Luanti's own feature; here
  it has been tested, on Windows, with a whole world in it but for logging in with a password.
- LevelDB is left out: worlds are kept in SQLite or PostgreSQL.
- Luanti's own notice of new versions is off, as it would lead to a download without PostgreSQL.

## Systems

| System | What is made for it | Processors |
|---|---|---|
| Arch | packages: `luanti`, `luanti-server`, `luanti-common` | x64 |
| Debian 12 and 13 | packages: `luanti`, `luanti-server`, `luanti-data` | x64, ARM64 |
| Ubuntu 24.04 and 26.04 | the same | x64, ARM64 |
| Fedora 45 | packages: `luanti`, `luanti-server`, `luanti-data` | x64, ARM64 |
| openSUSE Tumbleweed | packages: `luanti`, `luantiserver`, `luanti-data` | x64, ARM64 |
| AlmaLinux, Ubuntu 22.04 and others | one portable zip with client and server | x64, ARM64 |
| Windows | zip with the client, which also hosts | x64 |
| Mac, macOS 12.3 or newer | app with the client, which also hosts | Apple Silicon, Intel |

Arch, Fedora and openSUSE Tumbleweed also have a current Luanti with PostgreSQL of their own, and it is a good
choice there.

## Building

You need Docker, git, zip and unzip, on Linux; for the Mac app, a Mac.

    build/linux                  # dist/luanti-5.18.1-linux-x64.zip
    build/windows                # dist/luanti-5.18.1-win64.zip and -winget.zip
    build/deb ubuntu-24.04       # dist/luanti_….deb, luanti-server_….deb, luanti-data_….deb
    check/linux                  # runs the Linux zip on eight distributions
    check/windows                # runs the Windows zip under Wine (which you need too)
    build/rpm fedora-45          # dist/luanti-….rpm and the others; or opensuse-tumbleweed
    build/arch                   # dist/luanti-….pkg.tar.zst, and the same for -server and -common
    check/package ubuntu-24.04   # installs the packages on that system and runs them
    build/mac                    # on a Mac: dist/luanti_5.18.1_macos_arm64.zip or _x86_64.zip
    check/mac                    # on a Mac: runs it

`docs/recipe.md` explains each step.

## Licence

Luanti is LGPL-2.1-or-later; its textures, its fonts and the libraries built in have licences of their own.
The scripts here are under the MIT licence (`LICENSE`).
