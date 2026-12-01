#!/bin/bash
# ============================================================================
# Stage 1: Authenticate with Entra ID & Resolve DAB Endpoint Variables
# ============================================================================

TENANT_ID="<YOUR_TENANT_ID>"
API_CLIENT_ID="<YOUR_API_CLIENT_ID>"
RESOURCE_GROUP="rg-rayfin-demo"
CONTAINER_APP="rayfin-dab-api"

az login --use-device-code \
  --tenant "$TENANT_ID" \
  --scope "api://${API_CLIENT_ID}/Supplier.ReadWrite"

export DAB_FQDN=$(az containerapp show --name "$CONTAINER_APP" --resource-group "$RESOURCE_GROUP" --query "properties.configuration.ingress.fqdn" -o tsv)
export DAB_URL="https://${DAB_FQDN}/graphql"
export TOKEN=$(az account get-access-token --scope "api://${API_CLIENT_ID}/Supplier.ReadWrite" --query "accessToken" -o tsv)
export USER_EMAIL=$(az account show --query "user.name" -o tsv)

echo "URL: $DAB_URL | User: $USER_EMAIL | Token Length: ${#TOKEN}"
