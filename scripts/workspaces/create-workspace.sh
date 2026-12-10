#!/usr/bin/env bash
set -euo pipefail
: "${CS_API:?CS_API is required}"
: "${CS_TOKEN:?CS_TOKEN is required}"
: "${CS_RESOURCE_GROUP_ID:?CS_RESOURCE_GROUP_ID is required}"
: "${CS_WORKSPACE_PLAN_ID:?CS_WORKSPACE_PLAN_ID is required}"
ACTION_FILE="${1:?Action file is required}"
# Validate action input (DEV only for now)
ACTION=$(jq -ces '
 if length == 1 then .[0]
 else error("Expected exactly one action")
 end |
 if (
   .schemaVersion == "1.0" and
   .operation == "workspace.create" and
   (.requestId | type == "string" and length > 0) and
   (.service | type == "string" and length > 0) and
   .target.platform == "codesphere" and
   .target.environment == "dev" and
   (.spec.workspaceName | type == "string" and length > 0) and
   (.spec.gitUrl | type == "string" and startswith("https://")) and
   (.spec.gitRef | type == "string" and test("^[a-f0-9]{40}$"))
 )
 then .
 else error("Invalid workspace creation action")
 end
' "$ACTION_FILE")
REQUEST_ID=$(jq -r '.requestId' <<< "$ACTION")
# Translate action into native Codesphere payload
PAYLOAD=$(jq -n \
 --argjson action "$ACTION" \
 --argjson resourceGroupId "$CS_RESOURCE_GROUP_ID" \
 --argjson planId "$CS_WORKSPACE_PLAN_ID" \
 '{
   resourceGroupId: $resourceGroupId,
   name: $action.spec.workspaceName,
   planId: $planId,
   isPrivateRepo: true,
   replicas: 1,
   gitUrl: $action.spec.gitUrl,
   gitRef: $action.spec.gitRef
 }')
# Execute native provisioning
RESPONSE=$(curl -fsS \
 --connect-timeout 10 \
 --max-time 60 \
 -X POST \
 -H "Authorization: Bearer ${CS_TOKEN}" \
 -H "Content-Type: application/json" \
 --data "$PAYLOAD" \
 "${CS_API%/}/workspaces")
# Extract observed state
if ! WORKSPACE_ID=$(jq -er '
 .id |
 select(type == "string" or type == "number") |
 tostring |
 select(length > 0)
' <<< "$RESPONSE"); then
 echo "ERROR: Workspace response requires inspection" >&2
 echo "Do not repeat provisioning before checking the workspace list" >&2
 jq -c 'if type == "object" then keys else type end' \
<<< "$RESPONSE" >&2
 exit 2
fi
# Generate execution evidence
jq -n \
 --arg requestId "$REQUEST_ID" \
 --arg workspaceId "$WORKSPACE_ID" \
 --arg timestamp "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
 '{
   schemaVersion: "1.0",
   requestId: $requestId,
   operation: "workspace.create",
   timestamp: $timestamp,
   status: "accepted",
   observed: {
     workspaceId: $workspaceId
   },
   validation: {
     workspaceReady: "pending",
     commitVerified: "pending"
   },
   error: null
 }'