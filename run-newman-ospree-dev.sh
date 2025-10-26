#!/bin/bash
TIMESTAMP=$(date +"%Y%m%d-%H%M")
REPORT_DIR="dev-newman-report-$TIMESTAMP"

mkdir -p ./reports/$REPORT_DIR

newman run ./Accounts_Directory.json \
  --environment ./DEV.json \
  --reporters cli,htmlextra,csv \
  --reporter-htmlextra-export ./reports/dev-html-report.html \
  --reporter-htmlextra-title "Ospree API Run - Dev" \
  --reporter-csv-export ./reports/dev-report.csv

echo "✅ Newman run complete! HTML report saved to: ./reports/$REPORT_DIR/report.html"