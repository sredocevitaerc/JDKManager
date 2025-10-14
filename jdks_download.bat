@echo off
SETLOCAL ENABLEEXTENSIONS
SETLOCAL ENABLEDELAYEDEXPANSION

set "URL_FILE=jdk_urls.txt"
set "DEST_DIR=C:\Installs\Java"

rem -------------------------------
rem Check if the URL list exists
rem -------------------------------
if not exist "!URL_FILE!" (
    echo ❌ URL file not found: !URL_FILE!
    pause
    exit /b
)

rem -------------------------------
rem Create destination folder
rem -------------------------------
if not exist "!DEST_DIR!" (
    echo Creating folder: !DEST_DIR!
    mkdir "!DEST_DIR!"
)

echo =====================================
echo Downloading and extracting JDKs...
echo =====================================
echo.

rem -------------------------------
rem Loop through each URL
rem -------------------------------
type nul > javaVersions.txt
for /f "tokens=1,2 delims=;" %%A in (%URL_FILE%) do (
	echo %%A
    echo %%B
	set "JavaVersionLabel=%%A"
    set "URL=%%B"
	
	echo "!URL!"
	echo "!JavaVersionLabel!"
	 

    rem Extract filename
    for %%C in (!URL!) do set "OUTFILE=%%~nxC"
    set "BASENAME=!OUTFILE:.zip=!"


    echo -------------------------------------
    echo Downloading !OUTFILE! ...
	if exist "!OUTFILE!" (
		echo ⚠ File already exists, skipping download: !OUTFILE!
	) else (
		echo Downloading !OUTFILE! ...
		powershell -Command "Invoke-WebRequest -Uri '!URL!' -OutFile '!OUTFILE!'"
		if exist "!OUTFILE!" (
			echo ✔ Downloaded successfully.
		) else (
			echo ❌ Download failed!
		)
	)

    if exist "!OUTFILE!" (
        echo ✔ Downloaded: !OUTFILE!
        echo Moving to %DEST_DIR% ...
		if not exist "%DEST_DIR%\!OUTFILE!" (
			echo Copying !OUTFILE! to %DEST_DIR% ...
			copy /Y "!OUTFILE!" "%DEST_DIR%\" >nul
			echo   ✅ Copied successfully.
		) else (
			echo ⚠ File already exists in %DEST_DIR%, skipping copy: !OUTFILE!
		)

        rem Extract the zip into its own folder
        echo Extracting !OUTFILE! ...
		if not exist "%DEST_DIR%\!BASENAME!\" (
			echo Extracting !OUTFILE! ...
			powershell -Command "Expand-Archive -Path '%DEST_DIR%\!OUTFILE!' -DestinationPath '%DEST_DIR%\!BASENAME!' -Force"
			echo   ✅ Extracted successfully.
		) else (
			echo ⚠ Folder already exists, skipping extraction: %DEST_DIR%\!BASENAME!\
		)
		
		rem ---- Move extracted JDK folder up and delete wrapper ----
		echo '##################################'
			
		set "EXTRACTED_DIR=!DEST_DIR!\!BASENAME!"

		rem Ensure extracted folder exists
		if exist "!EXTRACTED_DIR!\" (
			echo Checking inside "!EXTRACTED_DIR!" ...
			type nul > !JavaVersionLabel!.bat
			type nul > !JavaVersionLabel!.sh
			for /d %%S in ("!EXTRACTED_DIR!\*") do (
				echo Found subfolder: %%~nxS
				echo Moving it to "!DEST_DIR!\" ...
				move /Y "%%S" "!DEST_DIR!\" >nul
				
				echo !JavaVersionLabel!;!DEST_DIR!\%%~nxS >> javaVersions.txt
				echo @echo off >> !JavaVersionLabel!.bat
				echo call javaX "!JavaVersionLabel!" >> !JavaVersionLabel!.bat
				
				echo #!/bin/bash >> !JavaVersionLabel!.sh
				echo source javaX.sh "!JavaVersionLabel!" >> !JavaVersionLabel!.sh
				echo echo $JAVA_HOME >> !JavaVersionLabel!.sh

				if exist "!DEST_DIR!\%%~nxS\" (
					echo   ✅ Moved successfully.
					echo   Deleting wrapper folder "!EXTRACTED_DIR!"
					rmdir /S /Q "!EXTRACTED_DIR!"
				) else (
					echo   ⚠ Move failed for %%~nxS
				)
			)
		) else (
			echo ⚠ Extracted folder not found: !EXTRACTED_DIR!
		)
		echo '##################################'

        echo ✅ Extraction complete for !BASENAME!
    ) else (
        echo ❌ Failed to download !OUTFILE!
    )
    echo.
)

echo =====================================
echo All JDKs downloaded and extracted to:
echo   !DEST_DIR!
echo =====================================
pause
endlocal
