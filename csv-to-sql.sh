#!/usr/bin/env bash

usage() {
	echo "$0 <input.csv>"
}

### Script entrypoint ###
main() {
	if [[ "$#" -lt 1 ]]; then
		usage "$@"
		exit 1
	fi
	
	if ! [ -e "$1" ]; then
		echo "Input file not found: $1"
		exit 1
	fi
	
	sqlBefore
	csvToSql "$1"
	sqlAfter
}

sqlBefore() {
	echo "BEGIN TRANSACTION;"
}

### Reading of CSV file ###
csvToSql() {
	OLDIFS=$IFS
	IFS=","
	while read oldUri newUri
	 do
	 	if [ "${oldUri}" != 'oldUri' ]; then
			writeUpdateStatement "${oldUri}" "${newUri}"
		fi
	 done < $1
	 IFS=$OLDIFS
}

### Produce SQL UPDATE statement for an URI set
writeUpdateStatement() {
	oldUri="${1}"
	newUri="${2}"
	# echo -e "${oldUri} ---> ${newUri}"
	echo "UPDATE basedescription "\
	"SET content = REPLACE(content, 'ConceptLink=\"${oldUri}\"', 'ConceptLink=\"${newUri}\"')" \
	"WHERE content LIKE '%ConceptLink=\"${oldUri}\"%' AND is_deleted = false;"
}

sqlAfter() {
	echo "COMMIT;"
}

# Call entrypoint
main "$@"