@echo off
SETLOCAL ENABLEEXTENSIONS
SETLOCAL ENABLEDELAYEDEXPANSION

set "JavaHomeDir="
set "versionArg=%~1"

:: ------------------------------
:: 1. BACKUP CURRENT PATH
:: ------------------------------
set "timestamp=%date:~10,4%-%date:~4,2%-%date:~7,2%_%time:~0,2%-%time:~3,2%"
set "timestamp=%timestamp: =0%"
set "backupDir=%~dp0backups"
if not exist "%backupDir%" mkdir "%backupDir%"
set "backupFile=%backupDir%\PATH_backup_%timestamp%.txt"

(
    echo ===== PATH backup %date% %time% =====
    echo %PATH%
) > "%backupFile%"

echo [INFO] PATH backed up to: "%backupFile%"

:: ------------------------------
:: 2.SET NEWPATH to USER Path
:: ------------------------------
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "[Environment]::GetEnvironmentVariable('PATH', 'User')"`) do set "UserPath=%%A"
echo User PATH = %UserPath%
set "NEWPATH=!UserPath!"
echo NEWPATH = !UserPath!

:: ------------------------------
:: 3.Check that chosen java version is installed
:: ------------------------------
:: argument to match (e.g. Java17)
set "versionArg=%~1"

:: Initialize
set "SCRIPT_DIR=%~dp0"

set "JAVA_VERSIONS_FILE=!SCRIPT_DIR!javaVersions.txt"

REM for /f "tokens=1,2 delims=;" %%a in (javaVersions.txt) do (
for /f "tokens=1,2 delims=;" %%a in (!JAVA_VERSIONS_FILE!) do (
    echo --- Processing %%a ---
    echo Raw path: [%%b]

    set "JavaReplacementDir=%%b"

    :: Trim leading spaces
    for /f "tokens=* delims= " %%A in ("!JavaReplacementDir!") do set "JavaReplacementDir=%%A"

    :: Trim trailing spaces (safe inline loop)
    for %%Z in (1 2) do (
        if "!JavaReplacementDir:~-1!"==" " set "JavaReplacementDir=!JavaReplacementDir:~0,-1!"
    )

    REM echo Trimed path: [!JavaReplacementDir!]

    :: Remove this Java dir from NEWPATH
    echo Cleaning path from: !JavaReplacementDir!\bin


	:: Split the PATH by semicolons for iteration
	REM set "ITERABLE=!NEWPATH:;=";"!"
	REM echo !ITERABLE!
	set "ITERABLE=!NEWPATH!"
	set "NEWPATH="

	for %%P in (!ITERABLE!) do (
		set "entry=%%~P"
		rem Skip empty entries
		if not "!entry!"=="" (
			rem Check if this entry contains the JDK path
			echo "!entry!" | findstr /i /c:"!JavaReplacementDir!" >nul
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

	
	REM set "NEWPATH=%NEWPATH:!JavaReplacementDir!=%"
    REM set "NEWPATH=%NEWPATH:!JavaReplacementDir!\bin=%"
    REM set "NEWPATH=!NEWPATH:%%b\bin=!"
	
	
	:: Now safely remove it
	echo Cleaned NEWPATH = !NEWPATH! 

    :: Check if this is the selected Java version
    if /i "!versionArg!"=="%%a" (
        echo Java version %%a matches argument. Installing it.
        set "JavaHomeDir=!JavaReplacementDir!"
    )
)

echo(
echo Final Java home: !JavaHomeDir!
echo(
echo Final PATH cleaned from old JDKs:
echo !NEWPATH!

:: ------------------------------
:: 4.Break if chosen java is not installed
:: ------------------------------
if "!JavaHomeDir!"=="" goto NotInstalled

echo JavaVersionLabel = !JavaVersionLabel!
echo JavaHomeDir = !JavaHomeDir!

rem trim leading spaces (for /f with tokens=* removes leading whitespace)
for /f "tokens=* delims= " %%A in ("!JavaHomeDir!") do set "JavaHomeDir=%%A"

rem trim trailing spaces: loop removing last char while it's a space
:trim_trailing
if not "!JavaHomeDir!"=="" (
    if "!JavaHomeDir:~-1!"==" " (
        set "JavaHomeDir=!JavaHomeDir:~0,-1!"
        goto :trim_trailing
    )
)

echo Trimmed:'!JavaHomeDir!'
set "JavaHomeDir=!JavaHomeDir!"

:: ------------------------------
:: 4.Set JAVA_HOME
:: ------------------------------
set "JAVA_HOME=!JavaHomeDir!"
setx JAVA_HOME "!JavaHomeDir!"
echo !JAVA_HOME!\bin
set "NEWPATH=!NEWPATH!;!JAVA_HOME!\bin;"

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

:: ------------------------------
:: 4.Set modified path
:: ------------------------------
set "PATH=!NEWPATH!"
setx PATH "!NEWPATH!"
echo Path is: !PATH!
goto End

:NotInstalled
echo Java version !JavaVersionLabel! not installed!

:End