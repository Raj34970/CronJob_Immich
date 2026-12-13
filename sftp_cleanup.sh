#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$0")"

# Loading the .env file
if [ ! -f "${SCRIPT_DIR}/.env" ]; then
    echo "CRITICAL: No environment file found at ${SCRIPT_DIR}/.env, use the sample file." >&2
    exit 1
fi

set -a
source "${SCRIPT_DIR}/.env"
set +a

# Ensure SFTP_BACKUP_DIR is set and non-empty before running destructive commands
: "${SFTP_BACKUP_DIR:?SFTP_BACKUP_DIR is not set or empty in .env}"

echo "=====Deleting the immich old backups====="

for prefix in "immich_*" "immich-*" ; do
    find "${SFTP_BACKUP_DIR}" -maxdepth 1 -name "${prefix}" -printf '%T@ %p\0' \
        | sort -z -rn \
        | cut -z -d' ' -f2- \
        | tail -z -n +2 \
        | sudo xargs -0 --no-run-if-empty rm -rf --
done

echo "Disk space status for the SFTP server"
df -h "${SFTP_BACKUP_DIR}"

## to debug
# find /home/jenkins/Immich/ -maxdepth 1 -name "immich_app*" -printf '%T@ %p\0' | sort -z -rn | cut -z -d' ' -f2- | tail -z -n +2