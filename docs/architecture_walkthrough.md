# End-to-End Implementation Walkthrough

## Step 1: Identity & Security Plane (Microsoft Entra ID)
- Registered `Rayfin-Battery-API` with exposed scope `Supplier.ReadWrite` and optional JWT claims (`email`, `upn`).
- Registered `Rayfin-Supplier-Portal` SPA with delegated `Supplier.ReadWrite` permission.

## Step 2: Fabric OneLakehouse Data Engine
- Created `BatteryOneLakehouse` and writable SQL table `dbo.BronzeCellSubmissions` in `BatteryBronzeIngestion`.
- Enforced `Security.SupplierPolicy` using `SESSION_CONTEXT(N'email')` on both Bronze and Gold SQL endpoints.
- Built PySpark Medallion notebook validating `MassBalanceRatio >= 0.50` and `CarbonFootprintKg < 65.0`.

## Step 3: Data API Builder (DAB)
- Configured `dab-config.json` and `dab-config.gold.json` with `set-session-context: true` and Entra ID JWT authentication.

## Step 4 & 5: External Supplier UI & Power BI Direct Lake
- Built React MSAL client (`Rayfin-Supplier-Portal`) and `EU_Battery_Passport_Dashboard` over OneLake Direct Lake.
