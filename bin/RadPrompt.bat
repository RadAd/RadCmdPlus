@echo off
rem Branch and folder names are untrusted: they can contain & | < > " ! and %
rem Only pass them through :_encode and quoted set "x=...", never as call arguments
setlocal DisableDelayedExpansion
rem Don't run a git.exe or git.bat that is in the current directory
set NoDefaultCurrentDirectoryInExePath=1

if "%~1" == "" (goto :_usage || goto :eof)
if "%~1" == "/?" (goto :_usage || goto :eof)

set ESC=$E
set SPC=$S

rem Style settings

set LINE_START=
set LINE_END=
set LINE_MIX=%SPC%

set CALENDAR_ICON=$S
set TIME_ICON=$S
set FOLDER_ICON=$S
rem set REMOTE_ICON=歷$S
rem set REMOTE_ICON=力$S
set REMOTE_ICON=$S
set BRANCH_ICON=$S

rem ==============

if not defined HOME set "HOME=%USERPROFILE%"
if not defined RAD_PROMPT_COLORS set RAD_PROMPT_COLORS=31 32 33 34 35 36 37

set _=
set NEWLINE=1
set C=1
for %%i in (%RAD_PROMPT_COLORS%) do @call :_setcolor %%i
set C=1

set COLOR_BG_RESET=%ESC%[49m
set COLOR_RESET=%ESC%[39m
set COLOR_REVERSE=%ESC%[7m
set COLOR_NOT_REVERSE=%ESC%[27m

:_loop
if "%~1" == "" goto :_end
call :%1
shift
goto :_loop

:_end
set "_=%_%%COLOR_BG_RESET%%COLOR_NOT_REVERSE%%LINE_END%%COLOR_RESET%"
endlocal & set "PROMPT=%_%"
goto :eof

:_setcolor
set COLOR[%C%]=%1
set /a C=C+1
goto :eof

:_set_color
set COLOR_BEGIN=%1
if not defined COLOR_BEGIN set COLOR_BEGIN=31
set /A COLOR_END=COLOR_BEGIN + 10
set COLOR_BEGIN=%ESC%[%COLOR_BEGIN%m
set COLOR_END=%ESC%[%COLOR_END%m
goto :eof

:_encode
rem Make TEXT safe to show in the prompt, using the prompt codes for special characters
if not defined TEXT goto :eof
set "TEXT=%TEXT:"='%"
set "TEXT=%TEXT:$=$$%"
set "TEXT=%TEXT:&=$A%"
set "TEXT=%TEXT:|=$B%"
set "TEXT=%TEXT:<=$L%"
set "TEXT=%TEXT:>=$G%"
goto :eof

:_add
rem Adds TEXT to the prompt
call :_set_color %%COLOR[%C%]%%
if defined NEWLINE (
  set "_=%_%%COLOR_BEGIN%%LINE_START%%COLOR_REVERSE%%TEXT%%COLOR_END%"
) else (
  set "_=%_%%COLOR_BEGIN%%LINE_MIX%%COLOR_BG_RESET%%TEXT%%COLOR_END%"
)
set NEWLINE=
set /a C=C+1
goto :eof

:_add_link
rem Adds TEXT to the prompt as a link to the current directory
set "TEXT=$E]8;;file://$P$E\%TEXT%$E]8;;$E\"
goto :_add

:nl
set "_=%_%%COLOR_BG_RESET%%COLOR_NOT_REVERSE%%LINE_END%%COLOR_RESET%$_"
set NEWLINE=1
goto :eof

:datetime
set "TEXT=%CALENDAR_ICON%$D$S%TIME_ICON%$T$H$H$H$H$H$H$S"
goto :_add

:path
set "TEXT=%FOLDER_ICON%$P"
goto :_add_link

:homepath
setlocal EnableDelayedExpansion
for /f "delims=" %%f in ("!CD:%HOME%=~!") do endlocal & set "TEXT=%%f"
call :_encode
set "TEXT=%FOLDER_ICON%%TEXT%"
goto :_add_link

:remote
if not defined REMOTE_UNC (set /a C=C+1 & goto :eof)
set "TEXT=%REMOTE_ICON%$M"
goto :_add

:ssh
if not defined SSHWINUSERDOMAIN (set /a C=C+1 & goto :eof)
set "TEXT=%SSHWINUSERDOMAIN%"
call :_encode
set "TEXT=%REMOTE_ICON%%TEXT%$S"
goto :_add

:branch
set TEXT=
for /f "usebackq tokens=*" %%f in (`call git branch --show-current 2^> NUL`) do @(
  set "TEXT=%%f"
)
if not defined TEXT (set /a C=C+1 & goto :eof)
call :_encode
set "TEXT=%BRANCH_ICON%%TEXT%"
goto :_add

:_usage
for %%i in (
    "{white}%~n0{reset} - set your prompt"
    ""
    "  {yellow}datetime{reset}     - date and time"
    "  {yellow}path{reset}         - current path"
    "  {yellow}homepath{reset}     - shortened current path"
    "  {yellow}remote{reset}       - remote unc"
    "  {yellow}branch{reset}       - current git branch"
    ""
    "{yellow}homepath{reset} is not calculated dynamically. If the current directory changes then you need to run {white}%~n0{reset} again."
    ""
    "If git {yellow}branch{reset} changes then you need to run {white}%~n0{reset} again."
    ""
    "eg. {white}%~n0{reset} {yellow}datetime remote homepath branch{reset}"
) do call RadColorEcho %%~i
goto :eof
