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

## Windows (x64 and ARM64, since v0.9.3-av.3)

Upstream's own Windows console port (the tty interface on the Win32
console, `sys/winnt`), built in the release workflow with NetHack 3.6's
`sys/winnt/Makefile.gcc` from cmd, as `sys/winnt/Install.nt` says
(`nhsetup.bat`, then the `install` target), with MSYS2's toolchains:
UCRT64 gcc on `windows-2025` for x64, CLANGARM64 clang on
`windows-11-arm` for ARM64 (its K&R-era pointer checks are warnings).
No GUI (`SKIP_NETHACKW=Y`), no tiles. Archives are
`evilhack-<target>.zip`: upstream's install folder (`nhdat093`,
`sysconf.template`, `symbols.template`, the Guidebook, the licence) with
`evilhack.exe` at the top. Saves go to `%LOCALAPPDATA%`, scores and bones
to `%PROGRAMDATA%`, the folders the Windows port uses when no `sysconf`
beside the program asks for portable paths. The source is unchanged;
what the build needed:

- `asciiverse/win-parsers.sh`: the level and dungeon compilers' parsers
  are made with bison and flex, as `sys/unix/Makefile.utl` makes them.
  The prebuilt copies in `sys/share` are NetHack 3.6's and stop at
  EvilHack's `dungeon.def` ("syntax error" at line 3), and the
  makefile's own steps for making them are cmd-only.
- `levcomp` writes `vaults.dat` (EvilHack's random vault list) where it
  runs, as there is no `PREFIX` on Windows; the workflow adds one line to
  `Makefile.gcc`'s level step that moves it to `dat`, where the data
  file is packed from.
- The makefile's recipes are cmd's (`copy`, `if exist`) but also call
  `test` and `ls`; MSYS2's two are put on the path from a folder of
  their own, without `sh.exe`, which would make make use sh.
- `TARGET_CPU=x64` and an empty `RESTARGET` (the makefile hard-codes a
  32-bit x86 resource).

- **macOS archives carried over.** The macOS archives in v0.9.3-av.3 are the ones
  from v0.9.3-av.2, unchanged: this release changed nothing the Mac build compiles
  (Windows-only code, behind `_WIN32`), and GitHub's Mac runners were
  oversubscribed. The workflow's `macos` job is off (`if: ${{ false }}`)
  and `macos-carry` downloads them instead; remove the `if` to build them
  again.
