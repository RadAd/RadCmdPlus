@echo off

if "%~1" == "/?" goto :_usage

rem Delayed expansion is only on while printing, so ! and ^ in PATH are not changed
setlocal DisableDelayedExpansion
if not defined ESC set ESC=
set "_p=%PATH:"=%"
for %%a in ("%_p:;=" "%") do if not "%%~a" == "" (
    set "_e=%%~a"
    set "_color=%ESC%[31m"
    set "_note= [Not Exist]"
    if exist "%%~a" set "_note="
    if defined seen[%%~a] (
        set "_color=%ESC%[33m"
        set "_note= [Duplicate]"
    )
    set "seen[%%~a]=1"
    setlocal EnableDelayedExpansion
    if defined _note (echo(!_color!!_e!!_note!%ESC%[0m) else echo(!_e!
    endlocal
)
exit /b 0

:_usage
for %%i in (
    "{white}%~n0{reset} - print out path line by line"
    ""
    "Highlights duplicate entries and non-existant directories."
) do call RadColorEcho %%~i
goto :eof
