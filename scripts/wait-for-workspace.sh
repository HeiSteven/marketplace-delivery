#!/usr/bin/env bash
set -euo pipefail

: "${CS_API:?CS_API is required}"
: "${CS_TOKEN:?CS_TOKEN is required}"

WORKSPACE_ID="${1:?Workspace ID is required}"
TIMEOUT="${2:-180}"
INTERVAL=5

DEADLINE=$((SECONDS + TIMEOUT))

while (( SECONDS < DEADLINE )); do
   RESPONSE=$(curl -fsS \
       --connect-timeout 5 \
       --max-time 10 \
       -H "Authorization: Bearer ${CS_TOKEN}" \
       "${CS_API%/}/workspaces/${WORKSPACE_ID}/status")
	   
   if jq -e '.isRunning == true' \
		<<< "$RESPONSE" > /dev/null; then
        jq -n \
            --arg workspaceId "$WORKSPACE_ID" \
            '{
                workspaceId: $workspaceId,
                workspaceReady: "passed"
           }'
       exit 0
   fi
   
   sleep "$INTERVAL"
done

echo "ERROR: Workspace readiness timeout" >&2
exit 1