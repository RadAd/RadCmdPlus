@echo off
if "%~1"=="/?" goto :usage

:: Initialise special characters globally if they don't exist yet (saves CPU cycles)
:: ESC from the prompt code $E, CR from copy /Z's progress output,
:: BS (used as a placeholder for \\) from the prompt code $H
if not defined _ESC_ESC for /F %%a in ('echo prompt $E^| cmd /d') do set "_ESC_ESC=%%a"
if not defined _ESC_CR  for /F %%a in ('copy /Z "%~f0" nul') do set "_ESC_CR=%%a"
if not defined _ESC_BS  for /F %%a in ('"prompt $H& for %%b in (1) do rem"') do set "_ESC_BS=%%a"

if "%~1"=="" goto :eof

:: Isolate environmental changes for the text processing step
:: Load the input text before enabling delayed expansion so ! and ^ survive
setlocal DisableDelayedExpansion
set "text=%~1"

:: LF can't be captured with for /F; the two empty lines below are required
set LF=^


setlocal EnableDelayedExpansion

:: Safeguard escaped backslashes (\\)
set "text=!text:\\=%_ESC_BS%!"

:: Manually search and replace escape tokens
:: CR and LF are inserted through for variables: %CR% would be stripped
:: and %LF% would end the line when the line is parsed
set "text=!text:\e=%_ESC_ESC%!"
for %%L in ("!LF!") do set "text=!text:\n=%%~L!"
for %%C in ("!_ESC_CR!") do set "text=!text:\r=%%~C!"
set "text=!text:\t=	!"

:: Restore the literal backslashes
set "text=!text:%_ESC_BS%=\!"

:: Print the final processed string without a trailing newline
<nul set /p "=!text!"

endlocal
endlocal
goto :eof

:usage
for %%i in (
    "{white}%~n0{reset} - Like echo but without a new line at the end"
    ""
    "{white}%~n0{reset} {quote}{lt}{yellow}text{reset}{gt}{quote}"
    ""
    "Put the text in quotes. It can use these escapes:"
    "  {yellow}\e{reset}   escape character"
    "  {yellow}\n{reset}   new line"
    "  {yellow}\r{reset}   carriage return"
    "  {yellow}\t{reset}   tab"
    "  {yellow}\\{reset}   backslash"
) do call RadColorEcho %%~i
goto :eof
