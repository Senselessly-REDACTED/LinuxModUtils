#!/bin/bash

#Script defaults
DIR="${HOME}/Downloads"
THRESHOLD_MINUTES=5
TARGET_DIR="${HOME}/Games/MO2/portableInstance/downloads"

#Constants
NOW=$(date +%s)

#Handle script parameters 
while getopts "o:t:" opt; do
	case $opt in
		o) TARGET_DIR="$OPTARG" ;;
		t) THRESHOLD_MINUTES="$OPTARG" ;;
		*) 
			echo "Usage $0 [-o target_directory] [-t minutes]"
			exit 1
			;;

	esac
done

#Calc the epoch seconds time for THRESHOLD_MINUTES ago, will be selection criteria 
time_seconds_ago=$((NOW - (THRESHOLD_MINUTES * 60)))

#Notify the selection step
echo "Selecting all items modified since $(date -d @"$time_seconds_ago")"

#build array of items that fit selection criteria
LIST_ITEMS_MOVE=()
for f in "${DIR}"/*; do
	mt=$(stat -c %Y "$f")

	#check that file is within given time range
	if [ "$mt" -ge "$time_seconds_ago" ] ; then
		LIST_ITEMS_MOVE+=("$f")
	fi
done

if [${LIST_ITEMS_MOVE} = ""]; then
	echo "No files created in ${DIR} in the last ${THRESHOLD_MINUTES} minutes. Exiting..."
	exit 0
fi

#Allow user a chance to review and back out
echo "Preparing to move files:" 
printf '%s\n' "${LIST_ITEMS_MOVE[@]}"
echo -e "to ${TARGET_DIR}\n"

read -p "Confirm? [y/N]" confirm
if [ "$confirm" != "y" ]; then
	echo "Cancelling..."
	exit 0;
fi

mv "${LIST_ITEMS_MOVE[@]}" "$TARGET_DIR" 
exit 0
