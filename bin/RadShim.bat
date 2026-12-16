@echo off
rem Delayed expansion stays off so paths containing ! are not changed
setlocal DisableDelayedExpansion
if not defined RADCMDPLUSUSERDIR set RADCMDPLUSUSERDIR=%LOCALAPPDATA%\RadCmdPlus
if not defined RADCMDPLUSALLDIR if defined ProgramW6432 set "RADCMDPLUSALLDIR=%ProgramW6432%\RadCmdPlus"
if not defined RADCMDPLUSALLDIR set "RADCMDPLUSALLDIR=%ProgramFiles%\RadCmdPlus"
if not defined RAD_SHIM_DIR set RAD_SHIM_DIR=%RADCMDPLUSUSERDIR%\Shims
set command=%~1

if not defined command (goto :usage)
if "%command%" == "create" shift & goto :create
if "%command%" == "check" shift & goto :check
if "%command%" == "list" shift & goto :list
if "%command%" == "remove" shift & goto :remove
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

set "_arg=%~1"
if not exist "%~1" (call RadColorEcho Cannot find target: {error}"%_arg:&={amp}%"{reset}>&2 & exit /b 1)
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
if "%~1" == "" (echo Missing shim name>&2 & exit /b 1)
set "_arg=%~1"
if exist "%RAD_SHIM_DIR%\%~1.bat" for /f "usebackq tokens=1,* delims==" %%i in ("%RAD_SHIM_DIR%\%~1.bat") do @(if "%%i"=="@rem Prog" set _=%%j)
if exist "%RAD_SHIM_DIR%\%~1.cmd" for /f "usebackq tokens=1,* delims==" %%i in ("%RAD_SHIM_DIR%\%~1.cmd") do @(if "%%i"=="@rem Prog" set _=%%j)
if not defined _ (call RadColorEcho Cannot determine shim program: {warning}"%_arg:&={amp}%"{reset}>&2 & exit /b 1)
if not exist %_% (call RadColorEcho Shim doesn't exist: {error}%_:&={amp}%{reset} & exit /b 1)
call RadColorEcho Shim exists: {green}%_:&={amp}%{reset}
goto :eof

:list
if /I "%~1" == "/all" (
  set "RAD_SHIM_DIR=%RADCMDPLUSALLDIR%\Shims"
  shift
)
if not "%~1" == "" (echo Too many parameters>&2 & exit /b 1)
if not defined ESC set ESC=
for %%f in ("%RAD_SHIM_DIR%\*.bat" "%RAD_SHIM_DIR%\*.cmd") do set "_file=%%~ff" & set "_name=%%~nxf" & call :list_one
exit /b 0

:list_one
call :read_shim
rem Not written by this script
if not defined _prog goto :eof
set "_color="
set "_note="
if not exist "%_prog%" set "_color=%ESC%[31m" & set "_note= [Not Exist]"
if "%_name:~24%" == "" set "_name=%_name%                        "& call set "_name=%%_name:~0,24%%"
setlocal EnableDelayedExpansion
echo(!_color!!_name! !_prog!!_note!%ESC%[0m
endlocal
goto :eof

:remove
set "_hint="
set _ERR=0
if /I "%~1" == "/all" (
  set "RAD_SHIM_DIR=%RADCMDPLUSALLDIR%\Shims"
  set "_hint= - /all needs an elevated prompt"
  shift
)
if "%~1" == "" (echo Missing shim name>&2 & exit /b 1)
:remove_next
if "%~1" == "" exit /b %_ERR%
set "_n=%~1"
call :remove_name
shift
goto :remove_next

:remove_name
rem Only a plain name: a path or wildcard could match files outside the shim directory
set "_plain="
for /f "eol=* tokens=1 delims=*?\/:" %%i in ("x%_n%x") do if "%%i" == "x%_n%x" set "_plain=1"
if not defined _plain (echo Not a shim name: "%_n%">&2 & set _ERR=1 & goto :eof)
set "_found="
if /I "%_n:~-4%" == ".bat" set "_file=%RAD_SHIM_DIR%\%_n%" & call :remove_file
if /I "%_n:~-4%" == ".cmd" set "_file=%RAD_SHIM_DIR%\%_n%" & call :remove_file
if not defined _found set "_file=%RAD_SHIM_DIR%\%_n%.bat" & call :remove_file
if not defined _found set "_file=%RAD_SHIM_DIR%\%_n%.cmd" & call :remove_file
if not defined _found (echo Shim not found: "%_n%">&2 & set _ERR=1)
goto :eof

:remove_file
if not exist "%_file%" goto :eof
set "_found=1"
call :read_shim
if not defined _prog (echo Not removing a file that is not a shim: "%_file%">&2 & set _ERR=1 & goto :eof)
set "_target=%_prog%"
call :delete_shim
rem create writes two shims for a program, eg foo.bat and foo.exe.bat: remove the other one too
for %%t in ("%_target%") do set "_pair1=%%~nxt.bat" & set "_pair2=%%~nt.bat"
set "_file=%RAD_SHIM_DIR%\%_pair1%" & call :remove_pair
set "_file=%RAD_SHIM_DIR%\%_pair2%" & call :remove_pair
goto :eof

:remove_pair
if not exist "%_file%" goto :eof
call :read_shim
if /I "%_prog%" == "%_target%" call :delete_shim
goto :eof

:delete_shim
rem del does not set errorlevel when it fails
del "%_file%" 2>nul
if exist "%_file%" (echo Cannot remove shim: "%_file%"%_hint%>&2 & set _ERR=1 & goto :eof)
call RadColorEcho Removed: {green}%_file:&={amp}%{reset}
goto :eof

:read_shim
rem Sets _prog to the target of the shim _file, or clears it if _file is not a shim
set "_prog="
for /f "usebackq tokens=1,* delims==" %%i in ("%_file%") do if "%%i" == "@rem Prog" if not defined _prog set "_prog=%%~j"
goto :eof

:usage
for %%i in (
    "{white}%~n0{reset} - Shim management"
    ""
    "{white}%~n0{reset} {yellow}create{reset} [/all] {lt}{yellow}target{reset}{gt}    Create a shim for the target executable (/all for all users, needs an elevated prompt)"
    "{white}%~n0{reset} {yellow}remove{reset} [/all] {lt}{yellow}name{reset}{gt}...   Remove shims by name"
    "{white}%~n0{reset} {yellow}list{reset} [/all]               List shims and their targets"
    "{white}%~n0{reset} {yellow}check{reset} {lt}{yellow}name{reset}{gt}              Check that the target of a shim exists"
    ""
    "Shims are created in directory: {white}%RAD_SHIM_DIR%{reset}"
    "or with /all in directory: {white}%RADCMDPLUSALLDIR%\Shims{reset}"
) do call RadColorEcho %%~i
goto :eof
