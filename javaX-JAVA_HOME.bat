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
echo "!JAVA_VERSIONS_FILE!"

for /f "usebackq delims=" %%L in ("!JAVA_VERSIONS_FILE!") do (
  set "line=%%L"
  if defined line (
    echo "line is !line!"
    for /f "tokens=1,2 delims=;" %%A in ("!line!") do (
      echo --- Processing %%A ---
      echo Raw version: [%%A]
      echo Raw path: [%%B]

      set "JavaVersion=%%A"
      set "JavaReplacementDir=%%B"

      :: Trim leading and trailing spaces for JavaReplacementDir
      for /f "tokens=* delims= " %%D in ("!JavaReplacementDir!") do (
          set "JavaReplacementDir=%%D"
      )
      :trimloop_JavaReplacementDir
      if "!JavaReplacementDir:~-1!"==" " (
          set "JavaReplacementDir=!JavaReplacementDir:~0,-1!"
          goto trimloop_JavaReplacementDir
      )

      :: Remove this Java dir from NEWPATH
      echo Cleaning path from: [!JavaReplacementDir!\bin]

      :: Split the PATH by semicolons for iteration
      set "ITERABLE=!NEWPATH!"
      set "NEWPATH="


      :: Write each entry on its own line using PowerShell
      powershell -NoProfile -Command "$env:ITERABLE.Split(';') | Out-File -Encoding ascii tmp.txt"

      for /f "usebackq delims=" %%P in ("tmp.txt") do (
          set "entry=%%P"
          echo entry=!entry!

        :: Trim leading and trailing spaces for entry
        for /f "tokens=* delims= " %%D in ("!entry!") do (
            set "entry=%%D"
        )
        :trimloop_entry
        if "!entry:~-1!"==" " (
            set "entry=!entry:~0,-1!"
            goto trimloop_entry
        )

        :: Skip empty entries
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

      echo Current path value: NEWPATH = '!NEWPATH!'

      :: Check if this is the selected Java version
      echo Check if this is the selected Java version
      echo "!versionArg!"=="!JavaVersion!"
      if /i "!versionArg!"=="!JavaVersion!" (
          echo Java version !JavaVersion! matches argument. Installing it.
          set "JavaHomeDir=!JavaReplacementDir!"
      )
    )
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
:: 5.Set JAVA_HOME
:: ------------------------------
set "JAVA_HOME=!JavaHomeDir!"
setx JAVA_HOME "!JavaHomeDir!"
echo !JAVA_HOME!\bin
set "NEWPATH=!NEWPATH!;!JAVA_HOME!\bin;"

:: ------------------------------
:: 6.Cleanup path
:: ------------------------------
:cleanup
echo Cleaning up
set "UPDATEDPATH=!NEWPATH:;;=;!"
if not "!UPDATEDPATH!"=="!NEWPATH!" (
    set "NEWPATH=!UPDATEDPATH!"
    goto cleanup
)

:: ------------------------------
:: 7.Set modified path
:: ------------------------------
set "PATH=!NEWPATH!"
setx PATH "!NEWPATH!"
echo Path is: !PATH!
goto End

:NotInstalled
echo Java version !JavaVersionLabel! not installed!

:End