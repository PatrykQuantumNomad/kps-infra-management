#!/usr/bin/env bash

set -e

# This script queries a specified Google Compute Engine managed instance group for a running instance.
# It checks the group periodically, up to a maximum number of retries. Once a running instance is found,
# the script fetches and outputs the name and IP address of the instance.
#
# Author: Patryk Golabek <patryk@translucentcomputing.com>
# Copyright 2023 Translucent Computing Inc.

# Function to check for a command's existence
function check_command() {
    if ! type "$1" &> /dev/null; then
        echo "Error: $1 is not installed." 1>&2
        exit 1
    fi
}

# Check for required commands
check_command jq
check_command curl

# Assign variables from command line arguments
GROUP_NAME="$1"
ZONE="$2"
PROJECT="$3"
ACCESS_TOKEN="$4"
OUTPUT_FILE="$5"

echo "Running script with the following parameters:"
echo "GROUP_NAME: $GROUP_NAME"
echo "ZONE: $ZONE"
echo "PROJECT: $PROJECT"

MAX_RETRIES=10  # Maximum number of retries
RETRY_INTERVAL=30  # Seconds to wait between retries
RETRY_COUNT=0  # Initialize retry counter

# API Endpoints
BASE_URL="https://compute.googleapis.com/compute/v1/projects/$PROJECT/zones/$ZONE"
INSTANCE_GROUP_API="$BASE_URL/instanceGroups/$GROUP_NAME/listInstances"
INSTANCE_API="$BASE_URL/instances"

# Loop until a running instance is found
while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do

    # Fetch the list of instances in the managed group
    INSTANCES=$(curl -s --request POST \
                --header "Authorization: Bearer $ACCESS_TOKEN" \
                --header 'Accept: application/json' \
                --header 'Content-Type: application/json' \
                --data '{}' \
                --compressed \
                "$INSTANCE_GROUP_API" | jq -c '.')

    # Check if instances are empty
    if [ -z "$INSTANCES" ]; then
        echo "{\"error\": \"No instances found in the group $GROUP_NAME.\"}"
        exit 1
    fi

    # Parse the first running instance
    for row in $(echo "${INSTANCES}" | jq -r '.items[] | @base64'); do
        _jq() {
            echo ${row} | base64 --decode | jq -r ${1}
        }

        INSTANCE_NAME=$(_jq '.instance')
        STATUS=$(_jq '.status')

        if [ "$STATUS" == "RUNNING" ]; then
            # Fetch details of the running instance
            INSTANCE_DETAILS_URL="$INSTANCE_API/$(basename $INSTANCE_NAME)"
            DETAILS=$(curl -s --request GET \
                        --header "Authorization: Bearer $ACCESS_TOKEN" \
                        --header 'Accept: application/json' \
                        --compressed \
                        "$INSTANCE_DETAILS_URL" | jq -c '.')

            NAME=$(echo $DETAILS | jq -r '.name')
            IP=$(echo $DETAILS | jq -r '.networkInterfaces[0].networkIP')
            echo "{\"name\": \"$NAME\", \"ip_address\": \"$IP\"}" > "$OUTPUT_FILE"
            exit 0
        fi
    done

    # Increment the retry counter and wait
    RETRY_COUNT=$((RETRY_COUNT+1))
    sleep $RETRY_INTERVAL
done

# If maximum retries are reached, output a failure message
echo "{\"error\": \"Maximum retries reached. No running instance found.\"}"
exit 1
