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
-- MAGIC # ============================================================
-- MAGIC # GOLD: Himalaya_CPD_GT_PaidVisibility_Final_VW3 -> gold_paidvisibility
-- MAGIC # Keep only users present in usermaster (Employee Name not null)
-- MAGIC # ============================================================
-- MAGIC from pyspark.sql import functions as F
-- MAGIC 
-- MAGIC silver_table = "silver_paidvisibility"
-- MAGIC um_table     = "bronze_usermaster"
-- MAGIC gold_table   = "gold_paidvisibility"
-- MAGIC UM = dict(user="Emp User ID", name="Employee Name", year="Year", month="Month")
-- MAGIC 
-- MAGIC def c(x): return F.col(f"`{x}`")
-- MAGIC def k(col): return F.upper(F.trim(F.coalesce(F.col(col).cast("string"), F.lit(""))))
-- MAGIC def to_int(x): return F.expr(f"try_cast(trim(cast(`{x}` as string)) as int)")
-- MAGIC 
-- MAGIC sv = (spark.read.table(silver_table)
-- MAGIC       .withColumn("_u", k("Username"))
-- MAGIC       .withColumn("_y", F.year("VisitDate"))
-- MAGIC       .withColumn("_m", F.month("VisitDate")))
-- MAGIC 
-- MAGIC um = (spark.read.table(um_table)
-- MAGIC       .filter(c(UM["name"]).isNotNull())
-- MAGIC       .select(k(UM["user"]).alias("_u"),
-- MAGIC               to_int(UM["year"]).alias("_y"),
-- MAGIC               to_int(UM["month"]).alias("_m"))
-- MAGIC       .distinct())
-- MAGIC 
-- MAGIC gold = (sv.join(um, ["_u", "_y", "_m"], "left_semi")
-- MAGIC           .drop("_u", "_y", "_m", "silver_load_ts")
-- MAGIC           .withColumn("gold_load_ts", F.current_timestamp()))
-- MAGIC 
-- MAGIC (gold.write.format("delta").mode("overwrite")
-- MAGIC      .option("overwriteSchema", "true").saveAsTable(gold_table))
-- MAGIC 
-- MAGIC print(f"Silver: {sv.count()} | Gold: {spark.table(gold_table).count()}")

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
