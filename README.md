# Luanvil

Unofficial builds of [Luanti](https://www.luanti.org), the free voxel game engine, with both SQLite and
PostgreSQL, for Linux, Windows and Mac.

Luanvil is a recipe, not a fork: Luanti's own source, unchanged, at a fixed version, with everything
needed to build it the same way again. It isn't made or approved by the Luanti team. Please bring
problems with these builds here, not to them.

**Nothing has been released yet.**

## What differs from Luanti's own downloads

- PostgreSQL can keep a world's map, players, passwords and mod data. That is Luanti's own feature; here
  it has been tested for the map and mod data so far.
- LevelDB is left out: worlds are kept in SQLite or PostgreSQL.
- For Linux there are packages for Debian and Ubuntu, and one zip that runs on most other distributions.
- Luanti's own notice of new versions is off, as it would lead to a download without PostgreSQL.

## Building

You need Docker, git, zip and unzip, on Linux.

    trial/linux.sh          # dist/luanti-5.18.1-linux-x64.zip
    trial/windows.sh        # dist/luanti-5.18.1-win64.zip
    trial/deb.sh ubuntu-24.04        # dist/luanti_….deb, luanti-server_….deb, luanti-data_….deb
    trial/check-linux.sh    # runs the Linux zip on eight distributions
    trial/check-windows.sh  # runs the Windows zip under Wine (which you need too)
    trial/check-deb.sh ubuntu-24.04  # installs the packages on that release and runs them

`docs/recipe.md` explains each step.

## Licence

Luanti is LGPL-2.1-or-later; its textures, its fonts and the libraries built in have licences of their own.
