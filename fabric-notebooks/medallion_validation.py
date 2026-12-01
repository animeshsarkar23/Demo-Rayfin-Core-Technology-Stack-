from pyspark.sql.functions import col, when, round

df_bronze = spark.read.table("BronzeCellSubmissions")

df_silver = df_bronze.withColumn(
    "MassBalanceRatio", round(col("ActiveMaterialMassKg") / col("TotalMassKg"), 2)
).withColumn(
    "IsMassBalanceValid", (col("ActiveMaterialMassKg") <= col("TotalMassKg")) & (col("MassBalanceRatio") >= 0.50)
).withColumn(
    "IsCarbonCompliant", col("CarbonFootprintKg") < 65.0
)
df_silver.write.mode("overwrite").format("delta").saveAsTable("silver_component_data")

df_gold = df_silver.withColumn(
    "PackReadinessStatus",
    when(col("IsMassBalanceValid") & col("IsCarbonCompliant"), "EU_PASSPORT_READY")
    .otherwise("FAILED_VALIDATION")
).select(
    "SubmissionID", "SupplierEmail", "PackSerial", "CathodeChemistry",
    "MassBalanceRatio", "CarbonFootprintKg", "PackReadinessStatus", "SubmittedAt"
)
df_gold.write.mode("overwrite").format("delta").saveAsTable("gold_pack_readiness")
display(df_gold)
