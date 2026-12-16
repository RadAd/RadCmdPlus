rem Aliases belong to the console. An inherited cmd in the same console still has them,
rem so don't load them again over any changes, but a new console (eg start cmd) has none
if defined RADCMDPLUS_INHERITED doskey /macros | findstr "=" > nul && goto :eof
ver > nul

for %%i in (
    "%RADCMDPLUSDIR%macros.dat"
    "%RADCMDPLUSUSERDIR%\macros\macros.dat"
    "%RADCMDPLUSUSERDIR%\macros\macros.%COMPUTERNAME%.dat"
) do if exist %%i doskey /MACROFILE=%%i
