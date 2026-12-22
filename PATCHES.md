# Asciiverse patches

EvilHack by k21971, from [k21971/EvilHack](https://github.com/k21971/EvilHack)
at release `v0.9.3`, packaged for the Asciiverse.

**The game's source is unchanged.** Everything below is build
configuration, in files of our own under `asciiverse/`.

## Build

- `asciiverse/hints` replaces `sys/unix/hints/linux` for upstream's own
  `sys/unix/setup.sh`. It keeps upstream's options, including the curses
  interface, dumplogs and score and real time on the status line, and
  leaves out what is only for a public server: `DGAMELAUNCH`,
  `LIVELOG_ENABLE`, `DUMPHTML` and `TTY_TILES_ESCCODES`. Optimised
  (`-O2`) rather than a debug build.
- Saves are not compressed: upstream's build calls `/bin/gzip`, which
  isn't at that path on every system (macOS).
- Linux builds are static (Alpine); macOS uses the system's ncurses.
- The game links only the curses library `asciiverse/build.sh` passes
  (`WINLIB`): upstream's `Makefile.src` adds `-lncursesw`, which macOS
  doesn't have.
- `HAVE_TPUTS` is set for every build: `include/system.h` assumes
  `term.h` declares `tputs` only on glibc, so musl got the old
  declaration, which conflicts with ncurses'. On Linux also
  `_GNU_SOURCE`, which Alpine's fortify headers need before `curses.h`.
  The Alpine build installs `linux-headers` for `sys/vt.h`, which
  `sys/share/unixtty.c` uses on Linux.

## A playground for each player

NetHack-style games keep saves, bones, the score list and lock files in
one "playground" folder, normally shared by everyone on the machine and
written through a setgid binary. Here every player has their own, in
`${XDG_DATA_HOME:-~/.local/share}/evilhack`:

- The game is built without a fixed `VAR_PLAYGROUND`, and reads
  `sysconf` from the playground. The start script (`asciiverse/evilhack`)
  creates the playground, links the game data (`nhdat`, `symbols`,
  `license`, `sysconf`, `serverseed`) into it from the install, creates
  the score files and starts the game with `NETHACKDIR` pointing there.
- The system packages use the same start script as `/usr/bin/evilhack`,
  with the game in `/usr/lib/evilhack`. Nothing is setgid and there is no
  shared `/var/games` folder; scores are per player.

## sysconf

`asciiverse/sysconf` is upstream's `sys/unix/sysconf` for one local
player. The game settings and default options are upstream's. Changed:
nobody may use debug (wizard) mode, anyone may use explore mode;
dumplogs go to the playground's `dumplog/` folder; the server-only lines
(live log, HTML dumps, gdb paths) and the hardfought support line are
left out. Your own options go in `~/.evilhackrc`.

## Not built

- Windows (tried 2026-12-22, not built): EvilHack's Windows console
  port builds with NetHack 3.6's `sys/winnt/Makefile.gcc`, run from cmd
  as `sys/winnt/Install.nt` says (`nhsetup.bat`, then `mingw32-make -f
  Makefile.gcc install`). Five CI rounds on `windows-2025` (MSYS2 UCRT64
  gcc) and `windows-11-arm` (CLANGARM64 clang), with `TARGET_CPU=x64`,
  `SKIP_NETHACKW=Y`, an empty `RESTARGET` (the makefile hard-codes a
  32-bit x86 resource) and, for clang, its K&R pointer checks relaxed:
  `EvilHack.exe` itself built and linked on both. The data did not:
  the prebuilt level-compiler parser in `sys/share` does not read
  EvilHack's changed `dungeon.def` ("syntax error" at line 3), and
  generating it with MSYS2's bison and flex stopped in the makefile's
  cmd-style steps (`chdir` lines in `win/win32/levstuff-mingw32.mak`,
  under both `sh` and `cmd.exe`). Getting further means reworking that
  part of the makefile for MSYS2, a port of its own.

