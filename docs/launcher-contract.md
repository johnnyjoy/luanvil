# What the launcher needs from a build

The launcher (a separate project; `LOCAL.md` says where it is) downloads a build,
checks it, unpacks it, runs it once and keeps it if it runs. A zip that breaks a rule below is mostly
refused or doesn't start. Breaking 1, 3, 14, 16 or 18 is worse: it seems to work, and players get an old
version, the wrong folder or a loose window. Every rule was read from the launcher's code on 2026-12-27, at its commit
`da5b618`; the file that sets it is named. Read that file again before changing anything here.

## The release

Read by `src-tauri/src/luanti_get.rs`.

1. **GitHub's newest release.** The launcher asks
   `https://api.github.com/repos/<owner>/<repo>/releases/latest`. A draft or a pre-release is never
   "latest": players are safe from both, and the launcher can't be tried with either (`plan.md`, step 9).
   A rebuild of an **older** Luanti
   (`5.17.0.1` when `5.18.1` is out) must be published with "Set as the latest release" off, or every
   player is offered the old one.
2. **The tag is numbers and dots only** (`is_version`): `5.18.1` or `5.18.1.2`. `v5.18.1`,
   `5.18.1-2` and `5.18.1-luanvil` are all refused. The tag also names the folder it is unpacked in.
3. **A rebuild of the same Luanti gets a fourth number:** `5.18.1`, then `5.18.1.1`, `5.18.1.2`.
   Versions are compared number by number, so these sort correctly.
4. **Each file has GitHub's own `digest`** (`sha256:…`) in the release's data. GitHub adds it when a
   file is uploaded; nothing to do, but a file without one is refused.
5. **Each file's address starts with** `https://github.com/<owner>/<repo>/releases/download/`.
6. **The file is chosen by the end of its name.** The first file with the right ending wins, so no
   other file of a release may end the same way.

| Computer | Ending today | Our file |
|---|---|---|
| Windows x64 | `-win64.zip` | `luanti-<tag>-win64.zip` |
| Windows 32-bit | `-win32.zip` | not built |
| Mac, Apple Silicon | `_arm64.zip` | `luanti_<tag>_macos_arm64.zip` |
| Mac, Intel | `_x86_64.zip` | `luanti_<tag>_macos_x86_64.zip` |
| Linux x64 | none: the launcher installs the distribution's package (below) | `luanti-<tag>-linux-x64.zip` |
| Linux ARM64 | none, as above | `luanti-<tag>-linux-arm64.zip` |

The Linux endings are ours to choose. They must not end in `_arm64.zip` or `_x86_64.zip`, which
would be taken for the Mac's.

## A Linux package

Read by `package()` in `luanti_get.rs` and `programs()` in `luanti_install.rs`, on 2026-12-28 at the same commit.

- The launcher asks `apt-cache policy`, `dnf info`, `pacman -Si` or `zypper info` for `luanti`, then for
  `minetest`, and installs what it finds with the system's own window for the password (`pkexec`).
- It takes the version's leading digits and dots: `5.18.1-0luanvil1~ubuntu24.04` is 5.18.1.
- It finds the program on the PATH, or in `/usr/games`.

So a package of ours needs no change in the launcher, if it is named `luanti` and the system's package
manager knows of it. A `.deb` the player installs by hand is found and used; one that only lies on GitHub isn't offered.

## The zip

Read by `luanti_get.rs` (`unpack`), `zip_unpack.rs` and `luanti_install.rs` (`PROGRAM_IN`).

7. **A `.zip`,** at most 4 GiB unpacked and 200,000 entries. Not `.tar.gz`: Luanti's own packaging
   makes a `.tar.gz` on Linux, so ours is zipped by hand.
8. **The program is at**
   - Windows: `bin/luanti.exe`
   - Linux: `bin/luanti`
   - Mac: `luanti.app/Contents/MacOS/luanti`
9. **At most one folder around it.** `luanti-5.18.1/bin/luanti` and `bin/luanti` both work. A
   folder that is the only thing at its level is taken off, and so on inwards. Keep to one all the same. The Mac's
   has `luanti.app` itself at the top.
10. **No links.** A symbolic link in the zip becomes a small text file. So no `libfoo.so.1` pointing
    to `libfoo.so.1.2.3`: link libraries into the program, or ship each as one real file under the
    exact name the program asks for.
11. **Only the program itself is made executable.** Every other file loses its permission to run. No
    start scripts, no helper programs. (`bin/luantiserver` in the Linux zip is for people who unpack it by hand;
    the launcher doesn't use it.)
12. **`<program> --version` answers within 5 seconds,** and its first line is `Luanti 5.18.1 (…)`. That
    it does so without a display is our own rule, as the checks have none. The launcher takes the second word, which must start with a digit.
13. **That version is Luanti's own, with nothing added.** Never set `VERSION_EXTRA`. The launcher
    looks the network protocol up by it, and starts PostgreSQL worlds with the Docker image
    `ghcr.io/luanti-org/luanti:<that version>` (`docker.rs`), so an invented version finds no image.

## When it runs

Read by `luanti.rs`, `settingtypes.rs` and `games.rs`.

14. **Linux and Mac: `LUANTI_USER_PATH` must work.** Each profile and world has its own user folder,
    and the launcher sets it with this variable. An engine built with `RUN_IN_PLACE=TRUE` ignores the
    variable, so on Linux and Mac it must be built with `RUN_IN_PLACE=FALSE`.
15. **Windows: `RUN_IN_PLACE=TRUE` is fine,** and is what the official zip has. The launcher starts
    it through links it makes in the user folder (`lay_out`), to `builtin`, `fonts`, `locale`,
    `client/shaders`, `textures/base` and `bin`. So these must sit beside `bin`, as in the official zip.
16. **`builtin/settingtypes.txt` is found** beside `bin` (`../builtin`), or in `../share/luanti/builtin`.
    The launcher reads the settings from it.
17. **One program plays and hosts.** The launcher starts servers with `luanti --server --world …
    --config … --port … --logfile …`. No separate `luantiserver` is needed.
18. **The game's window comes inside the launcher's** on Linux through X11. SDL must therefore have
    its X11 part (the Wayland part may be there too).

## What the launcher has to change

Work in the launcher's repository, not here, once the first release is out:

- `NEWEST` and `FILES` in `luanti_get.rs` point at this repository. They change together: a file whose
  address doesn't start with `FILES` is refused.
- `FILE_HERE` gets the two Linux endings. The distribution's package stays as the way out when ours
  doesn't run there; that way back has to be written, in `look()`.
- `package()` warns when the distribution's package is older than `newest()`. That would then compare it
  with our tags, a fourth number included.
- `programs()` in `luanti_install.rs` prefers a Luanti on the PATH or in the usual places to the one it
  downloaded. A player who has an old Luanti from the distribution would go on using that one.
- It updates a Luanti it installed. Today it doesn't, and carrying our own libraries makes updates
  necessary (see `decisions.md`).
- Its texts, in five languages, that say the download is Luanti's own.
- Hosting a PostgreSQL world without Docker becomes possible, since the engine then speaks to
  PostgreSQL itself. That is a separate decision.
