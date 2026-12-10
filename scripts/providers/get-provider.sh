#!/usr/bin/env bash
set -euo pipefail

: "${CS_API:?Missing API URL}"
: "${CS_TOKEN:?Missing API token}"
: "${CS_RESOURCE_GROUP_ID:?Missing resource group ID}"

PROVIDER_NAME="${1:?Missing provider name}"
SCHEMA_VERSION="${2:?Missing schema version}"

curl -fsS \
  -H "Authorization: Bearer ${CS_TOKEN}" \
  "${CS_API}/managed-services/providers?resourceGroupId=${CS_RESOURCE_GROUP_ID}" \
  | jq -e \
    --arg name "$PROVIDER_NAME" \
    --arg schema "$SCHEMA_VERSION" \
    '[
	  .. | objects |
	  select(.name? == $name and .schemaVersion? == $schema)
    ] |
    if length == 1 then
	  .[0]
    else
	  error("Expected exactly one matching provider")
    end'