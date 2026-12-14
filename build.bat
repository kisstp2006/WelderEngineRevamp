@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
set "config=Release"
if not "%~1"=="" set "config="
for %%C in (Debug Release RelWithDebInfo MinSizeRel) do if /i "%~1"=="%%C" set "config=%%C"
if not defined config goto usage
set "action=build"
if not "%~2"=="" set "action="
for %%A in (build configure pack prebuilt all docs open) do if /i "%~2"=="%%A" set "action=%%A"
if not defined action goto usage
set "channel=auto"
if not "%~3"=="" set "channel="
for %%V in (auto vs2026 insiders vs2022) do if /i "%~3"=="%%V" set "channel=%%V"
if /i "%~3"=="insider" set "channel=insiders"
if not defined channel goto usage
if not "%~4"=="" goto usage

setlocal EnableDelayedExpansion
set "vswhere=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%vswhere%" goto missing
pushd "%ProgramFiles(x86)%\Microsoft Visual Studio\Installer" || goto missing
set "stable="
set "preview="
set "vs2022="
set "insidersIDE="
set "vc=Microsoft.VisualStudio.Component.VC.Tools.x86.x64"
rem -prerelease includes stable instances too. Pair each path with its own flag.
for /f "usebackq tokens=1,*" %%A in (`.\vswhere.exe -products * -version "[18,19)" -prerelease -sort -requires %vc% -format text`) do (
  if /i "%%A"=="installationPath:" set "candidate=%%B"
  if /i "%%A"=="isPrerelease:" if "%%B"=="1" if not defined preview set "preview=!candidate!"
  if /i "%%A"=="isPrerelease:" if "%%B"=="0" if not defined stable set "stable=!candidate!"
)
for /f "usebackq delims=" %%V in (`.\vswhere.exe -products * -version "[17,18)" -latest -requires %vc% -property installationPath`) do set "vs2022=%%V"
if "%channel%"=="insiders" (
  for /f "usebackq tokens=1,*" %%A in (`.\vswhere.exe -version "[18,19)" -prerelease -sort -format text`) do (
    if /i "%%A"=="installationPath:" set "candidate=%%B"
    if /i "%%A"=="isPrerelease:" if "%%B"=="1" if not defined insidersIDE if exist "!candidate!\Common7\IDE\devenv.exe" set "insidersIDE=!candidate!\Common7\IDE\devenv.exe"
  )
)
popd
if "%channel%"=="auto" (
  set "channel=vs2022"
  if defined preview set "channel=insiders"
  if defined stable set "channel=vs2026"
)

set "generator=Visual Studio 18 2026"
set "out=Build\Win64-%config%"
set "vs=%stable%"
if "%channel%"=="vs2022" (
  set "generator=Visual Studio 17 2022"
  set "out=Build\Win64-VS2022-%config%"
  set "vs=%vs2022%"
)
if "%channel%"=="insiders" (
  if defined preview (
    set "vs=%preview%"
    set "out=Build\Win64-Insiders-%config%"
  ) else (
    if not defined insidersIDE goto missing
    echo Insiders has no x64 C++ tools. Using stable VS 2026 for compilation.
  )
)
if not defined vs goto missing
echo %generator% [%channel%] - "%vs%"
if defined insidersIDE echo Insiders IDE: "%insidersIDE%"
setlocal DisableDelayedExpansion
set "cmake=cmake.exe"
if exist "%ProgramFiles%\CMake\bin\cmake.exe" set "cmake=%ProgramFiles%\CMake\bin\cmake.exe"
if defined vs if exist "%vs%\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe" set "cmake=%vs%\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
"%cmake%" --version || goto failed

"%cmake%" -S . -B "%out%" -G "%generator%" "-DCMAKE_GENERATOR_INSTANCE=%vs:\=/%" -A x64 -DWELDER_WINDOWS_BUILD=ON -DCURL_STATIC_CRT=OFF -DWELDER_CONFIG=%config% -DCMAKE_POLICY_VERSION_MINIMUM=3.5 || goto failed
if "%action%"=="configure" goto done
if "%action%"=="open" goto open
if "%action%"=="docs" goto docs
if "%action%"=="pack" goto pack
if "%action%"=="build" (
  "%cmake%" --build "%out%" --config %config% --parallel 2 || goto failed
  goto done
)
"%cmake%" --build "%out%" --config %config% --parallel 2 --target WelderPrebuilt || goto failed
if "%action%"=="prebuilt" goto done
:pack
"%cmake%" --build "%out%" --config %config% --parallel 2 --target WelderPackages || goto failed
if "%action%"=="pack" goto done
where doxygen.exe >nul 2>nul || goto done
:docs
"%cmake%" --build "%out%" --config %config% --target WelderDocs || goto failed
goto done
:open
set "ide=%vs%\Common7\IDE\devenv.exe"
if defined insidersIDE set "ide=%insidersIDE%"
if not exist "%ide%" (
  echo This installation has Build Tools only. Select an installed Visual Studio IDE.
  goto failed
)
for %%S in (slnx sln) do if exist "%out%\Welder.%%S" (
  start "" "%ide%" "%CD%\%out%\Welder.%%S" || goto failed
  goto done
)
echo No Welder solution found.
goto failed
:missing
echo No compatible %channel% installation found. Install Desktop development with C++ and Windows SDK.
goto failed
:done
echo Done: %CD%\%out%
popd
exit /b 0
:usage
echo Usage: build.bat [Release^|Debug^|RelWithDebInfo^|MinSizeRel] [build^|configure^|pack^|prebuilt^|all^|docs^|open] [auto^|vs2026^|insiders^|vs2022]
:failed
popd
exit /b 1
