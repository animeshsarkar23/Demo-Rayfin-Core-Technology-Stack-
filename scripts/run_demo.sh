#!/bin/bash
DAB_FQDN=$(az containerapp show --name rayfin-dab-api --resource-group rg-rayfin-demo --query "properties.configuration.ingress.fqdn" -o tsv)
DAB_URL="https://${DAB_FQDN}/graphql"
TOKEN=$(az account get-access-token --scope "api://05589086-bef0-454e-95ac-aa19fdf42d9f/Supplier.ReadWrite" --query "accessToken" -o tsv)
USER_EMAIL=$(az account show --query "user.name" -o tsv)

echo "=== Querying Existing Packs (RLS Filtered) ==="
curl -s -X POST "$DAB_URL" -H "Content-Type: application/json" -H "Authorization: Bearer $TOKEN" \
  -d '{"query":"query { packReadinesses { items { SubmissionID PackSerial SupplierEmail CathodeChemistry CarbonFootprintKg } } }"}' | python3 -m json.tool

echo "=== Submitting Compliant Pack (PACK-DEMO-PASS) ==="
curl -s -X POST "$DAB_URL" -H "Content-Type: application/json" -H "Authorization: Bearer $TOKEN" \
  -d "{\"query\":\"mutation { createCellSubmission(item: { SupplierEmail: \\\"${USER_EMAIL}\\\", PackSerial: \\\"PACK-DEMO-PASS\\\", CathodeChemistry: \\\"LFP\\\", TotalMassKg: 500.0, ActiveMaterialMassKg: 370.0, CarbonFootprintKg: 41.5 }) { SubmissionID PackSerial } }\"}" | python3 -m json.tool
