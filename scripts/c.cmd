echo OFF
set DIR=%1
if "%DIR%" == "aman"  (
  title %DIR%
  cd %GITS%/joeis-lite/internal/fischer/aman
)
if "%DIR%" == "common"  (
  title %DIR%
  cd %GITS%/OEIS-mat/common
)
if "%DIR%" == "constant"  (
  title %DIR%
  cd %GITS%/OEIS-mat/constant
)
if "%DIR%" == "contrib"  (
  title %DIR%
  cd %GITS%/OEIS-mat/contrib
)
if "%DIR%" == "data"  (
  title %DIR%
  cd %GITS%/OEIS-mat/data
)
if "%DIR%" == "dbat"  (
  title %DIR%
  cd %GITS%/dbat
)
if "%DIR%" == "fasces"  (
  title %DIR%
  cd %GITS%/fasces
)
if "%DIR%" == "holrec"  (
  title %DIR%
  cd %GITS%/OEIS-mat/holrec
)
if "%DIR%" == "joeis"  (
  title %DIR%
  cd %GITS%/joeis
)
if "%DIR%" == "lite"  (
  title %DIR%
  cd %GITS%/joeis-lite/internal/fischer
)
if "%DIR%" == "oeisdata"  (
  title %DIR%
  cd %GITS%/oeisdata
)
if "%DIR%" == "parms"  (
  title %DIR%
  cd %GITS%/joeis-lite/internal/fischer/parms
)
if "%DIR%" == "ramath"  (
  title %DIR%
  cd %GITS%/ramath/src/main/java/org/teherba/ramath
)
if "%DIR%" == "reflect"  (
  title %DIR%
  cd %GITS%/joeis-lite/internal/fischer/reflect
)
if "%DIR%" == "robot"  (
  title %DIR%
  cd %GITS%/OEIS-mat/robot
)
if "%DIR%" == "scripts"  (
  title %DIR%
  cd %GITS%/OEIS-mat/scripts
)
if "%DIR%" == "xtrans"  (
  title %DIR%
  cd %GITS%/xtrans/src/main/java/org/teherba/xtrans
)
