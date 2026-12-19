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
-- MAGIC 
-- MAGIC path = "Files/Master/store_master"
-- MAGIC 
-- MAGIC df = spark.read.parquet(path)
-- MAGIC 
-- MAGIC df.show()

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC df.write.format("delta") \
-- MAGIC     .mode("overwrite") \
-- MAGIC     .option("delta.columnMapping.mode", "name") \
-- MAGIC     .option("delta.minReaderVersion", "2") \
-- MAGIC     .option("delta.minWriterVersion", "5") \
-- MAGIC     .saveAsTable("bronze_storemaster")


-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC path = "Files/Master/user_master"
-- MAGIC df = spark.read.parquet(path)
-- MAGIC 
-- MAGIC df.write.format("delta") \
-- MAGIC     .mode("overwrite") \
-- MAGIC     .option("delta.columnMapping.mode", "name") \
-- MAGIC     .option("delta.minReaderVersion", "2") \
-- MAGIC     .option("delta.minWriterVersion", "5") \
-- MAGIC     .saveAsTable("bronze_usermaster")

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC path = "Files/Master/sos_master"
-- MAGIC df = spark.read.parquet(path)
-- MAGIC 
-- MAGIC df.write.format("delta") \
-- MAGIC     .mode("overwrite") \
-- MAGIC     .option("delta.columnMapping.mode", "name") \
-- MAGIC     .option("delta.minReaderVersion", "2") \
-- MAGIC     .option("delta.minWriterVersion", "5") \
-- MAGIC     .saveAsTable("bronze_sosmaster")

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC path = "Files/Master/product_master"
-- MAGIC df = spark.read.parquet(path)
-- MAGIC 
-- MAGIC df.write.format("delta") \
-- MAGIC     .mode("overwrite") \
-- MAGIC     .option("delta.columnMapping.mode", "name") \
-- MAGIC     .option("delta.minReaderVersion", "2") \
-- MAGIC     .option("delta.minWriterVersion", "5") \
-- MAGIC     .saveAsTable("bronze_productmaster")

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC path = "Files/Master/paid_master"
-- MAGIC df = spark.read.parquet(path)
-- MAGIC 
-- MAGIC df.write.format("delta") \
-- MAGIC     .mode("overwrite") \
-- MAGIC     .option("delta.columnMapping.mode", "name") \
-- MAGIC     .option("delta.minReaderVersion", "2") \
-- MAGIC     .option("delta.minWriterVersion", "5") \
-- MAGIC     .saveAsTable("bronze_paidmaster")

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC path = "Files/Master/pjp"
-- MAGIC df = spark.read.parquet(path)
-- MAGIC 
-- MAGIC df.write.format("delta") \
-- MAGIC     .mode("overwrite") \
-- MAGIC     .option("delta.columnMapping.mode", "name") \
-- MAGIC     .option("delta.minReaderVersion", "2") \
-- MAGIC     .option("delta.minWriterVersion", "5") \
-- MAGIC     .saveAsTable("bronze_pjp")

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC path = "Files/Master/msl_master"
-- MAGIC df = spark.read.parquet(path)
-- MAGIC 
-- MAGIC df.write.format("delta") \
-- MAGIC     .mode("overwrite") \
-- MAGIC     .option("delta.columnMapping.mode", "name") \
-- MAGIC     .option("delta.minReaderVersion", "2") \
-- MAGIC     .option("delta.minWriterVersion", "5") \
-- MAGIC     .saveAsTable("bronze_msl")

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%sql
-- MAGIC 
-- MAGIC DESCRIBE HISTORY bronze_storemaster

-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

--For Version History
# %%pyspark
# df = spark.read \
#     .format("delta") \
#     .option("versionAsOf", 1) \
#     .load("Tables/bronze_storemaster")

# display(df)

# RESTORE TABLE Store_Master TO VERSION AS OF 4

-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%sql
-- MAGIC 


-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }
