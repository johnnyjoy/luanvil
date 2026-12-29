# Decisions

What was decided, by whom and why, so nobody has to work it out again. "Owner" means the
project's owner decided it in the conversation of 2026-12-27. "Proposed" means it was recommended to the owner and not
refused, but not confirmed in words either: follow it, and say so when it matters.

## Decided by the owner

- **The project is called Luanvil** (Luanti + anvil). On 2026-12-27 GitHub had no repository and no
  account of that name.
- **It makes builds of Luanti with SQLite and PostgreSQL.** The official Windows and Mac files have no
  PostgreSQL, and there is no official Linux file at all. (Luanti's own package server for Ubuntu has Luanti
  without PostgreSQL: `platforms.md`.)
- **The repository is `https://github.com/johnnyjoy/luanvil`,** branch `main`. The owner made it and gave its
  address on 2026-12-28. The owner said to push on 2026-12-28.
  It is public.
- **Commits carry the name JJB and the e-mail address the owner gave** on 2026-12-28. Both are in this
  repository's own git setting; a new clone must set them again.
- **Each system gets Luanti in the way that is normal there** (2026-12-28), found by research and not by
  taste. What was found, and what follows for each system, is in `platforms.md`.
- **"We should cover all that is reasonable"** (2026-12-28), said of processors and distributions.
- **Arch gets packages like the others** (2026-12-28), though its own Luanti is current: leaving it out would look like
  a judgement on Arch. The README names every system on equal terms.
- **Fedora and openSUSE get packages too** (2026-12-28), for the same reason. On Fedora ours is called `luanti`
  and answers to `minetest`, Fedora's name for it, which it replaces.
- **No background service in the server packages** until the owner is convinced of one; the owner is looking into it
  (2026-12-28). Debian's and Fedora's have one.
- **The Mac app is made for Intel too** (2026-12-28): 28% of the official app's 5.18.1 downloads for Mac are Intel's,
  34% half a year earlier. It holds nothing else up, and goes when GitHub's Intel machines do or few want it.
- **LevelDB stays out** (2026-12-28). Our builds keep worlds in SQLite or PostgreSQL. A world kept in LevelDB must
  first be moved to SQLite with a Luanti that has LevelDB (`--migrate`).
- **It is a repository of its own,** apart from the launcher, so that neither is overloaded.
- **The builds are made on GitHub's build machines, side by side,** for every system.
- **"We could very well support all Linux distros on all platforms."** How that is done is proposed below.
- **The repository must hold everything a newcomer needs to take over.** Keep it so: a fact
  learned goes into these files in the same commit as the work.
- **Several Luanti versions can be kept side by side** (an old server beside the newest client), so old
  releases stay available.
- **Flatpak is not the way** and Flathub never is. Plain programs are preferred.
- **Signing for Windows waits** until the owner brings it up.

## Proposed

- **A recipe, not a fork.** This repository holds no Luanti source, only how to build it. Luanti's source
  is fetched at a fixed tag and built unchanged. If a change is ever needed, it is a small patch file with
  its reason, offered to Luanti first.
- **The same parts in every build:** the client with hosting (`--server`), LuaJIT, SQLite, PostgreSQL, curl,
  OpenSSL, sound and translations. A build that lacks one is a failed build. Redis, SpatialIndex, Prometheus
  and the text console stay out.
- **The server program of its own (`luantiserver`) comes with every Linux build,** as the distributions have it.
  Windows and Mac go without, as Luanti's own files for them do; `luanti --server` hosts there.
- **Debian and Ubuntu get the packages `luanti`, `luanti-server` and `luanti-data`,** built on each release with
  that release's libraries. They take the place of the distribution's own, named and divided as Debian does
  it. The launcher looks for `luanti` (`launcher-contract.md`).
