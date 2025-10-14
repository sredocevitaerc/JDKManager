#!/bin/bash

# Usage: ./set-java.sh Java17
JAVA_VERSION_TO_SET="$1"
CONFIG_FILE="javaVersions.txt"

if [ -z "$JAVA_VERSION_TO_SET" ]; then
    echo "Usage: $0 <JavaVersionLabel>"
    exit 1
fi

echo "$PWD"
# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Change to that directory
cd "$SCRIPT_DIR" || exit 1
echo "$PWD"

# Ensure the file exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Error: $CONFIG_FILE not found!"
    exit 1
fi

echo "*******************************************************************************"
while IFS=';' read -r label path; do
    # Normalize the path for Windows-style (/c/...)
    unix_path=$(echo "$path" | sed 's|\\|/|g' | sed 's|^\([A-Za-z]\):|/\L\1|')
	
    # Trim whitespace
    unix_path=$(echo "$unix_path" | xargs)

    if [ "$label" = "$JAVA_VERSION_TO_SET" ]; then
        echo "Activating $label at $unix_path"
		echo export JAVA_HOME="$unix_path"
		echo export PATH="$PATH:$JAVA_HOME/bin"
		BASHRC="$HOME/.bashrc"
		sed -i '/^export JAVA_HOME=/d' "$BASHRC"
		sed -i '/^export PATH=.*JAVA_HOME/d' "$BASHRC"
		
		{
		  echo ""
		  echo "# --- Java environment ---"
		  echo "export JAVA_HOME=\"$unix_path\""
		  echo 'export PATH="$PATH:$JAVA_HOME/bin"'
		  echo "# --- End Java environment ---"
		} >> "$BASHRC"

		source ~/.bashrc
    else
		
        directory_to_remove="$unix_path/bin"
        PATH=":$PATH:"
        PATH="${PATH//:$directory_to_remove:/:}"
        PATH="${PATH#:}"
        PATH="${PATH%:}"
    fi
done < "$CONFIG_FILE"
echo "*******************************************************************************"

echo "JAVA_HOME=$JAVA_HOME"
echo "PATH=$PATH"


