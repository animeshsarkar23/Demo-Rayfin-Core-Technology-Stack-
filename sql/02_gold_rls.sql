CREATE SECURITY POLICY Security.GoldSupplierPolicy
ADD FILTER PREDICATE Security.fn_SupplierRLS(SupplierEmail) ON dbo.gold_pack_readiness
WITH (STATE = ON);
GO
