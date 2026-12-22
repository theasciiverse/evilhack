#!/bin/sh
# Writes the level and dungeon compilers' parsers (util/lev_yacc.c,
# util/lev_lex.c, include/lev_comp.h and the dgn_ ones) with bison and
# flex, the way sys/unix/Makefile.utl does, for the Windows build:
# upstream's prebuilt copies in sys/share are NetHack 3.6's and do not
# read EvilHack's grammar, and sys/winnt/Makefile.gcc's own steps for
# making them are cmd.exe-only (win/win32/*stuff-mingw32.mak). With these
# newer than the .y and .l files, the makefile uses them as they are.
#   sh asciiverse/win-parsers.sh      (needs bison and flex)
set -eu
cd "$(dirname "$0")/../util"
for p in lev dgn; do
  bison -y -d ${p}_comp.y
  sed -e "s#\"y.tab.c\"#\"${p}_yacc.c\"#" -e "s#y.tab.c:#${p}_yacc.c:#" y.tab.c > ${p}_yacc.c
  sed -e "s#\"y.tab.h\"#\"${p}_comp.h\"#" y.tab.h > ../include/${p}_comp.h
  rm -f y.tab.c y.tab.h
  flex ${p}_comp.l
  sed -e "s#\"lex.yy.c\"#\"${p}_lex.c\"#" -e 's#  *$##' \
      -e 's#static void yyunput#void yyunput#' lex.yy.c > ${p}_lex.c
  rm -f lex.yy.c
  touch ${p}_yacc.c ${p}_lex.c ../include/${p}_comp.h
done
