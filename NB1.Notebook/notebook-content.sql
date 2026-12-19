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
-- MAGIC # Replace CURRENT MONTH rows in storemaster with stemaster1
-- MAGIC # Month = 1..12, Year = 2026 etc.
-- MAGIC # ============================================================
-- MAGIC from pyspark.sql import functions as F
-- MAGIC from datetime import datetime, timedelta, timezone
-- MAGIC 
-- MAGIC # ---------- CONFIG ----------
-- MAGIC target_table  = "bronze_storemaster"   # full history
-- MAGIC staging_table = "Store_Master_T1"    # current month data
-- MAGIC month_col     = "Month"         # <-- your month column name
-- MAGIC year_col      = "Year"          # <-- your year column name
-- MAGIC 
-- MAGIC # ---------- 1. Current month (IST) ----------
-- MAGIC ist = timezone(timedelta(hours=5, minutes=30))
-- MAGIC now = datetime.now(ist)
-- MAGIC cur_month, cur_year = now.month, now.year          # e.g. 11, 2026
-- MAGIC print(f"Current month: {cur_month}/{cur_year}")
-- MAGIC 
-- MAGIC # ---------- 2. Read staging and align to target schema ----------
-- MAGIC tgt_schema = spark.read.table(target_table).schema
-- MAGIC stg = spark.read.table(staging_table)
-- MAGIC 
-- MAGIC missing = [f.name for f in tgt_schema if f.name not in stg.columns]
-- MAGIC if missing:
-- MAGIC     raise Exception(f"stemaster1 is missing columns: {missing}")
-- MAGIC 
-- MAGIC stg = stg.select([F.col(f.name).cast(f.dataType).alias(f.name) for f in tgt_schema])
-- MAGIC 
-- MAGIC # ---------- 3. Keep only current-month rows + safety check ----------
-- MAGIC stg_cur = stg.filter((F.col(month_col).cast("int") == cur_month) &
-- MAGIC                      (F.col(year_col).cast("int") == cur_year))
-- MAGIC 
-- MAGIC stg_cnt = stg_cur.count()
-- MAGIC if stg_cnt == 0:
-- MAGIC     raise Exception("No current-month rows in stemaster1 - aborting. storemaster untouched.")
-- MAGIC 
-- MAGIC condition = f"`{month_col}` = {cur_month} AND `{year_col}` = {cur_year}"
-- MAGIC old_cnt = spark.table(target_table).filter(condition).count()
-- MAGIC 
-- MAGIC # ---------- 4. Atomic delete + insert (current month only) ----------
-- MAGIC (stg_cur.write
-- MAGIC     .format("delta")
-- MAGIC     .mode("overwrite")
-- MAGIC     .option("replaceWhere", condition)
-- MAGIC     .saveAsTable(target_table))
-- MAGIC 
-- MAGIC print(f"Done. {cur_month}/{cur_year}: before={old_cnt} rows, after={stg_cnt} rows. Older months untouched.")
-- MAGIC 
-- MAGIC # ---------- 5. Verify ----------
-- MAGIC display(spark.sql(f"""
-- MAGIC     SELECT `{year_col}`, `{month_col}`, COUNT(*) AS rows
-- MAGIC     FROM {target_table}
-- MAGIC     GROUP BY `{year_col}`, `{month_col}`
-- MAGIC     ORDER BY `{year_col}` DESC, `{month_col}` DESC
-- MAGIC """))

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
