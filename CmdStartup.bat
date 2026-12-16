@echo off

Rem Will cmd enter interactive mode? Walk the switches in order: the first
Rem /C or /R (run and exit) or /K (stay) decides; everything after it is the
Rem command, so a "/C" inside a /K command does not count.
Rem Handles /C at end of line, /c"cmd", /ccmd and combined switches like /Q/C.
Rem Delayed expansion so quotes and & | < > in CMDCMDLINE are never parsed as syntax
setlocal EnableDelayedExpansion
set "_= !CMDCMDLINE!"
Rem quotes become spaces so "cmd.exe"/c and /c"cmd" split like /c cmd
set "_=!_:"= !"
:RadCmdPlusNextSwitch
Rem must test defined first: !_:...! on an undefined _ yields the literal modifier text
if not defined _ goto :RadCmdPlusInteractive
if "!_:* /=!" == "!_!" goto :RadCmdPlusInteractive
set "_=!_:* /=!"
if /I "!_:~0,1!" == "C" goto :eof
if /I "!_:~0,1!" == "R" goto :eof
if /I "!_:~0,1!" == "K" goto :RadCmdPlusInteractive
Rem other switch (/D /Q /E:ON ...): if another switch follows without a space, split it off
set "_=!_:~1!"
if "!_:~0,1!" == "/" set "_= !_!"
goto :RadCmdPlusNextSwitch
:RadCmdPlusInteractive
endlocal

Rem shortcircuit if inheriting from a process where it is already setup
if defined RADCMDPLUSDIR goto :inherited

set RADCMDPLUSDIR=%~dp0
set RADCMDPLUSUSERDIR=%LOCALAPPDATA%\RadCmdPlus
Rem Program Files because only administrators can write there (any user can add files under ProgramData)
Rem ProgramW6432 is the same folder for 32-bit and 64-bit cmd
set "RADCMDPLUSALLDIR=%ProgramFiles%\RadCmdPlus"
if defined ProgramW6432 set "RADCMDPLUSALLDIR=%ProgramW6432%\RadCmdPlus"

call "%RADCMDPLUSDIR%bin\RadPath.bat" /q add "%RADCMDPLUSDIR%bin"

if not defined RADCMDPLUS_CHDIR set RADCMDPLUS_CHDIR=RadChDir

Rem Progress dots go to stderr so they don't pollute captured stdout
Rem ver > nul to clear error (set /p leaves errorlevel 1)
for %%f in ("%RADCMDPLUSUSERDIR%\Startup\*.bat") do (
    rem echo --- "%%f"
    <nul set /p "=." 1>&2 & ver > nul
    call "%%f" || echo Error in "%%f" & ver > nul
)
goto :end

Rem Environment variables are inherited but these are not, so they need to be loaded again
Rem TODO Need a better way for always run batch files
:inherited
Rem Aliases belong to the console so they are not inherited (eg start cmd). Only load
Rem them if there are none, so changes made in an existing console are kept.
if exist "%RADCMDPLUSUSERDIR%\Startup\Macros.bat" (
    doskey /macros | findstr "=" > nul || call "%RADCMDPLUSUSERDIR%\Startup\Macros.bat"
    ver > nul
)
Rem RadLine is loaded into each cmd process
if not defined RADLINE_DIR if exist "%RADCMDPLUSUSERDIR%\Startup\RadLine.bat" call "%RADCMDPLUSUSERDIR%\Startup\RadLine.bat"

:end
call "%RADCMDPLUSDIR%bin\RadPostCd.bat"
