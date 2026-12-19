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
-- MAGIC table = "PJP"     # <-- your PJP table name
-- MAGIC df = spark.read.table(table)
-- MAGIC 
-- MAGIC ym = F.concat_ws("_",
-- MAGIC                  F.year(F.col("`Visit Date`")).cast("string"),
-- MAGIC                  F.lpad(F.month(F.col("`Visit Date`")).cast("string"), 2, "0"))
-- MAGIC 
-- MAGIC df = (df
-- MAGIC       .withColumn("MonthYearUserKey",  F.concat_ws("_", ym, F.trim(F.col("`Emp User ID`"))))
-- MAGIC       .withColumn("MonthYearStoreKey", F.concat_ws("_", ym, F.trim(F.col("`StoreCode`")))))
-- MAGIC 
-- MAGIC df.write.format("delta").mode("overwrite").option("overwriteSchema", "true").saveAsTable(table)
-- MAGIC 
-- MAGIC display(spark.table(table).select("Visit Date", "Emp User ID", "StoreCode",
-- MAGIC                                   "MonthYearUserKey", "MonthYearStoreKey").limit(10))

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
