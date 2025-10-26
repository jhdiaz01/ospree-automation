    pipeline {
      agent any

      tools { nodejs 'node18' } // Manage Jenkins → Global Tool Configuration → NodeJS installation named 'node18'

      options {
        timestamps()
        ansiColor('xterm')
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '20', artifactNumToKeepStr: '10'))
        timeout(time: 30, unit: 'MINUTES')
      }

      parameters {
        choice(name: 'ENV', choices: ['dev-ui', 'demo', 'stg', 'prod'], description: 'Target environment')
        string(name: 'COLLECTION', defaultValue: 'collections/Accounts_Directory.json', description: 'Path to Postman collection JSON in repo')
        string(name: 'ENV_FILE', defaultValue: 'env/DEV.json', description: 'Path to Postman environment JSON in repo')
        string(name: 'DATA_FILE', defaultValue: '', description: '(Optional) CSV/JSON for iteration data')
      }

      environment {
        REPORT_BASE = 'reports/newman'
      }

      stages {
        stage('Checkout') {
          steps {
            checkout scm
          }
        }

        stage('Install deps') {
          steps {
            sh '''
              set -e
              node -v
              npm -v
              if [ -f package.json ]; then
                npm ci
              else
                npm init -y >/dev/null 2>&1
                npm i -D newman newman-reporter-htmlextra newman-reporter-junitfull
              fi
            '''
          }
        }

        stage('Prepare runner') {
          steps {
            sh 'mkdir -p ci'
            writeFile file: 'ci/run-newman.sh', text: '''#!/usr/bin/env bash
set -euo pipefail

COLLECTION="${1:-collections/Accounts_Directory.json}"
ENV_FILE="${2:-env/DEV.json}"
DATA_FILE="${3:-}"
ACCESS_TOKEN="${ACCESS_TOKEN:-}"

TS="$(date +%Y%m%d-%H%M%S)"
REPORT_DIR="reports/newman/${TS}"
mkdir -p "${REPORT_DIR}"

DATA_ARG=""
if [[ -n "${DATA_FILE}" && -f "${DATA_FILE}" ]]; then
  DATA_ARG="--iteration-data ${DATA_FILE}"
fi

npx newman run "${COLLECTION}"   -e "${ENV_FILE}"   ${ACCESS_TOKEN:+--env-var access_token="${ACCESS_TOKEN}"}   ${DATA_ARG}   --reporters cli,htmlextra,junitfull   --reporter-htmlextra-export "${REPORT_DIR}/index.html"   --reporter-htmlextra-title "Ospree API Run - $(basename "${ENV_FILE}" .json)"   --reporter-junitfull-export "${REPORT_DIR}/results.xml"

ln -sfn "${TS}" reports/newman/latest
'''
            sh 'chmod +x ci/run-newman.sh'
          }
        }

        stage('Validate inputs') {
          steps {
            sh '''
              test -f "${COLLECTION}" || { echo "[ERROR] Missing collection: ${COLLECTION}"; exit 2; }
              test -f "${ENV_FILE}" || { echo "[ERROR] Missing env file: ${ENV_FILE}"; exit 2; }
            '''
          }
        }

        stage('Run API tests') {
          steps {
            withCredentials([string(credentialsId: 'access_token', variable: 'ACCESS_TOKEN')]) {
              sh '''
                set -e
                ./ci/run-newman.sh "${COLLECTION}" "${ENV_FILE}" "${DATA_FILE}"
              '''
            }
          }
        }
      }

      post {
        always {
          archiveArtifacts artifacts: 'reports/newman/**', fingerprint: true
          junit testResults: 'reports/newman/**/*.xml', allowEmptyResults: true
          publishHTML(target: [
            reportDir: 'reports/newman/latest',
            reportFiles: 'index.html',
            reportName: 'Newman HTML Report',
            keepAll: true,
            alwaysLinkToLastBuild: true
          ])
        }
      }
    }
