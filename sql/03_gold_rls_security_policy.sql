-- ============================================================================
-- Step 2.5: Entra ID Row-Level Security (RLS) on Gold SQL Analytics Endpoint
-- Target: BatteryOneLakehouse SQL Analytics Endpoint (dbo.gold_pack_readiness)
-- ============================================================================

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'Security')
    EXEC('CREATE SCHEMA Security');
GO

CREATE OR ALTER FUNCTION Security.fn_SupplierRLS(@SupplierEmail AS VARCHAR(150))
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN SELECT 1 AS fn_result
WHERE @SupplierEmail = CAST(SESSION_CONTEXT(N'email') AS VARCHAR(150));
GO

CREATE SECURITY POLICY Security.GoldSupplierPolicy
ADD FILTER PREDICATE Security.fn_SupplierRLS(SupplierEmail)
ON dbo.gold_pack_readiness
WITH (STATE = ON);
GO
