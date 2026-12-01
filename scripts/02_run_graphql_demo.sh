#!/bin/bash
# ============================================================================
# Stage 2: Execute Live GraphQL Queries & Transactional Supplier Mutations
# ============================================================================

if [ -z "$DAB_URL" ] || [ -z "$TOKEN" ]; then
  echo "Error: Run 'source ./01_auth_and_env.sh' first."
  exit 1
fi

echo "=== 1. Querying Existing Packs (Proves Entra ID RLS) ==="
curl -s -X POST "$DAB_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"query":"query { packReadinesses { items { SubmissionID PackSerial SupplierEmail CathodeChemistry CarbonFootprintKg } } }"}' | python3 -m json.tool

echo "=== 2. Submitting Compliant Pack (PACK-DEMO-PASS) ==="
curl -s -X POST "$DAB_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"query\":\"mutation { createCellSubmission(item: { SupplierEmail: \\\"${USER_EMAIL}\\\", PackSerial: \\\"PACK-DEMO-PASS\\\", CathodeChemistry: \\\"LFP\\\", TotalMassKg: 500.0, ActiveMaterialMassKg: 370.0, CarbonFootprintKg: 41.5 }) { SubmissionID PackSerial } }\"}" | python3 -m json.tool

echo "=== 3. Submitting Non-Compliant Pack (PACK-DEMO-FAIL) ==="
curl -s -X POST "$DAB_URL" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"query\":\"mutation { createCellSubmission(item: { SupplierEmail: \\\"${USER_EMAIL}\\\", PackSerial: \\\"PACK-DEMO-FAIL\\\", CathodeChemistry: \\\"NMC811\\\", TotalMassKg: 400.0, ActiveMaterialMassKg: 140.0, CarbonFootprintKg: 92.4 }) { SubmissionID PackSerial } }\"}" | python3 -m json.tool
