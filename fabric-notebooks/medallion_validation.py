# ============================================================================
# Step 2.4: Microsoft Fabric PySpark Validation Engine (Bronze -> Silver -> Gold)
# Lakehouse: BatteryOneLakehouse
# ============================================================================

from pyspark.sql.functions import col, when, round

# 1. Read from Bronze Zone (OneLake Shortcut to BatteryBronzeIngestion)
df_bronze = spark.read.table("BronzeCellSubmissions")

# 2. PySpark Validation Engine (Mass Balance & Carbon Threshold Check -> Silver)
df_silver = df_bronze.withColumn(
    "MassBalanceRatio", round(col("ActiveMaterialMassKg") / col("TotalMassKg"), 2)
).withColumn(
    "IsMassBalanceValid",
    (col("ActiveMaterialMassKg") <= col("TotalMassKg")) & (col("MassBalanceRatio") >= 0.50)
).withColumn(
    "IsCarbonCompliant",
    col("CarbonFootprintKg") < 65.0
)

# Write Enriched Component Data to Silver Zone
df_silver.write.mode("overwrite").format("delta").saveAsTable("silver_component_data")

# 3. Aggregate Pack-Level Readiness into Gold Zone
df_gold = df_silver.withColumn(
    "PackReadinessStatus",
    when(col("IsMassBalanceValid") & col("IsCarbonCompliant"), "EU_PASSPORT_READY")
    .otherwise("FAILED_VALIDATION")
).select(
    "SubmissionID",
    "SupplierEmail",
    "PackSerial",
    "CathodeChemistry",
    "MassBalanceRatio",
    "CarbonFootprintKg",
    "PackReadinessStatus",
    "SubmittedAt"
)

df_gold.write.mode("overwrite").format("delta").saveAsTable("gold_pack_readiness")
display(df_gold)
