@echo off
setlocal DisableDelayedExpansion
set name=.dirhistory
set file=%LOCALAPPDATA%\RadCmdPlus\%name%
set "command=%~1"

if not defined RADCMDPLUS_CHDIR set RADCMDPLUS_CHDIR=cd /d

if not defined command (where fzf > NUL 2>&1 && goto :search || goto :list)
if "%command%" == "add" shift & goto :add
if "%command%" == "search" shift & goto :search
if "%command%" == "list" shift & goto :list
if "%command%" == "/?" goto :usage
if "%command%" == "file" echo %file% & goto :eof
(where fzf > NUL 2>&1 && goto :searchpre || goto :listpre)
goto :eof

:add
if not "%~1" == "" (echo Too many parameters >&2 & exit /b 1)
set "_dir=%CD%"
rem RadChDir uses pushd for network directories, which maps a temporary drive letter.
rem Save the network path, if the drive is still mapped to it.
if not defined RADCD_UNC_%CD:~0,1% goto :add_dir
setlocal EnableDelayedExpansion
for /f "delims=" %%a in ("!RADCD_UNC_%CD:~0,1%!") do endlocal & set "_unc=%%a"
%SystemRoot%\System32\net.exe use %CD:~0,2% 2>nul | findstr /I /E /C:" %_unc:\=\\%" > NUL && set "_dir=%_unc%%CD:~2%"
:add_dir
set "CD_FIND=%_dir:\=\\%"
if not exist "%LOCALAPPDATA%\RadCmdPlus" md "%LOCALAPPDATA%\RadCmdPlus"
rem Other cmd windows may be updating the file. Only one process at a time can open
rem the lock file for writing, and it is released even if that process is killed.
set _tries=0
:add_lock
8>&2 2>nul (9>"%file%.lock" call :add_locked 2>&8) && goto :eof
set /a _tries+=1
if %_tries% geq 50 (echo Cannot lock directory history >&2 & exit /b 1)
%SystemRoot%\System32\ping.exe -n 1 127.0.0.1 > NUL
goto :add_lock

:add_locked
if exist "%file%" (
  findstr /X /I /V /C:"%CD_FIND%" "%file%" > "%file%.new"
  rem 1 means no other directories are left, 2 or more that findstr failed: keep the old file
  if errorlevel 2 (del "%file%.new") else move /y "%file%.new" "%file%" > NUL
)
rem Redirect first: a directory ending in a digit would otherwise read as a handle (eg 1>>)
rem and use delayed expansion so & and ^ are written as they are
setlocal EnableDelayedExpansion
>> "!file!" echo(!_dir!
exit /b 0

:search
if not "%~1" == "" (echo Too many parameters >&2 & exit /b 1)
where fzf > NUL 2>&1 || (echo Cannot find fzf >&2 & exit /b 1)
if not exist "%file%" (echo No directory history >&2 & exit /b 1)
endlocal & for /f "delims=" %%f in ('type "%file%" ^| fzf --tac --height=~10 --exact --scheme=history') do @%RADCMDPLUS_CHDIR% "%%f"
goto :eof

:searchpre
where fzf > NUL 2>&1 || (echo Cannot find fzf >&2 & exit /b 1)
if not exist "%file%" (echo No directory history >&2 & exit /b 1)
rem Join the words without their quotes, which would end the quotes around the query
set "_q="
:query_loop
set "_w=%~1"
if not defined _w goto :query_done
set "_w=%_w:"=%"
if defined _q (set "_q=%_q% %_w%") else set "_q=%_w%"
shift /1
goto :query_loop
:query_done
rem A trailing backslash would escape the closing quote
if "%_q:~-1%"=="\" set "_q=%_q%\"
endlocal & for /f "delims=" %%f in ('type "%file%" ^| fzf --tac --height=~10 --exact --scheme=history --query="%_q%" --select-1') do @%RADCMDPLUS_CHDIR% "%%f"
goto :eof

:list
if not "%~1" == "" (echo Too many parameters >&2 & exit /b 1)
if not exist "%file%" (echo No directory history >&2 & exit /b 1)
rem tail "%file%"
rem Count from stdin so the output holds only the number, whatever the path
for /F %%l IN ('type "%file%" ^| %SystemRoot%\System32\find.exe /c /v ""') DO set find_lc=%%l
set /a skiplines=%find_lc% - 10
if %skiplines% leq 0 (
  type "%file%"
) else (
  more +%skiplines% "%file%"
)
goto :eof

:listpre
if not exist "%file%" (echo No directory history >&2 & exit /b 1)
findstr /I /C:"%~1" "%file%"
goto :eof

:usage
for %%i in (
    "{white}%~n0{reset} - Directory history"
    ""
    "{white}%~n0{reset} {yellow}add{reset}           To add current directory"
    "{white}%~n0{reset} {yellow}list{reset}          To list last 10 directories"
    "{white}%~n0{reset} {yellow}search{reset}        To search bookmarks using fzf and change directory"
    "{white}%~n0{reset} {lt}{yellow}search{reset}{gt}      To search history (if no fzf)"
    "{white}%~n0{reset} {lt}{yellow}search{reset}{gt}      To search history using fzf with initial search term and change directory"
) do call RadColorEcho %%~i
goto :eof
