# What is normal on each system

Looked up on 2026-12-28. The distributions' own package servers were asked what they have, in a container of
each; the rules are quoted from their own pages.

## What each has today

All of them build Luanti with LuaJIT and PostgreSQL, against their own shared libraries.

| System | Its own Luanti | What we make |
|---|---|---|
| Arch | 5.18.1 | packages |
| Fedora 45 | 5.18.1 | the portable zip; packages to come |
| openSUSE Tumbleweed | 5.18.1 | the portable zip; packages to come |
| Ubuntu 26.04 | 5.10.0 | a package |
| Debian 13 | 5.10.0 | a package |
| Ubuntu 24.04 | 5.6.1 | a package |
| Debian 12 | 5.6.1 | a package |
| Ubuntu 22.04 | 5.4.1 | the portable zip |
| AlmaLinux 9 (EPEL) | 5.6.0 | the portable zip; a package if asked for |

- **Luanti's own package server for Ubuntu** (`ppa:minetestdevs/stable`) has 5.18.1 for 24.04 and 26.04, and
  5.17.0 for 22.04. None of the three needs libpq, so they have no PostgreSQL.
- **Ubuntu 22.04's LuaJIT** calls itself `2.1.0~beta3`, without the later date Debian 12's has. Luanti asks for
  one from 2021 or newer (`doc/compiling/linux.md`). Whether it works all the same wasn't tried.
- **Its libraries' versions are new enough** on each release that gets a package. `recipe.md` says which
  packages have been built.

## Processors

Everything above is for x64. For ARM64, looked up the same day: Fedora 45 and openSUSE Tumbleweed have their own
5.18.1; Debian 12 and 13 and Ubuntu 24.04 and 26.04 have every library our packages are built with; Arch has no
official ARM. The images in `versions.sh` have an ARM64 part under the same checksum, so the recipe does as
it is on an ARM computer: GitHub built and checked all four there.

## Game and server

Debian, Ubuntu, Fedora, AlmaLinux and Arch each have the server as a package apart from the game. Debian's puts
the programs in `/usr/games`, and its server package also sets up a service (`luanti-server.service`) with
`/etc/luanti/default.conf`. Ours has the program alone.

## The rules

- **Debian** (policy 4.13): a package should use the libraries already in Debian, not copies of them.
- **Fedora:** what can be built against system libraries "MUST be built against system libraries".
- **Windows:** the libraries lie beside the program, the first place Windows looks for an ordinary one.
  The official zip does so.
- **Mac:** one `luanti.app` with everything inside. Homebrew installs the official one (`brew install --cask
  luanti`), which has no PostgreSQL.
