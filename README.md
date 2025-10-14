# Switch Java like a PRO

⚠️ Disclaimer: These scripts are provided as is, without any warranty or guarantee of fitness for a particular purpose.
Use at your own risk.

## Introduction
This article is about switching JDK versions from command line.

The binaries are downloaded from Adoptium, but it also works with any vendor that provides ZIP files for download.

https://adoptium.net/temurin/releases/?version=11&os=windows&arch=x64&package=jdk

## Info on batch/shell scripting
On Windows, I rarely use batch scripting for obvious reasons and usually rely on Git Bash instead.
However, for those who still prefer batch, I made it "work" there too.
Just to note — while a stable Shell script usually takes only a few hours to develop, achieving the same stability in batch can take weeks.

Batch can be quite unreliable — I often verify the scripts after a reboot and almost always get different results. Windows. ¯\\_(ツ)_/¯

Before running any scripts make sure your backup your **User variables**->**Path** and your **System variables**->**Path**.
The scripts only updates **User variables**->**Path**, however this is Windows and :neutral_face:

🚨 Before proceeding, remove any Java entries from your **User variables**->**Path**. 
Otherwise, the system might pick up the old version.

## How it works
### 1. In javaVersions.txt, add your Java command for switching to that version, followed by the download link to the ZIP package, separated by a semicolon. 
### 2. Start jdks_download.bat. What it does:
   This script automates the setup of Java versions as follows:

    a. Downloads all packages specified in javaVersions.txt.
    b. Saves them to C:/Installs/Java.
    c. Extracts the contents of each downloaded ZIP package.
    d. Creates <command>.bat and <command>.sh files to easily switch between Java versions.

    It will run for about 20 minutes to download and unzip all JDKs from current javaVersions.txt
### 3. Run setCurrentPath.bat, it will put current dir in PATH.
    It backs up the PATH into the backup folder.
    Then adds current dir in PATH so that all scripts become available from command line.
### 4. When ready, switch your jdk version:
    Windows/batch:
    >> Java25
    Windows/GitBash:
    >> source Java25.sh

    It backs up the PATH into the backup folder.
    Then sets the chosen java version folder in PATH.
### 5 ⚠️ Windows particularities!!!
    If you run java -version in the same cmd it will not work, you have to open a new cmd and run:
    >> java -version
### 6. Windows/GitBash
    On my side works like a charm, even in the same terminal.

## Disaster recovery
If luck is on your side, everything will work without issues. If not—whether it’s just an unlucky day or the stars haven’t aligned—your PATH may get broken, and there’s no protection against that. However, in such cases, a backup of your latest PATH is always stored in the backup folder, allowing you to restore it.

    1. Open backup folder find you latest path in a txt file, copy it.
    2. Start setupvars.bat it will start System properties app from windows.
    3. Goto -Advanced-=>-Environment variables-, in -User variables- find -Path-
    4. Choose -Edit-=>-Edit text- and replace the content with value you copied earlier.
