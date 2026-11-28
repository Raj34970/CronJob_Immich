def runImmichScript(String scriptName, boolean bindEnv = true) {
    return {
        checkout scm
        wrap([$class: 'AnsiColorBuildWrapper', 'colorMapName': 'gnome-terminal']) {
            if (bindEnv) {
                withCredentials([file(credentialsId: "${env.IMMICH_ENV_ID}", variable: 'ENV_FILE')]) {
                    try {
                        sh """
                            set -euo pipefail
                            TARGET_ENV="${env.SCRIPTS_DIR}/.env"
                            cp "\$ENV_FILE" "\$TARGET_ENV"
                            chmod 600 "\$TARGET_ENV"
                            chmod +x "${env.SCRIPTS_DIR}/${scriptName}"
                            "${env.SCRIPTS_DIR}/${scriptName}"
                        """
                    } finally {
                        sh """
                            set -euo pipefail
                            rm -f "${env.SCRIPTS_DIR}/.env"
                        """
                    }
                }
            } else {
                sh """
                    set -euo pipefail
                    chmod +x "${env.SCRIPTS_DIR}/${scriptName}"
                    "${env.SCRIPTS_DIR}/${scriptName}"
                """
            }
        }
    }
}

pipeline {
    agent none

    environment {
        GIT_CREDS_ID  = 'backup-job-token'
        SCRIPTS_DIR   = '.'
        IMMICH_ENV_ID = 'immich-env-file'
        BACKUP_DIR    = '/mnt/data/immich-backups'
    }

    triggers {
        githubPush()
    }

    parameters {
        booleanParam(name: 'backup_db_immich', defaultValue: true, description: 'Run backup_db')
        booleanParam(name: 'backup_files_immich', defaultValue: true, description: 'Run backup_files')
        booleanParam(name: 'send_sftp_immich', defaultValue: true, description: 'Run send_sftp_immich')
        booleanParam(name: 'cleanup_immich', defaultValue: true, description: 'Run cleanup')
        booleanParam(name: 'sftp_cleanup', defaultValue: true, description: 'Run sftp_cleanup')
    }

    stages {
        stage('DB_backup') {
            when { expression { return params.backup_db_immich } }
            agent { label 'immich-home' }
            steps {
                script {
                    runImmichScript('backup_db_immich.sh', true)()
                }
            }
        }

        stage('backup_file_immich') {
            when { expression { return params.backup_files_immich } }
            agent { label 'immich-home' }
            steps {
                script {
                    runImmichScript('backup_file_immich.sh', true)()
                }
            }
        }

        stage('Sending_to_SFTP') {
            when { expression { return params.send_sftp_immich } }
            agent { label 'immich-home' }
            steps {
                script {
                    runImmichScript('send_sftp_immich.sh', true)()
                }
            }
        }

        stage('Container_VM_cleanup') {
            when { expression { return params.cleanup_immich } }
            agent { label 'immich-home' }
            steps {
                script {
                    runImmichScript('cleanup.sh', true)()
                }
            }
        }

        stage('VM_cleanup') {
            when { expression { return params.cleanup_immich } }
            agent { label 'immich-home' }
            steps {
                wrap([$class: 'AnsiColorBuildWrapper', 'colorMapName': 'gnome-terminal']) {
                    sh '''
                        set -euo pipefail

                        : "${BACKUP_DIR:?ERROR: BACKUP_DIR is unset or empty}"

                        RESOLVED_DIR="$(realpath -m "${BACKUP_DIR}")"
                        case "${RESOLVED_DIR}" in
                            ""|"/"|"/root"|"/root/scripts"|"/root/scripts/Immich"|"/mnt"|"/mnt/data"|"/mnt/data/immich")
                                echo "ERROR: Refusing to delete from unsafe path: ${RESOLVED_DIR}" >&2
                                exit 1
                                ;;
                        esac

                        if [ ! -d "${RESOLVED_DIR}" ]; then
                            echo "Backup directory ${RESOLVED_DIR} does not exist; skipping cleanup."
                            exit 0
                        fi

                        echo "Cleaning Immich backup files in ${RESOLVED_DIR}"
                        sudo find "${RESOLVED_DIR}" -maxdepth 1 -type f -name 'immich-*.tar.gz' -delete
                        sudo find "${RESOLVED_DIR}" -maxdepth 1 -type f -name 'immich-*.sql*' -delete
                    '''
                }
            }
        }

        stage('SFTP_cleanup') {
            when { expression { return params.sftp_cleanup } }
            agent { label 'SFTP' }
            steps {
                script {
                    runImmichScript('sftp_cleanup.sh', false)()
                }
            }
        }
    }
}