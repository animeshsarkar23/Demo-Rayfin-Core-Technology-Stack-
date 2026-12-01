-- ============================================================================
-- Step 2.2b: Entra ID Row-Level Security (RLS) on Bronze Landing Table
-- Filters rows dynamically using SESSION_CONTEXT(N'email') injected by DAB
-- ============================================================================

CREATE SCHEMA Security;
GO

CREATE FUNCTION Security.fn_SupplierRLS(@SupplierEmail AS VARCHAR(150))
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN SELECT 1 AS fn_result
WHERE @SupplierEmail = CAST(SESSION_CONTEXT(N'email') AS VARCHAR(150));
GO

CREATE SECURITY POLICY Security.SupplierPolicy
ADD FILTER PREDICATE Security.fn_SupplierRLS(SupplierEmail)
ON dbo.BronzeCellSubmissions
WITH (STATE = ON);
GO
