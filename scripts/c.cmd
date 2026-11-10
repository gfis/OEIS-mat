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
