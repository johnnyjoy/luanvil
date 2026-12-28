# Building on GitHub

`.github/workflows/build.yml` builds and checks on every push to `main`, and by hand. Written on 2026-12-28;
`plan.md` says how its runs went. The rest of this file is the design it comes from, and the limits are
from GitHub's own documentation, read on 2026-12-27.

**What it does today:** the Debian and Ubuntu packages on x64 and ARM64, Arch's on x64, the Mac app on both kinds, the portable Linux zip
on both too, and the Windows zip on x64. Each job builds, checks and keeps its files for three days. The Windows zip is then
tried on real Windows. **Not in it yet:** releases.

## What GitHub gives

- Its standard machines are free without limit for **public** repositories.
- Machines to use:

| Build | Machine | Notes |
|---|---|---|
| Linux x64 | `ubuntu-24.04` | builds inside the AlmaLinux 8 image |
| Linux ARM64 | `ubuntu-24.04-arm` | builds inside the same image for `aarch64` |
| Windows x64 | `ubuntu-24.04` | built from Linux, tried with Wine |
| Windows x64, trying it | `windows-2025` | runs the finished zip on real Windows |
| Mac Apple Silicon | `macos-15` | 3 processors, 7 GB |
| Mac Intel | `macos-15-intel` | 4 processors, 14 GB. Said to end in 2027; not checked |

- The others have 4 processors and 16 GB; every one has 14 GB of disk.
- Free accounts run 20 jobs at once, 5 of them Macs. A job may last 6 hours. One run may have 256 jobs
  made from a matrix.
- A repository's cache holds 10 GB. Files handed from job to job ("artifacts") may total 500 MB on a free
  account (whether that counts for public repositories wasn't clear): our zips are about 20 MB each, so keep them only a few days (`retention-days`).

## The workflow

The whole design, for when releases come: started by a push, by hand, and by a version tag.

1. **build**: a matrix with one job for each system. It calls the same scripts a person runs, so there
   is one recipe. vcpkg's finished libraries (`work/vcpkg-cache`) are kept in GitHub's cache under a key
   made from `versions.sh`, `manifest/`, `ports/` and `triplets/`.
2. **check**: each zip on many systems at once. `check-linux.sh` does its eight distributions in one job.
   Every check fetches Luanti's source too (`source.sh`), for `games/devtest`. `check-windows.sh` needs
   Wine, which `ubuntu-24.04` doesn't have: install it. The Windows zip also runs on `windows-2025`, with
   the same script and the PostgreSQL that machine has. Each Mac zip runs on its own kind of Mac.
3. **release**, only for a tag and only when every check passed: makes a **draft** release with the zips.
   A person looks at it and publishes it. Until then the launcher can't see it.

## Rules for it

- Name every action used by its full commit, not by a tag that can be moved. Newest on 2026-12-27:
  `actions/checkout` 7.0.1, `actions/cache` 6.1.0, `actions/upload-artifact` 7.0.2,
  `actions/download-artifact` 8.0.2, `actions/attest-build-provenance` 4.2.2.
- Give the workflow `permissions: contents: read`; only the release job gets `contents: write`.
- GitHub now recommends `actions/attest` to new users; it does the same. Look up its newest commit.
- `attest-build-provenance` lets anyone verify that a zip came from this repository's own workflow. It
  needs `id-token: write` and `attestations: write` in the job that uses it.
- No secrets are needed for Linux and Windows. Apple's signing would need some, later.
- Don't build for pull requests from strangers with any right to write.
- Luanti's own Windows libraries come from one person's server (`minetest.kitsunemimi.pw`, over plain
  http, checked by SHA-256). If it is down the Windows build stops: keep `work/windows-<version>/build/libs` in
  the cache too.
