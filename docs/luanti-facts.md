# Facts about Luanti's own build

Read from Luanti's source at tag `5.18.1`, commit `d4692a50d06084b2ad422a8c6b050693563225af`, on
2026-12-27. Paths are in that source. When a newer Luanti is built, check these again: they are what
the recipe rests on.

## Licence and the project's stand

- The engine is LGPL-2.1-or-later (`doc/lgpl-2.1.txt`, `COPYING.LESSER`); its textures and fonts have
  their own licences, listed in `LICENSE.txt`.
- Luanti's documentation says it is "absolutely not against unofficial forks", and objects to those
  with adverts or purchases, without source or without a licence
  (<https://docs.luanti.org/about/luanti-forks/>). No rule about the name or the logo was found.
  Nothing found is not the same as none exists.

## Options that matter

| Option | Default | What it does |
|---|---|---|
| `ENABLE_POSTGRESQL` | on | Uses `find_package(PostgreSQL)`. Without libpq it says "PostgreSQL not found!" and **carries on without it** |
| `ENABLE_LEVELDB`, `ENABLE_REDIS`, `ENABLE_SPATIAL`, `ENABLE_OPENSSL`, `ENABLE_CURL` | on | The same: used when found, left out quietly when not |
| `ENABLE_LUAJIT` / `REQUIRE_LUAJIT` | on / off | Without LuaJIT it uses the much slower bundled Lua. `REQUIRE_LUAJIT=TRUE` makes that an error |
| `SQLite3`, `Zstd`, `ZLIB`; with the client also `Freetype`, `Libzip` ≥ 1.7.2 | required | Stops without them |
| `RUN_IN_PLACE` | on for Windows, else off | On: files and the player's data are both in the folder above `bin`, and `LUANTI_USER_PATH` is ignored |
| `BUILD_CLIENT` / `BUILD_SERVER` | on / off | The client program also runs servers (`--server`) |
| `BUILD_UNITTESTS` | on | Puts `--run-unittests` in the program |
| `ENABLE_LTO` | on, except Mac and GCC for Windows | Luanti's own notes: on ARM Macs it makes the program crash |
| `ENABLE_UPDATE_CHECKER` | on in a release | Luanti's menu tells the player of new official versions |
| `VERSION_EXTRA` | empty | Adds text to the version. Never set it: see `launcher-contract.md`, rule 13 |
| `CUSTOM_SHAREDIR`, `CUSTOM_BINDIR`, `CUSTOM_LOCALEDIR`, … | empty | Where the files are installed |

Because a missing library is passed over quietly, **a build that succeeds can still lack PostgreSQL.**
Always check for `PostgreSQL backend enabled` in the configuring output, and run the PostgreSQL tests.
`--version` doesn't list the database backends.

## How it finds its files on Linux

`setSystemPaths()` in `src/porting.cpp`, with `RUN_IN_PLACE=FALSE`, takes the first of these that has
a `builtin` folder:

1. the folder fixed when it was built (`STATIC_SHAREDIR`), skipped when that is empty or `.`
2. `<program's folder>/../share/luanti`
3. `<program's folder>/..`

So a build made with prefix `/usr` would use **the distribution's** `/usr/share/luanti` when there is
one, with files of another version. `-DCUSTOM_SHAREDIR=.` avoids it: the first is skipped, and the
files go beside `bin`, laid out as in the Windows zip. Translations are looked for in `locale` beside
`builtin` first, so `-DCUSTOM_LOCALEDIR=locale` goes with it.

It logs a warning that the share folder was "found at" the third place. That is harmless.

## How the official files are made

| File | How |
|---|---|
| Windows zip, `.exe` | From Linux: `util/buildbot/buildwin64.sh`, with the llvm-mingw compiler (`util/buildbot/download_toolchain.sh`) and libraries already built, from `minetest.kitsunemimi.pw/llvm/`, checked against `util/buildbot/sha256sums.txt`. No libpq among them |
| Mac zips | On a GitHub `macos-15` machine: `util/ci/build_macos.sh`, libraries already built from `luanti-org/luanti_macos_deps`; PostgreSQL, LevelDB and Redis off. The job builds for macOS 11.3, but the files are named `macos12.3`; why wasn't found. The official ones hold a signature (`_CodeSignature`); whose wasn't checked |
| Windows, MSVC | Tested on every change, not released: `.github/workflows/windows.yml`, libraries from vcpkg (`vcpkg.json`), `ENABLE_POSTGRESQL=OFF` |
| Linux | No official file. `.github/workflows/linux.yml` only tests |

The official Windows zip is 17,822,232 bytes and has 19 DLLs beside the program: SQLite and LevelDB,
no PostgreSQL.

## Tests that come with it

- `luanti --run-unittests`: about 370 tests, some 10 seconds, no display needed. With
  `MINETEST_POSTGRESQL_CONNECT_STRING='host=… user=… password=… dbname=…'` set it also tests the map
  and mod storage on PostgreSQL, but not players or passwords. **Give it an empty database of its own:** it makes and changes tables.
- **Known failure on Windows:** `TestLua` / `testLuaDestructors` fails ("did_destruct"), so the tests
  end with exit code 1. The official 5.18.1 zip fails the same one under Wine, and our trial build
  fails it under Wine and on real Windows alike. So on Windows accept exactly this one failure and no other.
- `util/test_singleplayer.sh`: a short game drawn in software. Needs a display (`xvfb-run`) and
  `games/devtest`, which is in the source and not in a release zip.
- `util/test_multiplayer.sh`, `util/test_error_cases.sh`: need `RUN_IN_PLACE` builds in the source folder.

## Security of downloads

Luanti gives curl no certificate file (`src/httpfetch.cpp` sets only `CURLOPT_SSL_VERIFYPEER`), so the
curl we carry must find the system's certificates by itself. On Windows it uses the system's own.
