#!/usr/bin/env bash
#---------------------------------------------------––––---–––-------–----------------
# Description: This script is used to both create and delete the Service Account
#              and the GCS Bucket for the Kubernetes Professional Services project.
# Author: Atila R Santos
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


COMMANDS="gcloud gsutil"
SA_DESCRIPTION="Service account that will allow us to create GCP resources through Terraform."
SA_DISPLAY_NAME="Kps service account"
SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
LOG_FILE=~/manage_sa_bucket.log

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
        echo -e "\033[32m[INFO] $message\033[0m" | tee -a $LOG_FILE
    elif [[ "$message_type" == "ERROR" ]]; then
        echo -e "\033[31m[ERROR] $message\033[0m" | tee -a $LOG_FILE
    else
        echo -e "\033[31m[ERROR] While calling log function set INFO|ERROR as second parameter.\033[0m" | tee -a $LOG_FILE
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
    for bin in $COMMANDS; do
        if ! command -v $bin &> /dev/null; then
            log "$bin could not be found in the PATH, install it before running this script." ERROR
            exit 127
        else
            log "$bin is installed." INFO
        fi
    done
}


# -----------------------------------------------------------------------------
# Function: service_account_exists
# Description:
#   This function checks if service account exists before executing managemnt
#   commands against it.
#
# Usage:
#   service_account_exists
#
# -----------------------------------------------------------------------------
service_account_exists() {
    if gcloud iam service-accounts describe "$SA_EMAIL" &> /dev/null; then
        log "Service account '$SA_EMAIL' exists." INFO
    else
        log "Service account '$SA_EMAIL' does not exist. Let's create it!" INFO
        return 1
    fi
}

# -----------------------------------------------------------------------------
# Function: create_service_account
# Description:
#   This function creates a GCP service account that'll be used in the Terraform
#   scripts to create resources within GCP.
#
# Usage:
#   create_service_account
#
# -----------------------------------------------------------------------------
create_service_account() {
    if service_account_exists; then
       # Leaving gracefully since SA exists.
       exit 0
    else
        log "Creating service account...." INFO
        # Create service account
        gcloud iam service-accounts create $SA_NAME \
            --description="$SA_DESCRIPTION" \
            --display-name="$SA_DISPLAY_NAME"
    fi

}

# -----------------------------------------------------------------------------
# Function: role_is_bound
# Description:
#   This function checks if a specific IAM role is already bound to a service account.
#   It uses the `gcloud` command to fetch the IAM policy and then checks if the role
#   is associated with the given service account.
#
# Usage:
#   role_is_bound "project_id" "service_account_email" "role"
# Returns:
#   0 (true) if the role is bound to the service account, 1 (false) otherwise.
# -----------------------------------------------------------------------------
role_is_bound() {
    local role="$1"

    gcloud projects get-iam-policy "$PROJECT_ID" --flatten="bindings[]" \
        --format='table(bindings.role,bindings.members)' \
        | grep "$role" \
        | grep "$SA_EMAIL" > /dev/null
}

# -----------------------------------------------------------------------------
# Function: bind_roles_to_service_account
# Description:
#   This function binds a list of IAM roles to a service account if it's not already bound.
#   It uses the `role_is_bound` function to check for existing bindings and then
#   uses the `gcloud` command to add the role if necessary.
#
# Usage:
#   bind_roles_to_service_account
# -----------------------------------------------------------------------------
bind_roles_to_service_account() {

    for role in $ROLES_TO_BIND; do
        # Check if the role is already assigned to the service account
        if role_is_bound $role; then
            log "$role is already assigned to $SA_EMAIL." INFO
        else
            # Bind the role to the service account
            gcloud projects add-iam-policy-binding $PROJECT_ID \
                --member="serviceAccount:$SA_EMAIL" \
                --role="$role" \
                --quiet
            log "$role binded to $SA_EMAIL." INFO
        fi
    done
}

# -----------------------------------------------------------------------------
# Function: download_service_account_key
# Description:
#   This function downloads the service account key so it can be used to auth
#   the terraform code.
#
# Usage:
#   download_service_account_key
#
# -----------------------------------------------------------------------------
download_service_account_key() {
    local SA_CREDS="${SA_KEY_PATH}/${SA_NAME}.json"

    log "Downloading service account key..." INFO
    if gcloud iam service-accounts keys create "${SA_CREDS}" \
        --iam-account "${SA_EMAIL}"; then
        log "Service account key downloaded succesfully" INFO
    else
        log "Failed to download the service account key." ERROR
    fi
}

# -----------------------------------------------------------------------------
# Function: delete_service_account
# Description:
#   This function allow us to delete the service account within GCP.
#
# Usage:
#   delete_service_account
#
# -----------------------------------------------------------------------------
delete_service_account() {
    local SA_PATH=$SA_KEY_PATH/$SA_NAME.json

    if ! gcloud iam service-accounts describe $SA_EMAIL &> /dev/null; then
        log "\033[1;31m Service account $SA_EMAIL does not exist. \033[0m"
        exit 2
    fi
    # Delete the service account
    gcloud iam service-accounts delete $SA_EMAIL
    log "\033[32mService account deleted.\033[0m"

    # Delete the key file
    if [[ -f $SA_PATH ]]; then
        rm $SA_PATH
        log "\033[32mService account key removed.\033[0m]"
    fi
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
    create-all)
        init_gcloud
        validate_commands
        create_service_account
        bind_roles_to_service_account
        download_service_account_key
        create_gcs_bucket
        ;;
    create-sa)
        init_gcloud
        validate_commands
        create_service_account
        bind_roles_to_service_account
        download_service_account_key
        ;;
    create-bucket)
        init_gcloud
        validate_commands
        create_gcs_bucket
        ;;
    delete-all)
        init_gcloud
        validate_commands
        delete_service_account
        delete_gcs_bucket
        ;;
    delete-sa)
        init_gcloud
        validate_commands
        delete_service_account
        ;;
    delete-bucket)
        init_gcloud
        validate_commands
        delete_gcs_bucket
        ;;
    validate-bins)
        init_gcloud
        validate_commands
        ;;
    bind-roles)
        init_gcloud
        validate_commands
        bind_roles_to_service_account
        ;;
    *) log "Usage: $0 {run 'make help' in the repo root folder to see available options.}" ERROR
        ;;
esac
