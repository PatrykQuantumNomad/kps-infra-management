#!/usr/bin/env bash
#---------------------------------------------------––––---–––-------–----------------
# Description: This script is used to create and delete the GCS Bucket
# for the Kubernetes Professional Services project.
#
# Copyright: 2023 Translucent Computing Inc.
#---------------------------------------------------––––---–––-------–----------------


# Bash safeties: exit on error, no unset variables, pipelines can't hide errors
set -o errexit
set -o nounset
set -o pipefail


# Checks if the .env files exits
if [[ ! -f "$(pwd)/.env" ]]; then
    echo -e "\033[1;31m.env file not found in the current directory.\033[0m"
    exit 1
fi

# include envvars
source "$(pwd)/.env"


commands="gcloud gsutil"
readonly log_file=~/manage_sa_bucket.log

# -----------------------------------------------------------------------------
# Function: init_gcloud
# Description:
#   This function provides a standardized way to set default configs to GCP
#   gcloud cli.
#
# Usage:
#   init_gcloud
#
# -----------------------------------------------------------------------------
init_gcloud() {
    gcloud config set project "${PROJECT_ID}" -q
    gcloud config set compute/region "${REGION}" -q
    gcloud config set compute/zone "${ZONE}" -q
}

# -----------------------------------------------------------------------------
# Function: log
# Description:
#   This function provides a standardized logging mechanism for the script.
#   It prefixes logs with the "[INFO]" tag to differentiate regular logs from errors.
#
# Usage:
#   log "Your log message here"
#
# Arguments:
#   $1: The message to be logged.
#   $2: The message type.
# -----------------------------------------------------------------------------
log() {
    local message="$1"
    local message_type="$2"

    if [[ "$message_type" == "INFO" ]]; then
        echo -e "\033[32m[INFO] $message\033[0m" | tee -a $log_file
    elif [[ "$message_type" == "ERROR" ]]; then
        echo -e "\033[31m[ERROR] $message\033[0m" | tee -a $log_file
    else
        echo -e "\033[31m[ERROR] While calling log function set INFO|ERROR as second parameter.\033[0m" | tee -a $log_file
    fi
}

# -----------------------------------------------------------------------------
# Function: validate_commands
# Description:
#   This function checks if the required commands are installed in the environment.
#
# Usage:
#   validate_commands
#
# -----------------------------------------------------------------------------
validate_commands() {
    log "Checking if commands are installed...." INFO
    for bin in $commands; do
        if ! command -v $bin &> /dev/null; then
            log "$bin could not be found in the PATH, install it before running this script." ERROR
            exit 127
        else
            log "$bin is installed." INFO
        fi
    done
}

# -----------------------------------------------------------------------------
# Function: create_gcs_bucket
# Description:
#   This function creates a GCS Bucket withi GCP.
#
# Usage:
#   create_gcs_bucket
#
# -----------------------------------------------------------------------------
create_gcs_bucket() {
    # Check if the bucket already exists
    if gsutil ls gs://$BUCKET_NAME &> /dev/null; then
        log "Bucket already exists." INFO
        exit 0
    fi

    # Create the bucket
    log "Creating GCS Bucket..." INFO
    gsutil mb -l $REGION gs://$BUCKET_NAME

    # Enable versioning
    log "Enabling versioning..." INFO
    gsutil versioning set on gs://$BUCKET_NAME

    # Attaching lifecycle rule to the bucket
    log "Attaching lifecycle rule...." INFO
    gsutil lifecycle set scripts/gcs_lifecycle.json gs://$BUCKET_NAME
}

# -----------------------------------------------------------------------------
# Function: delete_gcs_bucket
# Description:
#   This function deletes a GCS bucket within GCP.
#
# Usage:
#   delete_gcs_bucket
#
# -----------------------------------------------------------------------------
delete_gcs_bucket() {
    # Check if the bucket is empty
    if gsutil ls gs://$BUCKET_NAME/** &> /dev/null; then
        # If the bucket is not empty, print an error message and exit
        log "There are files within this bucket, it is not allowed to delete it using this script due to security reasons." ERROR
        exit 2
    else
        # If the bucket is empty, delete it
        log "Deleting GCS Bucket..." INFO
        gsutil rm -r gs://$BUCKET_NAME
    fi
}

case "$1" in
    create-bucket)
        init_gcloud
        validate_commands
        create_gcs_bucket
        ;;
    delete-bucket)
        init_gcloud
        validate_commands
        delete_gcs_bucket
        ;;
    *) log "Usage: $0 {run 'make help' in the repo root folder to see available options.}" ERROR
        ;;
esac
