set -euo pipefail

: "${CS_API:?CS_API is required}"
: "${CS_TOKEN:?CS_TOKEN is required}"

EVIDENCE_FILE="${1:?Evidence file is required}"

WORKSPACE_ID=$(jq -er '.observed.workspaceId' "$EVIDENCE_FILE")

for endpoint in status git/head; do
	echo "=== ${endpoint} ==="

	curl -fsS \
      --connect-timeout 10 \
	  --max-time 30 \
	  -H "Authorization: Bearer ${CS_TOKEN}" \
	  "${CS_API%/}/workspaces/${WORKSPACE_ID}/${endpoint}"

	echo
done