#!/usr/bin/env bash
set -euo pipefail

: "${CS_API:?CS_API is required}"
: "${CS_TOKEN:?CS_TOKEN is required}"

WORKSPACE_ID="${1:?Workspace ID is required}"
EXPECTED_REF="${2:?Expected commit SHA is required}"

RESPONSE=$(curl -fsS \
   --connect-timeout 5 \
   --max-time 30 \
   -H "Authorization: Bearer ${CS_TOKEN}" \
   "${CS_API%/}/workspaces/${WORKSPACE_ID}/git/head")
   
ACTUAL_REF=$(jq -er '.head' <<< "$RESPONSE")

if [[ "$ACTUAL_REF" != "$EXPECTED_REF" ]]; then
   echo "ERROR: Git commit mismatch" >&2
   exit 1
fi

jq -n \
    --arg workspaceId "$WORKSPACE_ID" \
    --arg gitRef "$ACTUAL_REF" \
    '{
        workspaceId: $workspaceId,
        gitRef: $gitRef,
        commitVerified: "passed"
    }'