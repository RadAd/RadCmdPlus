@echo off
setlocal
if not defined RADCMDPLUSDIR set "RADCMDPLUSDIR=%~dp0..\"
if not defined RADCMDPLUSUSERDIR set "RADCMDPLUSUSERDIR=%LOCALAPPDATA%\RadCmdPlus"
for %%i in ("%RADCMDPLUSDIR%\Startup") do set "_SRC=%%~fi"
set "_DST=%RADCMDPLUSUSERDIR%\Startup"
set "_COLOR=%~dp0RadColorEcho.bat"
set _ERR=0
set "command=%~1"

if not defined command (goto :usage)
if /I "%command%" == "list" goto :list
if /I "%command%" == "install" shift & goto :install
if /I "%command%" == "uninstall" shift & goto :uninstall
if "%command%" == "/?" goto :usage
>&2 echo Unknown command: %1
exit /b 1

:list
for %%f in ("%_SRC%\*.bat") do call :list_one "%%~nf"
Rem stubs left behind for modules that no longer exist
for %%f in ("%_DST%\*.bat") do if not exist "%_SRC%\%%~nxf" call :list_orphan "%%~nf"
goto :eof

:list_one
call :state %1
if "%_STATE%" == "stub" call "%_COLOR%" {green}installed{reset}  %~1& goto :eof
if "%_STATE%" == "custom" call "%_COLOR%" {warning}custom{reset}     %~1 {white}(your own %_DST%\%~1.bat){reset}& goto :eof
call "%_COLOR%" -          %~1
goto :eof

:list_orphan
call :state %1
if "%_STATE%" == "stub" call "%_COLOR%" {error}missing{reset}    %~1 {white}(module no longer exists, see %~n0 uninstall){reset}
goto :eof

:install
if "%~1" == "" (echo Missing module name>&2 & exit /b 1)
:install_next
if "%~1" == "" exit /b %_ERR%
call :for_each_module "%~1" :install_one
shift
goto :install_next

:install_one
call :state "%~1"
if "%_STATE%" == "stub" (call "%_COLOR%" Already installed: {info}%~1{reset} & goto :eof)
if "%_STATE%" == "custom" (call "%_COLOR%" Not replacing your own file: {warning}%_DST%\%~1.bat{reset}>&2 & set _ERR=1 & goto :eof)
if not exist "%_DST%" md "%_DST%"
> "%_DST%\%~1.bat" echo call "%%RADCMDPLUSDIR%%\Startup\%~1.bat"
call "%_COLOR%" Installed: {green}%~1{reset}
goto :eof

:uninstall
if "%~1" == "" (echo Missing module name>&2 & exit /b 1)
:uninstall_next
if "%~1" == "" exit /b %_ERR%
call :for_each_module "%~1" :uninstall_one orphans
shift
goto :uninstall_next

:uninstall_one
call :state "%~1"
if "%_STATE%" == "none" (call "%_COLOR%" Not installed: {info}%~1{reset} & goto :eof)
if "%_STATE%" == "custom" (call "%_COLOR%" Not removing your own file: {warning}%_DST%\%~1.bat{reset}>&2 & set _ERR=1 & goto :eof)
del "%_DST%\%~1.bat"
call "%_COLOR%" Uninstalled: {green}%~1{reset}
goto :eof

Rem %1 module name or wildcard, %2 label to call with each matching module name
Rem %3 "orphans" to also match stubs whose module no longer exists
Rem dir /b gives the file's real name, so the stub matches the module's casing
:for_each_module
set _FOUND=
for /f "delims=" %%f in ('dir /b /a-d "%_SRC%\%~1.bat" 2^>nul') do (
    set _FOUND=1
    call %2 "%%~nf"
)
if /I "%~3" == "orphans" for /f "delims=" %%f in ('dir /b /a-d "%_DST%\%~1.bat" 2^>nul') do (
    if not exist "%_SRC%\%%f" call :orphan_stub "%%~nf" %2
)
if not defined _FOUND (call "%_COLOR%" Unknown module: {error}%~1{reset} - see {white}%~n0 list{reset}>&2 & set _ERR=1)
goto :eof

Rem %1 name of a file in the user's Startup folder with no module, %2 label
Rem Only this script's stubs count: the user's own files are left alone
:orphan_stub
call :state %1
if not "%_STATE%" == "stub" goto :eof
set _FOUND=1
call %2 %1
goto :eof

Rem Sets _STATE for module %1 in the user's Startup folder:
Rem   none   - no file
Rem   stub   - exactly the one line this script writes
Rem   custom - anything else (the user's own file: never replaced or removed)
:state
set "_STATE=none"
if not exist "%_DST%\%~1.bat" goto :eof
set "_STATE=custom"
set "_LINES="
for /f %%n in ('type "%_DST%\%~1.bat" ^| %SystemRoot%\System32\find.exe /c /v ""') do set "_LINES=%%n"
if not "%_LINES%" == "1" goto :eof
set "_LINE="
set /p _LINE=<"%_DST%\%~1.bat"
setlocal EnableDelayedExpansion
set "_WANT=call "%%RADCMDPLUSDIR%%\Startup\%~1.bat""
if /I "!_LINE!" == "!_WANT!" (endlocal & set "_STATE=stub") else (endlocal)
goto :eof

:usage
for %%i in (
    "{white}%~n0{reset} - Startup module management"
    ""
    "{white}%~n0{reset} {yellow}list{reset}                        List modules and whether they are installed"
    "{white}%~n0{reset} {yellow}install{reset} {lt}{yellow}module{reset}{gt}...         Install modules for the current user"
    "{white}%~n0{reset} {yellow}uninstall{reset} {lt}{yellow}module{reset}{gt}...       Uninstall modules for the current user"
    ""
) do call "%_COLOR%" %%~i
Rem outside the for list: a * in a for list is treated as a file wildcard
call "%_COLOR%" A module name may use wildcards, eg {yellow}*{reset} for all modules.
for %%i in (
    "Modules:       {white}%_SRC%{reset}"
    "Installed to:  {white}%_DST%{reset}"
    "Installing writes a one-line batch file there that calls the module."
) do call "%_COLOR%" %%~i
goto :eof
