#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${CS_TOKEN:?CS_TOKEN is required}"
: "${CS_ENVIRONMENT:?CS_ENVIRONMENT is required}"
# Validate runtime dependencies before accepting actions.
for dependency in jq curl check-jsonschema flock; do
	if ! command -v "$dependency" >/dev/null 2>&1; then
		echo "ERROR: Missing runtime dependency: $dependency" >&2
		exit 1
	fi
done
INBOX=".local/delivery/requests"
ACTION_SCHEMA="contracts/action.schema.json"
EVIDENCE_SCHEMA="contracts/evidence.schema.json"
umask 077
mkdir -p "$INBOX"
shopt -s nullglob
# Exclusive execution within the shared inbox.
exec 9>"$INBOX/.runner.lock"
flock -n 9 || exit 1
validate_contract() {
   check-jsonschema --schemafile "$1" "$2" \
> /dev/null 2>&1
}
dispatch() {
   local operation="$1"
   local action="$2"
   case "$operation" in
       provider.read)
           bash scripts/providers/read-provider.sh "$action"
           ;;
       *)
           return 64
           ;;
   esac
}
write_evidence() {
   local job="$1"
   local status="$2"
   local observed="$3"
   local error="$4"
   jq -n \
       --slurpfile action "$job/action.json" \
       --arg timestamp "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
       --arg status "$status" \
       --argjson observed "$observed" \
       --argjson error "$error" \
       '
       $action[0] as $request |
       {
           schemaVersion: "2.0",
           requestId: $request.requestId,
           operation: $request.operation,
           service: $request.service,
           target: $request.target,
           timestamp: $timestamp,
           status: $status,
           observed: $observed,
           error: $error
       }
       ' > "$job/evidence.tmp"
   validate_contract "$EVIDENCE_SCHEMA" "$job/evidence.tmp"
   mv "$job/evidence.tmp" "$job/evidence.json"
}
reject_action() {
   local job="$1"
   local reason="$2"
   printf '%s\n' "$reason" > "$job/rejection.tmp"
   mv "$job/rejection.tmp" "$job/rejection"
   echo "Action rejected: $(basename "$job") ($reason)"
}
process_action() {
   local action="$1"
   local job operation request_id environment observed raw
   job=$(dirname "$action")
   [[ -f "$job/rejection" ]] && return 0
   if ! validate_contract "$ACTION_SCHEMA" "$action"; then
       reject_action "$job" "INVALID_ACTION_CONTRACT"
       return 0
   fi
   request_id=$(jq -er '.requestId' "$action")
   operation=$(jq -er '.operation' "$action")
   environment=$(jq -er '.target.environment' "$action")
   if [[ "$request_id" != "$(basename "$job")" ]]; then
       reject_action "$job" "REQUEST_ID_MISMATCH"
       return 0
   fi
   if [[ "$environment" != "$CS_ENVIRONMENT" ]]; then
       reject_action "$job" "TARGET_ENVIRONMENT_MISMATCH"
       return 0
   fi
   # Terminal evidence prevents repeated execution.
   if [[ -f "$job/evidence.json" ]]; then
       validate_contract "$EVIDENCE_SCHEMA" "$job/evidence.json"
       if jq -e '.status == "succeeded" or .status == "failed"' \
           "$job/evidence.json" > /dev/null; then
           return 0
       fi
   fi
   write_evidence "$job" "accepted" "null" "null"
   echo "Processing action: $request_id ($operation)"
   if raw=$(dispatch "$operation" "$action" 2>/dev/null) &&
        observed=$(
          jq -ces '
             if length == 1 and (.[0] | type == "object") then
                .[0]
           else
                error("Invalid capability output")
           end
        ' <<< "$raw"
     ); then
       write_evidence "$job" "succeeded" "$observed" "null"
       echo "Action succeeded: $request_id"
   else
       write_evidence "$job" "failed" "null" \
           '{"code":"CAPABILITY_EXECUTION_FAILED","message":"Capability execution failed"}'
       echo "Action failed: $request_id"
   fi
}
echo "Delivery runner started"
while true; do
   for action in "$INBOX"/*/action.json; do
       process_action "$action"
   done
   sleep 2
done