#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$0")"

# Load .env only if it exists (allows running locally while supporting Jenkins env injection)
if [ -f "${SCRIPT_DIR}/.env" ]; then
    set -a
    source "${SCRIPT_DIR}/.env"
    set +a
fi

# Verify the required variable is present (from Jenkins or .env) before proceeding
if [ -z "${SFTP_BACKUP_DIR:-}" ]; then
    echo "CRITICAL: SFTP_BACKUP_DIR is not set in the environment or .env file." >&2
    exit 1
fi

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