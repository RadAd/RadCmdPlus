@echo off
rem Delayed expansion stays off so PATH entries containing ! or ^ are not changed
setlocal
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
>&2 echo Unknown command: %command%
exit /b 1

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
call :checkdir "%~1" || exit /b 1
set "_k=%~dpnx1"
call :inpath
if defined _found ((if not defined RADPATH_QUIET echo Path already added: %1>&2) & exit /b 1)
endlocal & set "PATH=%~dpnx1;%PATH%"
goto :eof

:addend
call :checkdir "%~1" || exit /b 1
set "_k=%~dpnx1"
call :inpath
if defined _found ((if not defined RADPATH_QUIET echo Path already added: %1>&2) & exit /b 1)
endlocal & set "PATH=%PATH%;%~dpnx1"
goto :eof

:remove
rem Rebuild PATH without the matching entries. Matches whole entries only
rem (case-insensitive, quotes and trailing backslash ignored), so partial
rem matches can't leave fragments behind.
if "%~1" == "" (echo Missing target>&2 & exit /b 1)
set "_k=%~dpnx1"
set "_new="
set "_found="
call :split
for %%a in ("%_p:;=" "%") do if not "%%~a"=="" (
    set "_e=%%~a"
    call :match
    if defined _match (set "_found=1") else call :append
)
if not defined _found ((if not defined RADPATH_QUIET echo Directory not in path: %1>&2) & exit /b 1)
endlocal & set "PATH=%_new%"
goto :eof

:checkdir [dir]
rem Fails unless dir is an existing directory (attributes start with d)
if "%~1" == "" (echo Missing target>&2 & exit /b 1)
set "_attr="
for %%I in ("%~1") do set "_attr=%%~aI"
if not defined _attr (echo Directory doesn't exist: %1>&2 & exit /b 1)
if not "%_attr:~0,1%" == "d" (echo Not a directory: %1>&2 & exit /b 1)
exit /b 0

:inpath
rem Sets _found if _k is a whole entry in PATH
set "_found="
call :split
for %%a in ("%_p:;=" "%") do if not "%%~a"=="" (
    set "_e=%%~a"
    call :match
    if defined _match set "_found=1"
)
goto :eof

:split
rem _p is PATH without quotes, so quoted entries don't break the
rem "%_p:;=" "%" split
set "_p=%PATH:"=%"
goto :eof

:match
rem Sets _match if entry _e equals _k (case-insensitive, trailing backslash ignored)
setlocal EnableDelayedExpansion
set "_c=!_e!"
set "_t=!_k!"
if "!_c:~-1!"=="\" set "_c=!_c:~0,-1!"
if "!_t:~-1!"=="\" set "_t=!_t:~0,-1!"
set "_m="
if /i "!_c!"=="!_t!" set "_m=1"
endlocal & set "_match=%_m%"
goto :eof

:append
rem Adds entry _e to _new (the entry is kept, minus any quotes)
if not defined _new set "_new=%_e%"& goto :eof
set "_new=%_new%;%_e%"
goto :eof
