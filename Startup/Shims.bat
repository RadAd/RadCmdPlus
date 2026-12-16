rem The all users folder must only be writable by administrators, otherwise
rem other users could add programs that run as this user
if exist "%RADCMDPLUSALLDIR%\Shims" call RadPath.bat /q add "%RADCMDPLUSALLDIR%\Shims"
call RadPath.bat /q add "%RADCMDPLUSUSERDIR%\Shims"

Rem clear error if already in path
ver > nul

rem set RAD_SHIM_DIR=%RADCMDPLUSUSERDIR%\Shims
