@echo off
setlocal
if "%~1" == "/?" goto :usage
if "%~1" == "" goto :list

goto :set
goto :eof

:usage
for %%i in (
    "{white}%~n0{reset} - Create an alias or print out list of aliases"
    ""
    "{white}%~n0{reset} [{yellow}name{reset}]=[{yellow}text{reset}]       - create an alias"
    "{white}%~n0{reset} [{yellow}name{reset}]              - display an alias"
    "{white}%~n0{reset} [{yellow}name{reset}]=             - delete an alias"
    "{white}%~n0{reset}                     - list all aliases"
) do call RadColorEcho %%~i
goto :eof

:list
doskey /macros
goto :eof

:set
if not "%~2"=="" goto :define
rem cmd drops the = from %1, so check the original text for "name=", which deletes the alias.
rem Not quoted, the same as doskey below, because the text can have its own quotes.
set _=%*
set "_=%_:"=%"
for /f "tokens=1" %%a in ("%_%") do set "_=%%a"
if not "%_:~-1%"=="=" goto :show
:define
doskey %*
goto :eof

:show
doskey /macros | findstr /I ^^%1=
goto :eof
