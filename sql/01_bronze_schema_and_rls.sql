CREATE TABLE dbo.BronzeCellSubmissions (
    SubmissionID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierEmail VARCHAR(150) NOT NULL,
    PackSerial VARCHAR(50) NOT NULL,
    CathodeChemistry VARCHAR(50) NOT NULL,
    TotalMassKg DECIMAL(10,2) NOT NULL,
    ActiveMaterialMassKg DECIMAL(10,2) NOT NULL,
    CarbonFootprintKg DECIMAL(10,2) NOT NULL,
    SubmittedAt DATETIME2 DEFAULT GETUTCDATE()
);
GO

CREATE SCHEMA Security;
GO
CREATE FUNCTION Security.fn_SupplierRLS(@SupplierEmail AS VARCHAR(150))
RETURNS TABLE WITH SCHEMABINDING
AS RETURN SELECT 1 AS fn_result
WHERE @SupplierEmail = CAST(SESSION_CONTEXT(N'email') AS VARCHAR(150));
GO
CREATE SECURITY POLICY Security.SupplierPolicy
ADD FILTER PREDICATE Security.fn_SupplierRLS(SupplierEmail) ON dbo.BronzeCellSubmissions
WITH (STATE = ON);
GO
