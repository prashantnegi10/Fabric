-- Fabric notebook source

-- METADATA ********************

-- META {
-- META   "kernel_info": {
-- META     "name": "synapse_pyspark"
-- META   },
-- META   "dependencies": {
-- META     "lakehouse": {
-- META       "default_lakehouse": "941eb963-bc77-4afd-a30e-0f20ee4f91e8",
-- META       "default_lakehouse_name": "Himalaya_LH",
-- META       "default_lakehouse_workspace_id": "c526fa68-b203-435f-af77-ee5ab1646ef9",
-- META       "known_lakehouses": [
-- META         {
-- META           "id": "941eb963-bc77-4afd-a30e-0f20ee4f91e8"
-- META         }
-- META       ]
-- META     }
-- META   }
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC from pyspark.sql import functions as F
-- MAGIC 
-- MAGIC table = "bronze_paidmaster"
-- MAGIC 
-- MAGIC def t(col): return F.trim(F.col(f"`{col}`").cast("string"))
-- MAGIC 
-- MAGIC df = spark.read.table(table)
-- MAGIC 
-- MAGIC ym = F.concat_ws("_", t("Year"), F.lpad(t("Month"), 2, "0"))
-- MAGIC 
-- MAGIC df = (df
-- MAGIC       .withColumn("YearMonthStoreKey",
-- MAGIC                   F.concat_ws("_", ym, t("LisStoreCode")))
-- MAGIC       .withColumn("PaidKey",
-- MAGIC                   F.concat_ws("_", ym, t("LisStoreCode"), t("POSMCode"), t("POSM Brand Name"))))
-- MAGIC 
-- MAGIC (df.write.format("delta")
-- MAGIC    .mode("overwrite")
-- MAGIC    .option("overwriteSchema", "true")
-- MAGIC    .saveAsTable(table))
-- MAGIC 
-- MAGIC display(spark.table(table)
-- MAGIC         .select("Year", "Month", "LisStoreCode", "POSMCode", "POSM Brand Name",
-- MAGIC                 "YearMonthStoreKey", "PaidKey")
-- MAGIC         .limit(10))

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- Type a Spark SQL query to get started.


-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }
