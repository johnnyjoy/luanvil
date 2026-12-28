# Plan

Each step ends with a check. A step is done when its check passed and its facts are written down here.

## Where it stands (2026-12-27)

1. **Trial builds: made and tried, then the scripts were changed. Run them again first.**
   Both zips of Luanti 5.18.1 with SQLite and PostgreSQL were built and checked with the scripts of commit
   `bad6583`:

   | | Linux x64 | Windows x64 |
   |---|---|---|
   | Zip | 20,110,792 bytes | 18,129,572 bytes |
   | Starts | Debian 12 and 13, Ubuntu 22.04 and 26.04, Fedora 45, Arch, openSUSE Tumbleweed, AlmaLinux 9 | Wine |
   | Unit tests, map and mod storage in PostgreSQL 17 too | all 368 pass on each | all but the one the official zip fails too |
   | Downloads over https | works on each but openSUSE | not tried |

   Seen once with earlier trial zips, by hand, with no log kept:

   - On real Windows 10 the zip starts, and the unit tests give the same single failure (no PostgreSQL there).
   - The official 5.18.1 Windows zip fails that same test under Wine.
   - On Ubuntu 24.04 a devtest game opened its window and drew the world, in software, with sound off.

   A review then changed every script: folders named by version, a revision number, bounded waits, kept
   logs, an https check for Windows, and the fix for openSUSE (`OPENSSL_NO_AUTOLOAD_CONFIG` in the triplet
   file). **Since then only `windows.sh` has run to its end** (from an empty `work/`; it made its zip, which
   hasn't been checked). `linux.sh` was stopped halfway, and neither check script has run in its new form.
   That setting OpenSSL to read no file helps on openSUSE was seen with `OPENSSL_CONF=/dev/null`; that the
   triplet's line does the same is not yet shown.
2. **Done: this hand-over,** checked twice: once against the sources and the builds, once by a reader
   who had only these files. Nothing is on GitHub, nothing is released, and the launcher still gets the
   official builds.

**Not tried at all yet:** a game played by a person, sound, a real graphics card, the main menu's server
list, installing from ContentDB, and a whole world in PostgreSQL (players and passwords included).

## Next

**First of all:** run `trial/linux.sh`, `trial/windows.sh`, `trial/check-linux.sh` and
`trial/check-windows.sh`. *Done when* all four end without an error, openSUSE's https included; then put
the new sizes and results in the table above.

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
   `github.md`, for Linux x64 and Windows x64. The check on real Windows has to be written: a PowerShell
   script that does what `check-windows.sh` does, with a PostgreSQL, accepting only the known failure.
   *Done when* a push builds and checks both without help, and a draft release has both.
6. **Linux ARM64** (`recipe.md`). `x64` is written out in `linux.sh`, `check-linux.sh` and the triplet's
   name, and the official `archlinux` image has no ARM version, so the ARM list goes without it.
   *Done when* it passes the same checks on GitHub's ARM machine.
7. **Mac, both kinds.** GitHub's Macs have no Docker, so the PostgreSQL for the tests is installed there
   (Homebrew has it).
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

- libpq in the Windows build can't speak SSL (`recipe.md`).
- On Windows `TestLua` fails, in the official build too. Worth reporting to Luanti, if the owner agrees.
- A Linux desktop under Wayland alone, without XWayland, hasn't been tried: SDL's part for drawing window
  frames there (libdecor) isn't in, as AlmaLinux 8 doesn't have it.
- NVIDIA's own graphics driver hasn't been tried with the Linux build.
- Whether two builds from the same recipe are the same byte for byte hasn't been looked at.
- Neither zip has its libraries' licences yet (step 4). **Don't publish one before it does.**
