@echo off

if "%~1" == "/?" goto :_usage

where sed.exe > NUL 2>&1 || (echo Unable to find sed.exe>&2 & exit /b)

setlocal ENABLEDELAYEDEXPANSION
if not defined ESC set ESC=
set NOT_EXIST={error}
set DUPLICATE={warning}
for /F "delims=" %%i in ('echo."%PATH:)=^)%" ^| sed.exe "s/;/""\n""/g"') do @if not %%i == "" call :process %%i
rem for %%i in (%PATH:)=^)%) do @if not %%i == "" call :process %%i
endlocal
goto :eof

:process
set "_=%~1"
set "_=%_:^=%"
for %%I in (" " : \ ( ")" "&" ) do @set "_=!_:%%~I=_!"

rem DIR_ARG keeps the ^) escapes for the if block below; call drops a
rem literal &, so pass it to RadColorEcho as {amp}
rem (call :process doubled the carets, undo that first)
set "DIR_ARG=%~1"
set "DIR_ARG=%DIR_ARG:^^=^%"
set "DIR_ARG=%DIR_ARG:&={amp}%"
set "DIR=%~1"
set "DIR=%DIR:^=%"

if defined %_% (
    call RadColorEcho %DUPLICATE%%DIR_ARG% [Duplicate]{reset}
) else if exist "%DIR%" (
    echo(!DIR!
) else (
    call RadColorEcho %NOT_EXIST%%DIR_ARG% [Not Exist]{reset}
)
set "%_%=1"
goto :eof

:_usage
for %%i in (
    "{white}%~n0{reset} - print out path line by line"
    ""
    "Highlights duplicate entries and non-existant directories."
) do call RadColorEcho %%~i
goto :eof
