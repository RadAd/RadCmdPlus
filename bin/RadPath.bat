@echo off
rem Delayed expansion stays off so PATH entries containing ! or ^ are not changed
setlocal DisableDelayedExpansion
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
    "{white}%~n0{reset} {yellow}add{reset} [/end] {lt}{yellow}target{reset}{gt} ...      Add directories to the start of path (or /end for end)"
    "{white}%~n0{reset} {yellow}addend{reset} {lt}{yellow}target{reset}{gt} ...        Add directories to the end of path"
    "{white}%~n0{reset} {yellow}remove{reset} {lt}{yellow}target{reset}{gt} ...        Remove directories from the path"
    "{white}%~n0{reset} {yellow}list{reset}                        List directories in the path"
) do call RadColorEcho %%~i
goto :eof

:add
set "_mode=add"
goto :add_common

:addend
set "_mode=addend"
goto :add_common

:add_common
if /i "%~1" == "/end" (set "_mode=addend" & shift /1)
if "%~1" == "" (echo Missing target>&2 & exit /b 1)
set "_add="
set "_any="
:collect_loop
if "%~1" == "" goto :collect_done
if /i "%~1" == "/end" (set "_mode=addend" & shift /1 & goto :collect_loop)
call :checkdir "%~1" || exit /b 1
set "_k=%~dpnx1"
call :inpath
if defined _found (
    if not defined RADPATH_QUIET echo Path already added: %1>&2
) else (
    set "_any=1"
    if defined _add (set "_add=%_add%;%~dpnx1") else set "_add=%~dpnx1"
)
shift /1
goto :collect_loop
:collect_done
if not defined _any exit /b 1
if "%_mode%"=="addend" (endlocal & set "PATH=%PATH%;%_add%") else (endlocal & set "PATH=%_add%;%PATH%")
goto :eof

:remove
rem Rebuild PATH without the matching entries. Matches whole entries only
rem (case-insensitive, quotes and trailing backslash ignored), so partial
rem matches can't leave fragments behind. With several targets, PATH is
rem rebuilt once instead of once per target.
if "%~2" == "" goto :remove_one
set "_new="
set "_found="
set "_p=%PATH:"=%"
set "_rest=%_p%"
:remove_multi_loop
if not defined _rest goto :remove_multi_done
set "_e="
for /f "tokens=1* delims=;" %%a in ("%_rest%") do (
    set "_e=%%a"
    set "_rest=%%b"
)
if not defined _e (
    set "_rest="
    goto :remove_multi_loop
)
set "_c=%_e%"
if "%_c:~-1%"=="\" set "_c=%_c:~0,-1%"
set "_match="
for %%t in (%*) do (
    if /i not "%%~t"=="/q" if /i not "%%~t"=="remove" (
        if /i "%_c%"=="%%~t" set "_match=1"
        if /i "%_c%\"=="%%~t" set "_match=1"
    )
)
if defined _match (
    set "_found=1"
) else (
    if defined _new (set "_new=%_new%;%_e%") else set "_new=%_e%"
)
goto :remove_multi_loop
:remove_multi_done
if not defined _found ((if not defined RADPATH_QUIET echo Directory not in path: %1>&2) & exit /b 1)
endlocal & set "PATH=%_new%"
goto :eof

:remove_one
if "%~1" == "" (echo Missing target>&2 & exit /b 1)
set "_k=%~dpnx1"
if "%_k:~-1%"=="\" set "_k=%_k:~0,-1%"
set "_new="
set "_found="
set "_p=%PATH:"=%"
set "_rest=%_p%"
:remove_loop
if not defined _rest goto :remove_done
set "_e="
for /f "tokens=1* delims=;" %%a in ("%_rest%") do (
    set "_e=%%a"
    set "_rest=%%b"
)
if not defined _e (
    set "_rest="
    goto :remove_loop
)
set "_c=%_e%"
if "%_c:~-1%"=="\" set "_c=%_c:~0,-1%"
if /i "%_c%"=="%_k%" (
    set "_found=1"
) else (
    if defined _new (set "_new=%_new%;%_e%") else set "_new=%_e%"
)
goto :remove_loop
:remove_done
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
rem Sets _found if _k is a whole entry in PATH or the pending add list
set "_found="
set "_p=%PATH:"=%"
set "_t=%_k%"
if "%_t:~-1%"=="\" set "_t=%_t:~0,-1%"
for %%a in ("%_p:;=" "%") do if not "%%~a"=="" (
    if /i "%%~a"=="%_t%" set "_found=1"
    if /i "%%~a"=="%_t%\" set "_found=1"
)
if not defined _found if defined _add call :inaddlist
goto :eof

:inaddlist
rem Sets _found if _t is in the pending _add list (semicolon-separated)
for %%a in ("%_add:;=" "%") do if not "%%~a"=="" (
    if /i "%%~a"=="%_t%" set "_found=1"
)
goto :eof
