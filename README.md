# Rayfin EU Battery Passport — Core Technology Stack

End-to-end supplier compliance ingestion, automated validation, and regulatory readiness reporting built on **Microsoft Entra ID**, **Azure Container Apps (Data API Builder)**, **Microsoft Fabric OneLakehouse**, and **Power BI Direct Lake**.

## Architecture Overview

1. **Identity & Security Plane (Microsoft Entra ID)**
   - App registrations for `Rayfin-Battery-API` (`Supplier.ReadWrite` scope) and `Rayfin-Supplier-Portal`.
   - Custom JWT claims (`email`, `upn`) passed downstream via `SESSION_CONTEXT` to enforce Row-Level Security (RLS).
2. **API & Ingestion Layer (Data API Builder on Azure Container Apps)**
   - Exposes GraphQL (`/graphql`) and REST (`/api`) endpoints backed by Fabric SQL endpoints.
   - Enforces bearer-token authentication and tenant isolation.
3. **Medallion Data Engine (Microsoft Fabric OneLakehouse)**
   - **Bronze (`dbo.BronzeCellSubmissions`):** Writable SQL landing table shortcutted as Delta Parquet into OneLake.
   - **Silver (`silver_component_data`):** PySpark validation engine calculating `MassBalanceRatio` (`ActiveMaterialMassKg / TotalMassKg >= 0.50`) and carbon compliance (`CarbonFootprintKg < 65.0`).
   - **Gold (`gold_pack_readiness`):** Aggregates final battery pack compliance (`EU_PASSPORT_READY` vs. `FAILED_VALIDATION`) with RLS enabled.
4. **External Supplier Client (`Rayfin-Supplier-Portal`)**
   - React + TypeScript client using `@azure/msal-react` to sign in via Entra ID and execute GraphQL mutations and queries.
5. **Analytics Delivery (Power BI Direct Lake)**
   - `EU_Battery_Passport_Dashboard` queries Gold Delta Parquet files directly in OneLake with zero scheduled refreshes.

## Repository Structure

```text
├── README.md                                  # Architecture overview & setup instructions
├── .gitignore                                 # Excludes secrets, tokens, and local build artifacts
├── sql/
│   ├── 01_bronze_schema_and_seed.sql          # BronzeCellSubmissions DDL and demo seed rows
│   ├── 02_bronze_rls_security_policy.sql      # Entra ID SESSION_CONTEXT RLS on Bronze table
│   └── 03_gold_rls_security_policy.sql        # Entra ID SESSION_CONTEXT RLS on Gold SQL endpoint
├── fabric-notebooks/
│   └── medallion_validation.py                # PySpark Bronze -> Silver -> Gold compliance engine
├── dab-api/
│   ├── dab-config.template.json               # Sanitized primary DAB configuration (Bronze write)
│   └── dab-config.gold.template.json          # Sanitized companion DAB configuration (Gold read)
├── supplier-ui/
│   ├── package.json                           # React/TypeScript dependencies (@azure/msal-react)
│   └── src/
│       ├── authConfig.ts                      # MSAL Entra ID configuration template
│       └── App.tsx                            # GraphQL mutation & query client with bearer token
├── scripts/
│   ├── 01_auth_and_env.sh                     # Azure CLI device-code login & DAB FQDN resolution
│   ├── 02_run_graphql_demo.sh                 # Live GraphQL query & Pass/Fail mutation script
│   └── queries.graphql                        # Standalone GraphQL operations
└── docs/
    └── architecture_walkthrough.md            # End-to-end deployment & verification guide
```
