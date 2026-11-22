# 🔄 immich Automated Backup & Retention Pipeline

An automated, Git-driven CI/CD backup and retention solution for immich using **Bash**, **SFTP**, and **Jenkins**.  
Every script update pushed to this repository automatically triggers the Jenkins pipeline via webhook, keeping backup routines version-controlled and self-updating across agents.

---

## 📋 Overview

This repository manages the full lifecycle of immich backups across two dedicated Jenkins agents (`immich-home` and `SFTP`):

1. **Database Backup (`backup_db_immich.sh`)** — Dumps the immich database on `immich-home`.
2. **Files & Config Backup (`backup_file_immich.sh`)** — Archives immich data and configuration files.
3. **Off-Site Transfer (`send_sftp_immich.sh`)** — Uploads generated backup archives to the remote SFTP server.
4. **Container & Local VM Cleanup (`cleanup.sh`)** — Cleans temporary artifacts and clears `/mnt/data/backups/*` after successful transfer.
5. **SFTP Retention Policy (`sftp_cleanup.sh`)** — Keeps only the **latest** backup for each prefix (`immich-config_`, `immich-data_`, `immich-db_`) and safely removes older backups.

---

## 🗂️ Repository Structure

```text
.
├── Jenkinsfile                 # Declarative Jenkins pipeline with Git checkout & webhook trigger
├── backup_db_immich.sh         # Dumps immich database
├── backup_file_immich.sh       # Archives immich data & config directories
├── send_sftp_immich.sh         # Transfers archives to the SFTP server
├── cleanup.sh                  # Cleans container/temporary backup files on immich host
├── sftp_cleanup.sh             # Prunes old backups on SFTP while keeping the latest snapshot
├── .env                        # Template for required environment variables
└── README.md                   # Project documentation