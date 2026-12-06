#!perl

# Generate a script that changes into some predefined directory, and set a short window title
# @(#) $Id$
# 2026-11-26, Georg Fischer
#
#:# Usage:
#:#   perl gen_changedir.pl [-win|-bash]
#--------------------------------------------------------
use strict;
use integer;
use warnings;
my $GITS =  $ENV{'GITS'};
my $system = ($ARGV[0] =~ "win") ? "win" : "bash";

print STDERR "# gen_changedir.pl: GITS=$GITS, system=\"$system\"\n";
my $PS1 = <<'GFis';
"\[\e]0;$TITLE\a\]${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$"
GFis
my $DIR;

my %known_dirs =
    ( "aman"    , "aman"
    , "dbat"    , "dbat"
    , "fasces"  , "fasces"
    , "joeis"   , "joeis"
    , "aman"    , "joeis-lite/internal/fischer/aman"
    , "lite"    , "joeis-lite/internal/fischer"
    , "parms"   , "joeis-lite/internal/fischer/parms"
    , "reflect" , "joeis-lite/internal/fischer/reflect"
    , "common"  , "OEIS-mat/common"
    , "constant", "OEIS-mat/constant"
    , "contrib" , "OEIS-mat/contrib"
    , "data"    , "OEIS-mat/data"
    , "holrec"  , "OEIS-mat/holrec"
    , "robot"   , "OEIS-mat/robot"
    , "scripts" , "OEIS-mat/scripts"
    , "oeisdata", "oeisdata"
    , "ramath"  , "ramath/src/main/java/org/teherba/ramath"
    , "xtrans"  , "xtrans/src/main/java/org/teherba/xtrans"
    );
    if ($system eq "win") {
    #----------------
        $DIR = "\%DIR\%";
        print <<'GFis'; # prolog
echo OFF
set DIR=%1
GFis
        my $DIR = "\%DIR\%";
        foreach my $short_dir (sort(keys(%known_dirs))) {
            my $path = "\%GITS\%/$known_dirs{$short_dir}";
            print <<"GFis"; # actions
if "\%DIR\%" == "$short_dir"  (
  title \%DIR\%
  cd $path
)
GFis
        print <<'GFis'; # epilog
GFis
        } # foreach
    #----------------
    } else { # Unix - bash
        $DIR = "\$DIR";
        print <<'GFis'; # prolog
function c () {
export DIR=$1
if false
then
  echo nothing
GFis
        foreach my $short_dir (sort(keys(%known_dirs))) {
            my $path = "\$GITS/$known_dirs{$short_dir}";
            print <<"GFis"; # actions
elif [ "$DIR" = "$short_dir" ]; then
  export TITLE=\$DIR
  echo "change to $DIR"
  cd $path
GFis
        } # foreach
        print <<"GFis"; # epilog
else
  echo -e "unknown directory \"\$DIR\""
fi
export PS1=$PS1
}
GFis
    #----------------
    }
__DATA__

echo OFF
set DIR=%1
if "%DIR%" == "common"  (
  title %DIR%
  cd %GITS%/OEIS-mat/%DIR%
)
if "%DIR%" == "contrib"  (
  title %DIR%
  cd %GITS%/OEIS-mat/%DIR%
)
if "%DIR%" == "data"  (
  title %DIR%
  cd %GITS%/OEIS-mat/%DIR%
)
if "%DIR%" == "dbat" (
  title %DIR%
  cd %GITS%/dbat
)
if "%DIR%" == "fasces" (
  title %DIR%
  cd %GITS%/fasces
)
if "%DIR%" == "joeis" (
  title %DIR%
  cd %GITS%/joeis
)
if "%DIR%" == "lite" (
  title %DIR%
  cd %GITS%/joeis-lite/internal/fischer
)
if "%DIR%" == "parms" (
  title %DIR%
  cd %GITS%/joeis-lite/internal/fischer/parms
)
if "%DIR%" == "reflect" (
  title %DIR%
  cd %GITS%/joeis-lite/internal/fischer/reflect
)
if "%DIR%" == "ramath" (
  title %DIR%
  cd %GITS%/ramath
)
if "%DIR%" == "robot" (
  title %DIR%
  cd %GITS%/OEIS-mat/%DIR%
)
if "%DIR%" == "scripts" (
  title %DIR%
  cd %GITS%/OEIS-mat/%DIR%
)
if "%DIR%" == "xtrans" (
  title %DIR%
  cd %GITS%/xtrans
)
