pipeline {

    agent none

    environment {
        GIT_CREDS_ID     = 'backup-job-token'
        SCRIPTS_DIR      = '.'
        IMMICH_ENV_ID    = 'immich-env-file'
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
                checkout scm
                withCredentials([file(credentialsId: "${env.IMMICH_ENV_ID}", variable: 'ENV_FILE')]) {
                    wrap([$class: 'AnsiColorBuildWrapper', 'colorMapName': 'gnome-terminal']) {
                        sh """
                            rm -f "${env.SCRIPTS_DIR}/.env"
                            cp "\$ENV_FILE" "${env.SCRIPTS_DIR}/.env"
                            chmod 600 "${env.SCRIPTS_DIR}/.env"
                            chmod +x "${env.SCRIPTS_DIR}/backup_db_immich.sh"
                            "${env.SCRIPTS_DIR}/backup_db_immich.sh"
                        """
                    }
                }
            }
            post {
                always {
                    sh "rm -f '${env.SCRIPTS_DIR}/.env'"
                }
            }
        }

        stage('backup_file_immich') {
            when { expression { return params.backup_files_immich } }
            agent { label 'immich-home' }
            steps {
                checkout scm
                withCredentials([file(credentialsId: "${env.IMMICH_ENV_ID}", variable: 'ENV_FILE')]) {
                    wrap([$class: 'AnsiColorBuildWrapper', 'colorMapName': 'gnome-terminal']) {
                        sh """
                            rm -f "${env.SCRIPTS_DIR}/.env"
                            cp "\$ENV_FILE" "${env.SCRIPTS_DIR}/.env"
                            chmod 600 "${env.SCRIPTS_DIR}/.env"
                            chmod +x "${env.SCRIPTS_DIR}/backup_file_immich.sh"
                            "${env.SCRIPTS_DIR}/backup_file_immich.sh"
                        """
                    }
                }
            }
            post {
                always {
                    sh "rm -f '${env.SCRIPTS_DIR}/.env'"
                }
            }
        }

        stage('Sending_to_SFTP') {
            when { expression { return params.send_sftp_immich } }
            agent { label 'immich-home' }
            steps {
                checkout scm
                withCredentials([file(credentialsId: "${env.IMMICH_ENV_ID}", variable: 'ENV_FILE')]) {
                    wrap([$class: 'AnsiColorBuildWrapper', 'colorMapName': 'gnome-terminal']) {
                        sh """
                            rm -f "${env.SCRIPTS_DIR}/.env"
                            cp "\$ENV_FILE" "${env.SCRIPTS_DIR}/.env"
                            chmod 600 "${env.SCRIPTS_DIR}/.env"
                            chmod +x "${env.SCRIPTS_DIR}/send_sftp_immich.sh"
                            "${env.SCRIPTS_DIR}/send_sftp_immich.sh"
                        """
                    }
                }
            }
            post {
                always {
                    sh "rm -f '${env.SCRIPTS_DIR}/.env'"
                }
            }
        }

        stage('Container_VM_cleanup') {
            when { expression { return params.cleanup_immich } }
            agent { label 'immich-home' }
            steps {
                checkout scm
                withCredentials([file(credentialsId: "${env.IMMICH_ENV_ID}", variable: 'ENV_FILE')]) {
                    wrap([$class: 'AnsiColorBuildWrapper', 'colorMapName': 'gnome-terminal']) {
                        sh """
                            rm -f "${env.SCRIPTS_DIR}/.env"
                            cp "\$ENV_FILE" "${env.SCRIPTS_DIR}/.env"
                            chmod 600 "${env.SCRIPTS_DIR}/.env"
                            chmod +x "${env.SCRIPTS_DIR}/cleanup.sh"
                            "${env.SCRIPTS_DIR}/cleanup.sh"
                        """
                    }
                }
            }
            post {
                always {
                    sh "rm -f '${env.SCRIPTS_DIR}/.env'"
                }
            }
        }

        stage('VM_cleanup') {
            when { expression { return params.cleanup_immich } }
            agent { label 'immich-home' }
            steps {
                wrap([$class: 'AnsiColorBuildWrapper', 'colorMapName': 'gnome-terminal']) {
                    sh '''
                        echo "Cleaning the VM backups"
                        sudo rm -rf "${BACKUP_DIR}"/*
                    '''
                }
            }
        }

        stage('SFTP_cleanup') {
            when { expression { return params.sftp_cleanup } }
            agent { label 'SFTP' }
            steps {
                checkout scm
                withCredentials([file(credentialsId: "${env.IMMICH_ENV_ID}", variable: 'ENV_FILE')]) {
                    wrap([$class: 'AnsiColorBuildWrapper', 'colorMapName': 'gnome-terminal']) {
                        sh """
                            rm -f "${env.SCRIPTS_DIR}/.env"
                            cp "\$ENV_FILE" "${env.SCRIPTS_DIR}/.env"
                            chmod 600 "${env.SCRIPTS_DIR}/.env"
                            chmod +x "${env.SCRIPTS_DIR}/sftp_cleanup.sh"
                            "${env.SCRIPTS_DIR}/sftp_cleanup.sh"
                        """
                    }
                }
            }
            post {
                always {
                    sh "rm -f '${env.SCRIPTS_DIR}/.env'"
                }
            }
        }
    }
}