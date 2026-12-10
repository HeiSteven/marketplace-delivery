#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ACTION="${1:?Action file is required}"
PROVIDER_NAME=$(jq -er '.spec.providerName' "$ACTION")
SCHEMA_VERSION=$(jq -er '.spec.providerSchemaVersion' "$ACTION")
bash "$SCRIPT_DIR/get-provider.sh" \
   "$PROVIDER_NAME" \
   "$SCHEMA_VERSION" |
jq -e \
   --arg name "$PROVIDER_NAME" \
   --arg schemaVersion "$SCHEMA_VERSION" \
   '
   if .name != $name or .schemaVersion != $schemaVersion then
       error("Provider identity mismatch")
   else
       {
           providerName: .name,
           providerSchemaVersion: .schemaVersion,
           displayName: .displayName,
           versions: (
               .versions |
               if type == "object" then
                   to_entries |
                   map({
                       version: .key,
                       gitRef: .value.gitRef,
                       ciProfile: .value.ciProfile
                   })
               elif type == "array" then
                   map({
                       version: .version,
                       gitRef: .gitRef,
                       ciProfile: .ciProfile
                   })
               else
                   error("Unsupported provider version structure")
               end
           )
       }
   end
   '