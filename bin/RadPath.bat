@echo off
setlocal ENABLEDELAYEDEXPANSION
prompt $G$S
if "%~1" == "/q" shift /1 & set RADPATH_QUIET=true
set command=%~1& shift /1
if "%~1" == "/q" shift /1 & set RADPATH_QUIET=true

if not defined command (call RadPrintPath.bat & goto :eof)
if "%command%" == "add" goto :add
if "%command%" == "addend" goto :addend
if "%command%" == "remove" goto :remove
if "%command%" == "list" (call RadPrintPath.bat & goto :eof)
if "%command%" == "/?" goto :usage
echo Unknown command: %1>&2
goto :eof

:usage
for %%i in (
    "{white}%~n0{reset} - Path management"
    ""
    "{white}%~n0{reset} {yellow}add{reset} {lt}{yellow}target{reset}{gt}      Add a directory to the start of path"
    "{white}%~n0{reset} {yellow}addend{reset} {lt}{yellow}target{reset}{gt}   Add a directory to the end of path"
    "{white}%~n0{reset} {yellow}remove{reset} {lt}{yellow}target{reset}{gt}   Remove a directory from the path"
    "{white}%~n0{reset} {yellow}list{reset}              List directories in the path"
) do call RadColorEcho %%~i
goto :eof

:add
rem echo Adding %1
rem echo on
if not exist %1 (echo Directory doesn't exist: %1>&2 & exit /b 1)
call :inpath "%~dpnx1"
if defined _found ((if not defined RADPATH_QUIET echo Path already added: %1>&2) & exit /b 1)
endlocal
path %~dpnx1;%PATH%
goto :eof

:addend
rem echo Adding %1
rem echo on
if not exist %1 (echo Directory doesn't exist: %1>&2 & exit /b 1)
call :inpath "%~dpnx1"
if defined _found ((if not defined RADPATH_QUIET echo Path already added: %1>&2) & exit /b 1)
endlocal
path %PATH%;%~dpnx1
goto :eof

:remove
rem Rebuild PATH without the matching entries. Matches whole entries only
rem (case-insensitive, trailing backslash ignored), so partial matches can't
rem leave fragments behind.
set "_k=%~dpnx1"
if "!_k:~-1!"=="\" set "_k=!_k:~0,-1!"
set "_new=;"
set "_found="
for %%a in ("%PATH:;=" "%") do if not "%%~a"=="" (
    set "_e=%%~a"
    if "!_e:~-1!"=="\" set "_e=!_e:~0,-1!"
    if /i "!_e!"=="!_k!" (set "_found=1") else set "_new=!_new!;%%~a"
)
if not defined _found ((if not defined RADPATH_QUIET echo Directory not in path: %1>&2) & exit /b 1)
endlocal & set "PATH=%_new:~2%"
goto :eof

:inpath [dir]
rem Sets _found if dir is a whole entry in PATH (case-insensitive, trailing backslash ignored)
set "_found="
set "_k=%~1"
if "!_k:~-1!"=="\" set "_k=!_k:~0,-1!"
for %%a in ("%PATH:;=" "%") do if not "%%~a"=="" (
    set "_e=%%~a"
    if "!_e:~-1!"=="\" set "_e=!_e:~0,-1!"
    if /i "!_e!"=="!_k!" set "_found=1"
)
goto :eof
