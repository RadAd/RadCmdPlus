@echo off
rem Delayed expansion is only on while printing, so paths containing ! are not changed
setlocal DisableDelayedExpansion
if "%~1" == "" goto :usage
if "%~1" == "/?" goto :usage
if not "%~2" == "" (echo Too many parameters>&2 & exit /b 1)
if not defined ESC set ESC=
set "_n=%~1"

rem A wildcard would match files that cmd would not run
set "_plain="
for /f "eol=* tokens=1 delims=*?" %%i in ("x%_n%x") do if "%%i" == "x%_n%x" set "_plain=1"
if not defined _plain (echo Wildcards are not supported: "%_n%">&2 & exit /b 1)

set "_hits="
set "_follow="
call :alias
call :search
if not defined _hits (echo Not found: "%_n%">&2 & exit /b 1)
exit /b 0

:alias
rem The console replaces aliases before cmd sees the command, so they come first
set "_text="
for /f "tokens=1,* delims==" %%i in ('doskey /macros 2^>nul ^| findstr /L /I /B /C:"%_n%="') do set "_text=%%j"
if not defined _text goto :eof
set "_type=alias"
set "_what=%_n%"
setlocal EnableDelayedExpansion
for /f "delims=" %%a in ("!_n!=!_text!") do endlocal & set "_what=%%a"
call :print
rem Aliases are not expanded again, so the command in an alias is only looked up as a command
call :first_word
if not defined _w goto :eof
set "_name=%_n%"
set "_n=%_w%"
set "_follow=1"
set "_hits="
call :search
if not defined _hits set "_what=%_n%" & set "_missing=1" & call :print_target
set "_n=%_name%"
set "_follow="
set "_hits=1"
goto :eof

:first_word
rem Sets _w to the command in _text, which can be quoted or a variable
set "_w="
setlocal EnableDelayedExpansion
if "!_text:~0,1!" == "@" set "_text=!_text:~1!"
set "_t=!_text:"=*!"
if "!_t:~0,1!" == "*" (
    for /f "tokens=1 delims=*" %%w in ("!_t!") do endlocal & set "_w=%%w"
) else (
    for /f "tokens=1" %%w in ("!_text!") do endlocal & set "_w=%%w"
)
if not defined _w goto :eof
if "%_w:~0,1%" == "%%" call set "_w=%_w%"
rem The variable can have parameters too, eg cd /d
if not exist "%_w%" for /f "tokens=1" %%w in ("%_w%") do set "_w=%%w"
goto :eof

:search
rem Finds _n in the order cmd does: built-in commands, current directory, path.
for %%b in (
    assoc break call cd chdir cls color copy date del dir dpath echo endlocal erase exit
    for ftype goto if keys md mkdir mklink move path pause popd prompt pushd rd rem ren
    rename rmdir set setlocal shift start time title type ver verify vol
) do if /I "%%b" == "%_n%" set "_type=built-in" & set "_what=%%b" & call :hit

rem With a directory in the name the path is not searched
set "_hasdir="
for /f "eol=* tokens=1 delims=\/:" %%i in ("x%_n%x") do if not "%%i" == "x%_n%x" set "_hasdir=1"
if defined _hasdir (
    for %%f in ("%_n%") do set "_base=%%~ff"
    call :try
    goto :eof
)
if not defined NoDefaultCurrentDirectoryInExePath set "_base=%CD%\%_n%" & call :try
set "_p=%PATH:"=%"
for %%a in ("%_p:;=" "%") do if not "%%~a" == "" set "_base=%%~a\%_n%" & call :try
goto :eof

:try
rem cmd only runs the exact name if it has an extension, then it tries each one in PATHEXT
for %%f in ("%_base%") do if not "%%~xf" == "" set "_file=%%~ff" & call :try_file
for %%e in (%PATHEXT:;= %) do for %%f in ("%_base%%%e") do set "_file=%%~ff" & call :try_file
goto :eof

:try_file
set "_attr="
for %%f in ("%_file%") do set "_attr=%%~af"
if not defined _attr goto :eof
if "%_attr:~0,1%" == "d" goto :eof
rem A directory can be in the path twice
for %%f in ("%_file%") do if defined seen[%%~f] goto :eof
if not defined _follow set "seen[%_file%]=1"
set "_prog="
if /I "%_file:~-4%" == ".bat" call :read_shim
if /I "%_file:~-4%" == ".cmd" call :read_shim
set "_type=file"
if defined _prog set "_type=shim"
set "_what=%_file%"
call :hit
goto :eof

:read_shim
rem Sets _prog if _file was written by RadShim
for /f "usebackq tokens=1,* delims==" %%i in ("%_file%") do if "%%i" == "@rem Prog" if not defined _prog set "_prog=%%~j"
goto :eof

:hit
rem For the command in an alias only the one that runs is of interest
if defined _follow if defined _hits goto :eof
set "_missing="
if defined _follow (call :print_target) else call :print
if not "%_type%" == "shim" goto :eof
set "_what=%_prog%"
if not exist "%_prog%" set "_missing=1"
call :print_target
goto :eof

:print
set "_color=%ESC%[32m"
set "_note="
if defined _hits set "_color=%ESC%[33m" & set "_note= [Shadowed]"
set "_hits=1"
set "_type=%_type%          "
setlocal EnableDelayedExpansion
echo(!_color!!_type:~0,10!%ESC%[0m!_what!!_color!!_note!%ESC%[0m
endlocal
set "_type=%_type: =%"
goto :eof

:print_target
set "_hits=1"
set "_note="
if defined _missing set "_note= [Not Exist]"
setlocal EnableDelayedExpansion
echo(          -^> !_what!%ESC%[31m!_note!%ESC%[0m
endlocal
goto :eof

:usage
for %%i in (
    "{white}%~n0{reset} - Show what a command name runs"
    ""
    "{white}%~n0{reset} {lt}{yellow}name{reset}{gt}"
    ""
    "Looks for aliases, built-in commands, then files in the current directory and the path."
    "The first one is what runs when typed at the prompt, the others are marked as shadowed."
    "Aliases and shims also show what they run."
) do call RadColorEcho %%~i
goto :eof
