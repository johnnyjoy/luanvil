# Plan

Each step ends with a check. A step is done when its check passed and its facts are written down here.

## Where it stands (2026-12-28)

1. **Trial builds: made and checked, without LevelDB,** Luanti 5.18.1 for x64:

   | | Portable Linux zip | Windows zip | Ubuntu 24.04 packages |
   |---|---|---|---|
   | Holds | `luanti`, `luantiserver` | `luanti.exe` | `luanti`, `luanti-server`, `luanti-data` |
   | Size in bytes | 28,355,429 | 17,911,606 | 4,143,338, 2,293,608 and 4,662,896 |
   | Tried on | Debian 12 and 13, Ubuntu 22.04 and 26.04, Fedora 45, Arch, openSUSE Tumbleweed, AlmaLinux 9 | Wine | Ubuntu 24.04, installed over its own `minetest` |
   | Unit tests, map and mod storage in PostgreSQL 17 too | all pass: 363 for the client, 349 for the server | 362 of 363; the official zip fails the same one | all pass: 363 and 349 |
   | Downloads over https | works on each | works | works |

   The server's package needs no graphics or sound library. The portable programs load at a random address
   (PIE) since the last build, as the Ubuntu 24.04 game package does.

   **On GitHub** the first run (52366087167, 2026-12-28) built and checked all of it without help: the packages for
   Ubuntu 24.04 and 26.04 and Debian 12 and 13, each on x64 and ARM64, and both zips on x64. Every job
   passed, in 5 to 17 minutes. What it made was downloaded and looked at: each package
   is for the processor it says, needs LuaJIT and libpq, and has no LevelDB; both zips hold the same files as
   those built here.

   **Since then,** on 2026-12-28:

   - **Arch's packages** were built and checked here: every test passes, client and server, installed over Arch's own.
   - **Fedora 45's and openSUSE Tumbleweed's packages** too, x64, with the same result. On Fedora the old `minetest`
     is gone afterwards.
   - **The portable zip for ARM64** was built and checked on GitHub (run 52379244953), and passed at its first try.
   - **The Mac app for Apple Silicon** too, in the same run: 363 of 363 tests on macOS 15.8 with PostgreSQL 17, https
     works, 18,212,942 bytes, for macOS 12.3 and newer. It needs nothing but the Mac's own libraries. No window
     has been opened with it.
   - **The Mac app for Intel** crashed in its tests at first (why: `recipe.md`, Mac). With the cure it passes (run
     52399527629): 363 of 363 on macOS 15.8, https works, 18,729,710 bytes, for macOS 12.3 and newer. All 79 of its
     functions with large stacks now keep a frame pointer; 21 did not. No window has been opened with it either.
   - **The Windows zip on real Windows** (Windows Server 2025, PostgreSQL 17, on GitHub): 1 of 363 tests fails, the known
     `testLuaDestructors`; https works. It saw only Windows' own folder on its PATH, so the zip lacks no DLL.

   Seen once with earlier trial zips, by hand, with no log kept:

   - On real Windows 10 the zip starts, and the unit tests give the same single failure (no PostgreSQL there).
   - The official 5.18.1 Windows zip fails that same test under Wine.
   - On Ubuntu 24.04 a devtest game opened its window and drew the world, in software, with sound off.
2. **Done: this hand-over,** checked twice: once against the sources and the builds, once by a reader
   who had only these files. Nothing is released, and the launcher still gets the
   official builds.

**Not tried at all yet:** a game played by a person, sound, a real graphics card, the main menu's server
list, installing from ContentDB, and a whole world in PostgreSQL (players and passwords included).

## Next

**First of all:** the libraries' licence texts in the zips and the app (step 4); nothing is released without them.

