#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./scripts/upload_to_defectdojo.sh "<SCAN_TYPE>" "<REPORT_FILE>" "<ENGAGEMENT_ID>"
# Example:
#   ./scripts/upload_to_defectdojo.sh "Opengrep Scan" "opengrep-report.json" "1"

SCAN_TYPE="${1:?Scan type is required}"
REPORT_FILE="${2:?Report file path is required}"
ENGAGEMENT_ID="${3:?DefectDojo engagement ID is required}"

: "${DEFECTDOJO_URL:?DEFECTDOJO_URL is not set}"
: "${DEFECTDOJO_API_TOKEN:?DEFECTDOJO_API_TOKEN is not set}"

if [ ! -f "$REPORT_FILE" ]; then
  echo "Report file not found: $REPORT_FILE"
  exit 1
fi

curl -fsS -X POST "${DEFECTDOJO_URL}/api/v2/reimport-scan/" \
  -H "Authorization: Token ${DEFECTDOJO_API_TOKEN}" \
  -F "scan_type=${SCAN_TYPE}" \
  -F "engagement=${ENGAGEMENT_ID}" \
  -F "file=@${REPORT_FILE}" \
  -F "active=true" \
  -F "verified=false" \
  -F "close_old_findings=true" \
  -F "do_not_reactivate=false"

echo "Uploaded ${REPORT_FILE} (${SCAN_TYPE}) to DefectDojo engagement #${ENGAGEMENT_ID}"
