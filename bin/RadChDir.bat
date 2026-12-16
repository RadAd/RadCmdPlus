@echo off
setlocal ENABLEEXTENSIONS
set CHDIR=cd /d
rem /d is accepted like the built-in cd, but is always on
set "_d="
set "_w=%~1"
if defined _w set "_w=%_w:"=%"
if /I "%_w%"=="/d" shift /1 & set "_d=1"

rem Join the words: the built-in cd accepts an unquoted directory with spaces
set "_="
set "_many="
:join
set "_w=%~1"
if not defined _w goto :joined
set "_w=%_w:"=%"
if defined _ (set "_=%_% %_w%" & set "_many=1") else set "_=%_w%"
shift /1
goto :join
:joined
if not defined _many goto :have_dir
rem Joining loses repeated spaces and characters like , ; =
rem so use the original text, unless it has characters that are not safe to expand
if not "%_%"=="%_:&=%" goto :have_dir
if not "%_%"=="%_:|=%" goto :have_dir
if not "%_%"=="%_:<=%" goto :have_dir
if not "%_%"=="%_:>=%" goto :have_dir
set "_=%*"
for /f "tokens=*" %%a in ("%_:"=%") do set "_=%%a"
if defined _d for /f "tokens=*" %%a in ("%_:~2%") do set "_=%%a"
:trim
if "%_:~-1%"==" " set "_=%_:~0,-1%" & goto :trim

:have_dir

if not defined HOME set HOME=%HOMEDRIVE%%HOMEPATH%

if not defined _ (cd && goto :eof)
if "%_%"=="/?" goto :usage
if "%_%"=="-" if not defined RADCD_LAST (echo No previous directory>&2 & exit /b 1)
if "%_%"=="-" set "_=%RADCD_LAST%"
if "%_:~0,1%"=="~" set "_=%HOME%%_:~1%"
if "%_:~0,2%"=="\\" set CHDIR=pushd

rem %CD% expands before the cd runs, so it is the directory being left.
rem RADCD_LAST only changes when the cd succeeds.
if "%CHDIR%"=="pushd" goto :network
endlocal & %CHDIR% "%_%" && set "RADCD_LAST=%CD%" && call RadPostCd.bat
goto :eof

:network
for /f "tokens=1,2 delims=\" %%a in ("%_%") do set "_unc=\\%%a\%%b"
endlocal & pushd "%_%" && set "RADCD_LAST=%CD%" && set "RADCD_UNC=%_unc%" && call :mapped && call RadPostCd.bat
goto :eof

:mapped
rem Remember which share the temporary drive letter is for, so RadDirHistory can save the network path
set "RADCD_UNC_%CD:~0,1%=%RADCD_UNC%"
set "RADCD_UNC="
exit /b 0

:usage
for %%i in (
    "{white}%~n0{reset} - Change current directory"
    ""
    "{white}%~n0{reset} {lt}{yellow}dir{reset}{gt}       - change directory to dir"
    ""
    "Will always change drive when necessary (/d is accepted but not needed)"
    "Quotes are not needed around a dir with spaces"
    ""{white}-{reset}" will change to last directory"
    "Network drives will use pushd instead"
    ""{white}~{reset}" will expand to the home directory"
    ""
    "All batch files in {white}%LOCALAPPDATA%\RadCmdPlus\PostCd{reset} will be executed after current directory is changed."
) do call RadColorEcho %%~i
goto :eof
