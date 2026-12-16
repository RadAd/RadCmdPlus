@echo off
setlocal
if not defined RADCMDPLUSUSERDIR set RADCMDPLUSUSERDIR=%LOCALAPPDATA%\RadCmdPlus
if not defined RADCMDPLUSALLDIR if defined ProgramW6432 set "RADCMDPLUSALLDIR=%ProgramW6432%\RadCmdPlus"
if not defined RADCMDPLUSALLDIR set "RADCMDPLUSALLDIR=%ProgramFiles%\RadCmdPlus"
if not defined RAD_SHIM_DIR set RAD_SHIM_DIR=%RADCMDPLUSUSERDIR%\Shims
set command=%~1

if not defined command (goto :usage)
if "%command%" == "create" shift & goto :create
if "%command%" == "check" shift & goto :check
if "%command%" == "/?" goto :usage
>&2 echo Unknown command: %1
exit /b 1

:create
set "_hint="
if /I "%~1" == "/all" (
  set "RAD_SHIM_DIR=%RADCMDPLUSALLDIR%\Shims"
  set "_hint= - /all needs an elevated prompt"
  shift
)
if "%~1" == "" (echo Missing target>&2 & exit /b 1)
if not "%~2" == "" (echo Too many parameters>&2 & exit /b 1)

if not exist "%~1" (call RadColorEcho Cannot find target: {error}%1{reset}>&2 & exit /b 1)
for %%d in ("%RAD_SHIM_DIR%\.") do set "_dir=%%~fd"
if /I "%~dp1" == "%_dir%\" (echo Target is already in the shim directory: "%~f1">&2 & exit /b 1)
if not exist "%RAD_SHIM_DIR%" md "%RAD_SHIM_DIR%" 2>nul || (echo Cannot create directory: "%RAD_SHIM_DIR%"%_hint%>&2 & exit /b 1)
rem Write the full path: a relative target would only work from the current directory
set "_target=%~f1"
call RadColorEcho Shim: {info}%_target:&={amp}%{reset}
if /I "%~x1" == ".bat" (
  call :write_shim "%RAD_SHIM_DIR%\%~nx1" || exit /b 1
) else if /I "%~x1" == ".cmd" (
  call :write_shim "%RAD_SHIM_DIR%\%~nx1" || exit /b 1
) else (
  call :write_shim "%RAD_SHIM_DIR%\%~nx1.bat" || exit /b 1
  call :write_shim "%RAD_SHIM_DIR%\%~n1.bat" || exit /b 1
)
goto :eof

:write_shim
rem echo Write: %1
rem Only replace files written by this script
if exist %1 findstr /B /C:"@rem Prog=" %1 > NUL || (echo Not replacing a file that is not a shim: %1>&2 & exit /b 1)
2>nul (
  > %1 echo.@rem Prog="%_target%"
) || (echo Cannot write shim: %1%_hint%>&2 & exit /b 1)
>> %1 echo.@"%_target%" %%*
goto :eof


:check
set _=
if exist "%RAD_SHIM_DIR%\%~1.bat" for /f "usebackq tokens=1,* delims==" %%i in ("%RAD_SHIM_DIR%\%~1.bat") do @(if "%%i"=="@rem Prog" set _=%%j)
if exist "%RAD_SHIM_DIR%\%~1.cmd" for /f "usebackq tokens=1,* delims==" %%i in ("%RAD_SHIM_DIR%\%~1.cmd") do @(if "%%i"=="@rem Prog" set _=%%j)
if not defined _ (call RadColorEcho Cannot determine shim program: {warning}%1{reset}>&2 & exit /b 1)
if not exist %_% (call RadColorEcho Shim doesn't exist: {error}%_:&={amp}%{reset} & exit /b 1)
call RadColorEcho Shim exists: {green}%_:&={amp}%{reset}
goto :eof

:usage
for %%i in (
    "{white}%~n0{reset} - Shim management"
    ""
    "{white}%~n0{reset} {yellow}create{reset} [/all] {lt}{yellow}target{reset}{gt}    Create a shim for the target executable (/all for all users, needs an elevated prompt)"
    ""
    "Shims are created in directory: {white}%RAD_SHIM_DIR%{reset}"
    "or with /all in directory: {white}%RADCMDPLUSALLDIR%\Shims{reset}"
) do call RadColorEcho %%~i
goto :eof
