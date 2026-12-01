-- ============================================================================
-- Step 2.2: Writable Ingestion Landing Table (Bronze Bridge)
-- Target: Microsoft Fabric SQL Database / Warehouse (BatteryBronzeIngestion)
-- ============================================================================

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

-- Seed demo rows for multi-tenant supplier isolation testing
INSERT INTO dbo.BronzeCellSubmissions 
    (SupplierEmail, PackSerial, CathodeChemistry, TotalMassKg, ActiveMaterialMassKg, CarbonFootprintKg)
VALUES 
    ('supplierA@yourdomain.com', 'PACK-EU-101', 'NMC811', 420.00, 310.00, 58.20),
    ('supplierB@yourdomain.com', 'PACK-EU-102', 'LFP', 480.00, 350.00, 44.50);
GO
