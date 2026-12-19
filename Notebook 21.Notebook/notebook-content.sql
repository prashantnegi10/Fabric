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
-- MAGIC # GOLD: Himalaya_CPD_GT_Freevisibility_final -> gold_freevisibility
-- MAGIC # ============================================================
-- MAGIC from pyspark.sql import functions as F
-- MAGIC 
-- MAGIC # ---------- CONFIG ----------
-- MAGIC silver_table = "silver_freevisibility"
-- MAGIC sm_table     = "bronze_storemaster"
-- MAGIC um_table     = "bronze_usermaster"
-- MAGIC gold_table   = "gold_freevisibility"
-- MAGIC 
-- MAGIC SM = dict(store="LIS Store Code", month="Month", year="Year", region="Region")
-- MAGIC UM = dict(user="Emp User ID", name="Employee Name", month="Month", year="Year")
-- MAGIC 
-- MAGIC def c(x): return F.col(f"`{x}`")
-- MAGIC def k(col): return F.upper(F.trim(F.coalesce(F.col(col).cast("string"), F.lit(""))))
-- MAGIC def to_int(x): return F.expr(f"try_cast(trim(cast(`{x}` as string)) as int)")
-- MAGIC 
-- MAGIC fv = (spark.read.table(silver_table)
-- MAGIC       .withColumn("_y", F.year("VisitDateTime"))
-- MAGIC       .withColumn("_m", F.month("VisitDateTime"))
-- MAGIC       .withColumn("_s", k("LisStoreCode"))
-- MAGIC       .withColumn("_u", k("UserName")))
-- MAGIC before = fv.count()
-- MAGIC 
-- MAGIC # ---- Store master: Region IS NOT NULL ----
-- MAGIC sm_keys = (spark.read.table(sm_table)
-- MAGIC            .filter(c(SM["region"]).isNotNull())
-- MAGIC            .select(k(SM["store"]).alias("_s"), to_int(SM["year"]).alias("_y"),
-- MAGIC                    to_int(SM["month"]).alias("_m"))
-- MAGIC            .distinct())
-- MAGIC fv = fv.join(sm_keys, ["_s", "_y", "_m"], "left_semi")
-- MAGIC after_sm = fv.count()
-- MAGIC 
-- MAGIC # ---- User master: Employee Name IS NOT NULL ----
-- MAGIC um_keys = (spark.read.table(um_table)
-- MAGIC            .filter(c(UM["name"]).isNotNull())
-- MAGIC            .select(k(UM["user"]).alias("_u"), to_int(UM["year"]).alias("_y"),
-- MAGIC                    to_int(UM["month"]).alias("_m"))
-- MAGIC            .distinct())
-- MAGIC fv = fv.join(um_keys, ["_u", "_y", "_m"], "left_semi")
-- MAGIC after_um = fv.count()
-- MAGIC 
-- MAGIC # ---- Keys ----
-- MAGIC ym = F.concat_ws("_", F.col("_y").cast("string"), F.lpad(F.col("_m").cast("string"), 2, "0"))
-- MAGIC 
-- MAGIC gold = (fv.withColumn("MonthYearStoreKey", F.concat_ws("_", ym, F.col("LisStoreCode")))
-- MAGIC           .withColumn("MonthYearUserKey",  F.concat_ws("_", ym, F.trim(F.col("UserName"))))
-- MAGIC           .drop("_y", "_m", "_s", "_u", "silver_load_ts")
-- MAGIC           .withColumn("gold_load_ts", F.current_timestamp()))
-- MAGIC 
-- MAGIC (gold.write.format("delta").mode("overwrite")
-- MAGIC      .option("overwriteSchema", "true").saveAsTable(gold_table))
-- MAGIC 
-- MAGIC print(f"Silver: {before} | after store master: {after_sm} | gold (after user master): {after_um}")
-- MAGIC display(spark.table(gold_table).limit(20))

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************


-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }
