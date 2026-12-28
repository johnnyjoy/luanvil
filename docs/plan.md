# Plan

Each step ends with a check. A step is done when its check passed and its facts are written down here.

## Where it stands (2026-12-27)

1. **Done: the trial builds.** `trial/linux.sh` and `trial/windows.sh`, run from an empty `work/`, made both
   zips of Luanti 5.18.1 with SQLite and PostgreSQL.

   | | Linux x64 | Windows x64 |
   |---|---|---|
   | Zip | 20,110,792 bytes | 18,129,572 bytes |
   | Starts | Debian 12 and 13, Ubuntu 22.04 and 26.04, Fedora 45, Arch, openSUSE Tumbleweed, AlmaLinux 9 | Wine; Windows 10 |
   | Unit tests, with PostgreSQL 17 | all 368 pass on each of them | all but the one the official zip fails too (Wine) |
   | Downloads over https | works on each of them | not tried |
   | A game with a window | started, drawn in software, sound off | not tried |

   The Windows 10 run was of the first trial zip, made the same way, and without a PostgreSQL.
2. **Done: this hand-over.** Nothing is on GitHub, nothing is released, and the launcher still gets the
   official builds.

## Next

3. **A real game with each build.** Play and host with it through the launcher ("Choose Luanti…" in a
   profile), once with a SQLite world and once with a PostgreSQL one.
   *Done when* both build and walk, sound works, the server list loads, a mod installs from ContentDB,
   and the window comes inside the launcher's, on Linux and on Windows.
4. **Move the scripts out of `trial/`** into their lasting place (`build/`, `check/`), with processor and
   system as arguments where two builds share one. Add the licences: a `licences/` folder in each zip with
   the licence of every library inside (vcpkg leaves each in `share/<library>/copyright`), and ours.
   *Done when* both zips are made and checked from the new place.
5. **Put it on GitHub.** First the owner answers the questions in `decisions.md`. Then the workflow of
   `github.md`, for Linux x64 and Windows x64.
   *Done when* a push builds and checks both without help, and a draft release has both.
6. **Linux ARM64.** *Done when* it passes the same checks on GitHub's ARM machine.
7. **Mac, both kinds.** *Done when* the unit tests pass on GitHub's Macs, PostgreSQL's too. A game on a
   real Mac is a separate check, for when there is one.
8. **First public release,** then the launcher's side (`launcher-contract.md`, last part).
   *Done when* the launcher gets it by itself on a computer without Luanti, on each system.
9. **Keep it fresh.** A weekly job that tells when Luanti has a new release, or a library we carry a known
   hole (for example with OSV, <https://osv.dev>, from a list of what is inside).
   *Done when* a hole planted in a test list is reported.
10. **Steam,** if the owner still wants it: the same files in another shop window.

## Known gaps

- libpq in the Windows build can't speak SSL (`recipe.md`).
- On Windows `TestLua` fails, in the official build too. Worth reporting to Luanti, if the owner agrees.
- A Linux desktop under Wayland alone, without XWayland, hasn't been tried: SDL's part for drawing window
  frames there (libdecor) isn't in, as AlmaLinux 8 doesn't have it.
- NVIDIA's own graphics driver hasn't been tried with the Linux build.
- Whether two builds from the same recipe are the same byte for byte hasn't been looked at.
