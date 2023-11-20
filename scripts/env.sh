#!/usr/bin/env bash

# Bash safeties: exit on error, no unset variables, pipelines can't hide errors
set -o errexit
set -o nounset
set -o pipefail

CONFIG_OPTION=$1
PATH_TO_ENV_FILE=$2

declare -A VARS

# shellcheck disable=SC2002
# shellcheck disable=SC2046
while IFS='=' read -r key value; do
  VARS[$key]=$value
done < <(awk '!/^\s*#/' "$PATH_TO_ENV_FILE" | awk '!/^\s*$/')

# Validate the $CONFIG_OPTION parameter and echo the corresponding variable value
case "$CONFIG_OPTION" in
  SA_NAME|SA_KEY_PATH|PROJECT_ID|REGION|ZONE)
    echo "${VARS[$CONFIG_OPTION]:-}"
    ;;
  *)
    echo "Invalid option" >&2
    exit 1
    ;;
esac
