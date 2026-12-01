# Rayfin EU Battery Passport — Core Technology Stack

End-to-end supplier compliance ingestion, automated validation, and regulatory readiness reporting built on **Microsoft Entra ID**, **Azure Container Apps (Data API Builder)**, **Microsoft Fabric OneLakehouse**, and **Power BI Direct Lake**.

## Architecture Overview
1. **Identity & Security Plane (Microsoft Entra ID):** App registrations (`Rayfin-Battery-API` & `Rayfin-Supplier-Portal`) with `Supplier.ReadWrite` scope and `SESSION_CONTEXT` Row-Level Security (RLS).
2. **API & Ingestion Layer (Data API Builder on Azure Container Apps):** GraphQL (`/graphql`) and REST (`/api`) endpoints backed by Fabric SQL endpoints.
3. **Medallion Data Engine (Microsoft Fabric OneLakehouse):**
   - **Bronze (`dbo.BronzeCellSubmissions`):** Writable SQL landing table shortcutted into OneLake.
   - **Silver (`silver_component_data`):** PySpark engine validating `MassBalanceRatio >= 0.50` and `CarbonFootprintKg < 65.0`.
   - **Gold (`gold_pack_readiness`):** Final compliance classification (`EU_PASSPORT_READY` vs. `FAILED_VALIDATION`) with RLS enabled.
4. **Analytics Delivery (Power BI Direct Lake):** `EU_Battery_Passport_Dashboard` querying Gold Delta Parquet files directly in OneLake.