- **x64 and ARM64 for everything on Linux;** other processors if somebody asks.
- **One portable Linux zip for each processor (x64, ARM64) is the way out for the rest,** such as Ubuntu 22.04.
  The launcher unpacks it in its own folder, without the administrator's password.
- **Alpine and other systems without glibc aren't covered.** They have their own package.
- **In the portable zip we carry the libraries; the system gives only what must match it:** glibc, the graphics driver
  (OpenGL), and the display and sound systems.
- **The portable zip is built on an old system,** AlmaLinux 8 (glibc 2.28), since a program runs on its own glibc or a newer
  one, never on an older. AlmaLinux 8 is supported until 2029-05-31. Debian 11 (glibc 2.31) was
  the first idea; its normal support ended in August 2024, its long-term support 2026-08-31.
- **Luanti's own update notice is off** (`ENABLE_UPDATE_CHECKER=FALSE`): it would send players to the
  official download, which has no PostgreSQL. The launcher tells of updates instead.
- **Order:** the packages for Debian and Ubuntu, Windows x64, Mac, then ARM64 for Linux, then Steam
  if wanted. Windows ARM64 and Windows 32-bit only if asked for.
- **Steam, later, is another shop window for the same files,** not another build.

## What carrying the libraries costs

This is about the Windows zip, the Mac app and the portable Linux zip. A Debian or Ubuntu package uses the
system's libraries, and the system renews them.

When curl, OpenSSL, libpq, SQLite, FreeType, libpng or another library we carry has a security fix, the
player's system can't deliver it. **We must rebuild and release,** and the launcher must bring it to the
player. A build that is never renewed becomes a danger. This needs, from the first public release:

- somebody or something that notices (`plan.md`, step 8),
- a rebuild of the same Luanti with a fourth version number (`launcher-contract.md`, rule 3),
- a launcher that updates the Luanti it installed. It doesn't yet.

## How packages reach players

Decided by the owner on 2026-12-28: a signed package server of our own, on GitHub Pages
(<https://johnnyjoy.github.io/luanvil>), filled by GitHub when a release is published. It has Debian and Ubuntu, whose
own Luanti is old, and Fedora, openSUSE and Arch. `winget` is left for last.

**`winget` gets an installer,** decided by the owner on 2026-12-29, as a zip loses its command at an upgrade (`recipe.md`, "Windows
x64"). Its worlds are in `%APPDATA%\Minetest`, as with Luanti's own `.exe`. Luanti's source has a note that the folder will become
`Luanti`. We follow when they do it, with whatever they do for the old folder.

- **The signing key** is for this alone: `Luanvil packages`, RSA 4096, no end date, fingerprint
  `3F57 6A1E 5218 9BBD C519 A9FD EC4C 40C2 96AF FFC3`. The private half is GitHub's secret `SIGNING_KEY`, and the owner keeps a
  copy. Never in this repository. Whoever has it can give software to everyone who added the server; if it is lost,
  everyone has to add the server again.
- **Where a system has a current Luanti of its own, ours comes first once the server is added** (a priority of 90 on Fedora and
  openSUSE, our part above Arch's own in `pacman.conf`): who adds it wants ours. A package installed by hand still gives way.
- **What is signed:** the lists, which hold each package's checksum; on Arch each package too, as it asks.
- **Homebrew's tap is this repository** (`Casks/`), so it needs no second one and no key to write to it. The app isn't
  signed with Apple: Homebrew's own list wouldn't take it, and a player has to allow it once.
- **Only the newest release is there.** A version takes about 115 MB, and Pages allows 1 GB, with 100 GB a month to download.

## For the owner to decide

| Question | Recommended | Needed before |
|---|---|---|
| Is the name "Luanti" fine in file names and descriptions? | Yes, always with "unofficial". Asking the Luanti team first is a courtesy that costs little | the first public release |
| Does the Mac app need Apple's signature? | Not for downloads made by the launcher; yes for people who download it with a browser (Apple's yearly fee) | the first Mac release |
