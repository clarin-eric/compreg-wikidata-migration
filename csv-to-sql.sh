#!/usr/bin/env bash

main() {
	if [[ "$#" -lt 1 ]]; then
		usage "$@"
		exit 1
	fi
	
	if ! [ -e "$1" ]; then
		echo "Input file not found: $1"
		exit 1
	fi
	
	csvToSql "$1"
}

csvToSql() {
	OLDIFS=$IFS
	IFS=","
	while read oldUri newUri location
	 do
		echo -e "${oldUri} ---> ${newUri}"
	 done < $1
	 IFS=$OLDIFS
}

usage() {
	echo "$0 <input.csv>"
}

main "$@"