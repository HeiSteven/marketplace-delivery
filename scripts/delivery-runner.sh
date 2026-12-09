#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

: "${CS_TOKEN:?CS_TOKEN is required}"

INBOX=".local/delivery/requests"

umask 077
mkdir -p "$INBOX"

shopt -s nullglob

validate_workspace() {
   local job="$1"
   local evidence="$job/evidence.json"
   local workspace_id expected_ref actual_ref
   local status="succeeded"
   local readiness="pending"
   local commit="pending"
   local error_code=""
   local error_message=""
   
   workspace_id=$(jq -er '.observed.workspaceId' "$evidence")
   expected_ref=$(jq -er '.spec.gitRef' "$job/action.json")
   actual_ref=""
   
   if bash scripts/wait-for-workspace.sh "$workspace_id" \
		> "$job/readiness.json" 2> "$job/error.log"; then
       	
		readiness="passed"
		
        if bash scripts/verify-workspace-commit.sh \
           "$workspace_id" "$expected_ref" \
		   > "$job/commit.json" 2>> "$job/error.log"; then
		   
           actual_ref=$(jq -er '.gitRef' "$job/commit.json")
           commit="passed"
		   
       else
           status="failed"
           commit="failed"
           error_code="COMMIT_VERIFICATION_FAILED"
           error_message="Workspace commit could not be verified"
       fi
   else
       status="failed"
       readiness="failed"
       error_code="WORKSPACE_READINESS_FAILED"
       error_message="Workspace readiness could not be verified"
   fi
   
   jq \
       --arg timestamp "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
       --arg status "$status" \
       --arg readiness "$readiness" \
       --arg commit "$commit" \
       --arg gitRef "$actual_ref" \
       --arg errorCode "$error_code" \
       --arg errorMessage "$error_message" \
       '
       .timestamp = $timestamp |
       .status = $status |
       .validation.workspaceReady = $readiness |
       .validation.commitVerified = $commit |
       if $gitRef != "" then
           .observed.gitRef = $gitRef
       else . end |
       .error = (
           if $status == "failed" then
               {
                   code: $errorCode,
                   message: $errorMessage
               }
           else null end
       )
       ' "$evidence" > "$job/evidence.tmp"
	   
   mv "$job/evidence.tmp" "$evidence"
   
   echo "Action $status: $(basename "$job")"
}

echo "Delivery runner started"

while true; do
   for action in "$INBOX"/*/action.json; do
       job=$(dirname "$action")
	   
       # Resume validation without repeating provisioning.
       if [[ -f "$job/evidence.json" ]]; then
           if jq -e '.status == "accepted"' \
               "$job/evidence.json" > /dev/null; then
               validate_workspace "$job"
           fi
		   
           continue
       fi
	   
       # Prevent repeated provisioning.
       if ! mkdir "$job/claim" 2>/dev/null; then
           continue
       fi
	   
       echo "Processing action: $(basename "$job")"
	   
       if bash scripts/create-workspace.sh "$action" \
		   > "$job/evidence.tmp" \
           2> "$job/error.log"; then
		   
           mv "$job/evidence.tmp" "$job/evidence.json"
		   
           echo "Action accepted: $(basename "$job")"
		   
           validate_workspace "$job"
       else
           rm -f "$job/evidence.tmp"
           touch "$job/failed"
		   
           echo "Action failed: $(basename "$job")"
       fi
   done
   
   sleep 2
done