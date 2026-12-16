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
set "_arg=%~1"
set "_k=%~dpnx1"
call :checkdir || exit /b 1
call :inpath
if defined _found (
    if not defined RADPATH_QUIET echo Path already added: "%_arg%">&2
) else (
    set "_any=1"
    if defined _add (set "_add=%_add%;%~dpnx1") else set "_add=%~dpnx1"
)
shift /1
goto :collect_loop
:collect_done
if not defined _any exit /b 1
rem PATH entries can have quotes, so never expand it with %PATH% here: ) or & in them
rem would be parsed. Use !PATH! and carry the result past endlocal in %%p
setlocal EnableDelayedExpansion
if "%_mode%"=="addend" (set "_new=!PATH!;!_add!") else set "_new=!_add!;!PATH!"
for /f delims^=^ eol^= %%p in ("!_new!") do endlocal & endlocal & set "PATH=%%p"
goto :eof

:remove
rem Rebuild PATH without the matching entries. Matches whole entries only
rem (case-insensitive, quotes and trailing backslash ignored), so partial
rem matches can't leave fragments behind. With several targets, PATH is
rem rebuilt once instead of once per target.
if "%~1" == "" (echo Missing target>&2 & exit /b 1)
set "_add="
set "_targets="
:remove_collect
if "%~1" == "" goto :remove_collected
set "_arg=%~1"
set "_k=%~dpnx1"
call :inpath
rem An entry can also be in PATH exactly as given, eg a relative one
if not defined _found (set "_k=%~1" & call :inpath)
if defined _found (
    if defined _targets (set "_targets=%_targets%;%_t%") else set "_targets=%_t%"
) else (
    if not defined RADPATH_QUIET echo Directory not in path: "%_arg%">&2
)
shift /1
goto :remove_collect
:remove_collected
if not defined _targets exit /b 1
set "_new="
set "_rest=%PATH:"=%"
:remove_loop
if not defined _rest goto :remove_done
set "_e="
for /f "tokens=1* delims=;" %%a in ("%_rest%") do (
    set "_e=%%a"
    set "_rest=%%b"
)
if not defined _e goto :remove_done
set "_c=%_e%"
if "%_c:~-1%"=="\" set "_c=%_c:~0,-1%"
set "_match="
for %%t in ("%_targets:;=" "%") do if /i "%_c%"=="%%~t" set "_match=1"
if not defined _match (
    if defined _new (set "_new=%_new%;%_e%") else set "_new=%_e%"
)
goto :remove_loop
:remove_done
endlocal & set "PATH=%_new%"
goto :eof

rem Uses variables, not arguments, because call doubles any ^ in them
:checkdir
rem Fails unless _k is an existing directory (attributes start with d)
set "_attr="
for %%I in ("%_k%") do set "_attr=%%~aI"
if not defined _attr (echo Directory doesn't exist: "%_arg%">&2 & exit /b 1)
if not "%_attr:~0,1%" == "d" (echo Not a directory: "%_arg%">&2 & exit /b 1)
exit /b 0

:inpath
rem Sets _found if _k is a whole entry in PATH or the pending add list
rem and _t to _k without a trailing backslash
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
