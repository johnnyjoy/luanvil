# Decisions

What was decided, by whom and why, so nobody has to work it out again. "Owner" means the
project's owner decided it in the conversation of 2026-12-27. "Proposed" means it was recommended to the owner and not
refused, but not confirmed in words either: follow it, and say so when it matters.

## Decided by the owner

- **The project is called Luanvil** (Luanti + anvil). On 2026-12-27 GitHub had no repository and no
  account of that name.
- **It makes builds of Luanti with SQLite and PostgreSQL.** The official Windows and Mac files have no
  PostgreSQL, and there is no official Linux file at all.
- **The repository is `https://github.com/johnnyjoy/luanvil`,** branch `main`. The owner made it and gave its
  address on 2026-12-28. Nothing has been pushed to it yet.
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
- **Per player, not for the whole computer.** The launcher unpacks a build in its own folder. No
  administrator's password, no clash with a Luanti the system has.
- **One Linux zip for each processor (x64, ARM64), for all distributions with glibc,** tested on many of
  them. No `.deb`, `.rpm` and so on at first: each family has its own recipe and library names, updates
  need signed package servers, the package clashes with the distribution's own Luanti, and installing
  needs the password. They can be added one at a time if people ask.
- **Alpine and other systems without glibc aren't covered.** They have their own package.
- **We carry the libraries; the system gives only what must match it:** glibc, the graphics driver
  (OpenGL), and the display and sound systems.
- **Built on an old system,** AlmaLinux 8 (glibc 2.28), since a program runs on its own glibc or a newer
  one, never on an older. AlmaLinux 8 is supported until 2029-05-31. Debian 11 (glibc 2.31) was
  the first idea; its normal support ended in August 2024, its long-term support 2026-08-31.
- **LevelDB stays in,** because the official Windows build has it and players may have such worlds. Redis,
  SpatialIndex and the ncurses console stay out: the official Windows build has none of them.
- **Luanti's own update notice is off** (`ENABLE_UPDATE_CHECKER=FALSE`): it would send players to the
  official download, which has no PostgreSQL. The launcher tells of updates instead.
- **Order:** Linux x64 and Windows x64, then Linux ARM64, then Mac, then Steam if wanted. Windows ARM64
  and Windows 32-bit only if asked for.
- **Steam, later, is another shop window for the same files,** not another build.

## What carrying the libraries costs

When curl, OpenSSL, libpq, SQLite, FreeType, libpng or another library we carry has a security fix, the
player's system can't deliver it. **We must rebuild and release,** and the launcher must bring it to the
player. A build that is never renewed becomes a danger. This needs, from the first public release:

- somebody or something that notices (`plan.md`, step 8),
- a rebuild of the same Luanti with a fourth version number (`launcher-contract.md`, rule 3),
- a launcher that updates the Luanti it installed. It doesn't yet.

## For the owner to decide

| Question | Recommended | Needed before |
|---|---|---|
| Which name and e-mail address do its commits carry? Until then this repository's own git setting is a made-up one, so that no private address gets into the history | GitHub's `noreply` address | the first push |
| Which licence do our own scripts have? | LGPL-2.1-or-later, as Luanti | step 4 of the plan |
| Is the name "Luanti" fine in file names and descriptions? | Yes, always with "unofficial". Asking the Luanti team first is a courtesy that costs little | the first public release |
| Does the Mac app need Apple's signature? | Not for downloads made by the launcher; yes for people who download it with a browser (Apple's yearly fee) | the first Mac release |