3. **A real game with each build,** on Linux and on Windows. Use the game `devtest` (in Luanti's source,
   `games/devtest`) and a throwaway data folder, never the owner's.
   - **The engine alone:**
     - the main menu lists servers, and installs a mod from ContentDB;
     - a world with `backend`, `player_backend`, `auth_backend` and `mod_storage_backend` all `postgresql`
       in its `world.mt` is hosted with `--server`, joined with the client, built in, stopped and started
       again, and the building, the player's place and the password are still there. The unit tests cover
       the map and mod storage only.
   - **Through the launcher** ("Choose Luanti…" in a profile): play and host a SQLite world, with the
     game's window inside the launcher's. The launcher's own PostgreSQL worlds don't try our engine: it
     runs those in Docker with the official image.

   *Done when* all of that works on both systems, and the owner has heard the sound and seen it run on a
   real graphics card.
4. **Move the scripts out of `trial/`** into their lasting place (`build/`, `check/`), with processor and
   system as arguments where two builds share one. Add a `licences/` folder to each zip:
   - Luanti's own `LICENSE.txt` and `doc/lgpl-2.1.txt`, and where its source is;
   - Linux: vcpkg leaves each library's in `share/<library>/copyright`;
   - Windows: Luanti's ready-made libraries mostly come without theirs, so fetch those from each library's
     source, in the version used. libpq's is kept in `work/windows-…/libpq-…/COPYRIGHT`; the compiler's
     runtime is under llvm-mingw's `LICENSE.TXT`.

   The owner decides the licence of our own scripts before this step (`decisions.md`).
   *Done when* both zips are made and checked from the new place, and a check finds a licence file for
   every library inside.
5. **Put it on GitHub.** First the owner answers the questions in `decisions.md`. Then the workflow of
   `github.md`, for Linux x64 and Windows x64. Done but for the draft
   release: `check-windows.sh` runs on real Windows too.
   *Done when* a push builds and checks both without help, and a draft release has both.
6. **Linux ARM64** (`recipe.md`), the portable zip and the packages. `deb.sh` and `check-package.sh` take the
   processor of the computer they run on. `x64` is written out in `linux.sh`, `check-linux.sh` and the triplet's
   name, and the official `archlinux` image has no ARM version, so the ARM list goes without it.
   *Done when* it passes the same checks on GitHub's ARM machine.
7. **Mac, both kinds.** GitHub's Macs have no Docker, so `check-mac.sh` builds the PostgreSQL for the
   tests. Both kinds pass.
   *Done when* the unit tests pass on GitHub's Macs, PostgreSQL's too. A game on a real Mac is a separate
   check, for when there is one.
8. **Notice what goes stale,** before anything is public. A weekly job that tells when Luanti has a new
   release, or a library we carry a known hole (for example with OSV, <https://osv.dev>, from a list of
   what is inside).
   *Done when* a hole planted in a test list is reported.
9. **First public release, and the launcher's side** (`launcher-contract.md`, last part). The launcher
   sees neither drafts nor pre-releases, so try it first with a launcher whose `NEWEST` points at a test
   repository holding a full release.
   *Done when* the launcher gets it by itself on a computer without Luanti, on Linux and on Windows. The
   Mac's is checked when there is a Mac; until then its release says it is untried.

   Linux and Windows needn't wait for steps 6 and 7 if the owner wants them out sooner.
10. **Steam,** if the owner still wants it: the same files in another shop window.

## Known gaps

- Our `luanti-server` package sets up no service. Debian's does, so who puts ours in its place loses the
  service, though not the worlds. Fedora's has one too. The owner hasn't decided whether ours should.
- How the packages reach players isn't settled (`decisions.md`).
- libpq in the Windows build can't speak SSL (`recipe.md`). It isn't needed for a database on the same
  computer, and is left so until somebody asks.
- On Windows `TestLua` fails, in the official build too. Worth reporting to Luanti, if the owner agrees.
- A Linux desktop under Wayland alone, without XWayland, hasn't been tried: SDL's part for drawing window
  frames there (libdecor) isn't in, as AlmaLinux 8 doesn't have it.
- NVIDIA's own graphics driver hasn't been tried with the Linux build.
- Whether two builds from the same recipe are the same byte for byte hasn't been looked at.
- Neither zip has its libraries' licences yet (step 4). **Don't publish one before it does.**
