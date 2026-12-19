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
-- MAGIC # Replace CURRENT MONTH rows in pjp with pjp_stagging
-- MAGIC # Based on Visit Date column
-- MAGIC # ============================================================
-- MAGIC from pyspark.sql import functions as F
-- MAGIC from datetime import datetime, timedelta, timezone
-- MAGIC 
-- MAGIC # ---------- CONFIG ----------
-- MAGIC target_table  = "pjp"            # full history
-- MAGIC staging_table = "pjp_stagging"   # current month data
-- MAGIC date_col      = "Visit Date"     # <-- exact column name as in lakehouse (e.g. "Visit_Date" / "VisitDate")
-- MAGIC 
-- MAGIC # ---------- 1. Current month range (IST) ----------
-- MAGIC now = datetime.now(timezone(timedelta(hours=5, minutes=30)))
-- MAGIC month_start = now.date().replace(day=1)                              # e.g. 2026-11-01
-- MAGIC next_month  = (month_start + timedelta(days=32)).replace(day=1)      # e.g. 2026-12-01
-- MAGIC print(f"Replacing visit dates from {month_start} to {next_month - timedelta(days=1)}")
-- MAGIC 
-- MAGIC # ---------- 2. Read staging and align to target schema ----------
-- MAGIC tgt_schema = spark.read.table(target_table).schema
-- MAGIC stg = spark.read.table(staging_table)
-- MAGIC 
-- MAGIC missing = [f.name for f in tgt_schema if f.name not in stg.columns]
-- MAGIC if missing:
-- MAGIC     raise Exception(f"pjp_stagging is missing columns: {missing}")
-- MAGIC 
-- MAGIC stg = stg.select([F.col(f"`{f.name}`").cast(f.dataType).alias(f.name) for f in tgt_schema])
-- MAGIC 
-- MAGIC # ---------- 3. Keep only current-month rows + safety check ----------
-- MAGIC stg_cur = stg.filter((F.to_date(F.col(f"`{date_col}`")) >= F.lit(month_start)) &
-- MAGIC                      (F.to_date(F.col(f"`{date_col}`")) <  F.lit(next_month)))
-- MAGIC 
-- MAGIC stg_cnt = stg_cur.count()
-- MAGIC if stg_cnt == 0:
-- MAGIC     raise Exception("No current-month rows in pjp_stagging - aborting. pjp untouched.")
-- MAGIC 
-- MAGIC condition = f"`{date_col}` >= '{month_start}' AND `{date_col}` < '{next_month}'"
-- MAGIC old_cnt = spark.table(target_table).filter(condition).count()
-- MAGIC 
-- MAGIC # ---------- 4. Atomic delete + insert (current month only) ----------
-- MAGIC (stg_cur.write
-- MAGIC     .format("delta")
-- MAGIC     .mode("overwrite")
-- MAGIC     .option("replaceWhere", condition)
-- MAGIC     .saveAsTable(target_table))
-- MAGIC 
-- MAGIC print(f"Done. {month_start:%b %Y}: before={old_cnt} rows, after={stg_cnt} rows. Older months untouched.")
-- MAGIC 
-- MAGIC # ---------- 5. Verify ----------
-- MAGIC display(spark.sql(f"""
-- MAGIC     SELECT date_format(`{date_col}`, 'yyyy-MM') AS visit_month, COUNT(*) AS rows
-- MAGIC     FROM {target_table}
-- MAGIC     GROUP BY 1 ORDER BY 1 DESC
-- MAGIC """))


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
