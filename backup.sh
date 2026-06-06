#!/usr/bin/env bash

    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    LOG_DIR="${SCRIPT_DIR}/logs"
    LOG_FILE="${LOG_DIR}/backup.log"

log_message(){
    local level="$1"
    local message="$2"

    echo "$(date '+%Y-%m-%d %H:%M:%S') | ${level} | ${message} " >> "${LOG_FILE}"
}


get_source_folder(){
	folder=''
	local attempt=1
	local count=3
	echo "---------------------------"
	echo "Starting Backup Automation"
	echo "---------------------------"
while [[ ${attempt} -le  ${count} ]]; do
	read -e -p "Enter the folder name: " folder

	if [[ -d "${folder}" ]]; then
		echo "Folder found."
        log_message "INFO" "Source selected: ${folder}"
		break
	else
		echo "Folder not found."
		echo "Try Again"
		(( attempt++ ))
        fi
done


	if [[ ${attempt} -gt ${count} ]]; then
		echo "You reached your max attempt ."
        exit
	fi
}


get_destination_folder(){

destination_back=''
local attempt_back=1
local count_back=3
while [[ ${attempt_back} -le ${count_back} ]]; do
        read -e -p "Enter the destination folder for backup:" destination_back
        if [[ -d "${destination_back}" ]]; then
            echo "Destination folder exists."
            log_message "INFO" "Destination selected: ${destination_back}"
            return 0
        else 
            echo "Destination folde doesn't exist."
            echo "Try again."
        ((attempt_back++))
        fi
done 
if [[ ${attempt_back} -gt ${count_back} ]]; then
		echo "You reached your max attempt ."
        exit
	fi
}


show_backup_summary(){
size=$(du -sh "${folder}" | awk '{print $1}')
files=$(find "${folder}" -type f | wc -l)   
dirs=$(find "${folder}" -type d | wc -l)
dirs=$((dirs - 1))

echo " Size of Backup Folder:${size}."
echo " Number of Files :${files}."
echo " Number of Directory :${dirs}."
}

create_backup(){
read -p "Proceed with backup?(y/n)" confirm
    if [[ "${confirm}" == "y" ]]; then
        log_message "INFO" "Backup started"
        timestamp=$(date '+%Y-%m-%d_%H-%M-%S')
        folder_name=$(basename "${folder}")
        backup_file=${destination_back}/${folder_name}_${timestamp}.tar
        
        if tar -czf "${backup_file}"  "${folder}"; then
                log_message "SUCCESS" "Backup created: ${backup_file}"
                echo "Backup Completed successfully."
        else
                log_message "ERROR" "Backup failed for source: ${folder}"
                echo "Error in backup exiting..."
                exit 1
        fi     
    else
        log_message "INFO" "Backup cancelled by user"
        echo "Backup Cancelled."
        exit 0
    fi    
}


log_message "INFO" "Backup script started"
main() {
    get_source_folder
    get_destination_folder
    show_backup_summary
    create_backup
}
main
