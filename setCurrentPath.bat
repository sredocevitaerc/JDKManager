@echo off
SETLOCAL ENABLEEXTENSIONS
SETLOCAL ENABLEDELAYEDEXPANSION

:: ------------------------------
:: 2.SET NEWPATH to USER Path
:: ------------------------------
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "[Environment]::GetEnvironmentVariable('PATH', 'User')"`) do set "UserPath=%%A"
echo User PATH = %UserPath%
set "NEWPATH=!UserPath!"
echo NEWPATH = !UserPath!

:: Replace trailing semicolon if any
REM if "!NEWPATH:~-1!"==";" 
REM set "NEWPATH=!NEWPATH:~0,-1!"
:: Trim leading spaces
for /f "tokens=* delims= " %%A in ("!NEWPATH!") do set "JavaReplacementDir=%%A"

:: Trim trailing spaces (safe inline loop)
for %%Z in (1 2) do (
	if "!NEWPATH:~-1!"==" " set "NEWPATH=!NEWPATH:~0,-1!"
)

set "SCRIPT_DIR=%~dp0"

set "VAR=!SCRIPT_DIR!"
if "%VAR:~-1%"=="\" set "VAR=%VAR:~0,-1%"
echo !VAR!
set "SCRIPT_DIR=!VAR!"

set "ITERABLE=!NEWPATH!"
set "NEWPATH="

REM for %%P in (!ITERABLE!) do (
REM for /f "tokens=1,* delims=;" %%P in ("!ITERABLE!") do (
for /f "usebackq tokens=*" %%P in (`echo !ITERABLE! ^| tr ";" "\n"`) do (
	REM set "entry=%%~P"
	set "entry=%%P"
	echo entry=!entry!
	rem Skip empty entries
	if not "!entry!"=="" (
		rem Check if this entry contains the JDK path
		echo "!entry!" | findstr /i /c:"!SCRIPT_DIR!" >nul
		if errorlevel 1 (
			rem keep this entry (no match)
			if defined NEWPATH (
				set "NEWPATH=!NEWPATH!;!entry!"
			) else (
				set "NEWPATH=!entry!"
			)
		) else (
			rem found and skipped
			rem echo Skipping: !entry!
		)
	)
)

echo set "NEWPATH=!NEWPATH!;!SCRIPT_DIR!;"

set "NEWPATH=!NEWPATH!;!SCRIPT_DIR!;"

:: ------------------------------
:: 4.Cleanup path
:: ------------------------------
:cleanup
echo Cleaning up
set "UPDATEDPATH=!NEWPATH:;;=;!"
if not "!UPDATEDPATH!"=="!NEWPATH!" (
    set "NEWPATH=!UPDATEDPATH!"
    goto cleanup
)

set "PATH=!NEWPATH!"
setx PATH "!NEWPATH!"
echo Path is: !PATH!

pause
ENDLOCAL