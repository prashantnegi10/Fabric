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
-- MAGIC # BRONZE: replace D-7..D-1 in PaidAppInput and Paid_Audit
-- MAGIC # ============================================================
-- MAGIC from pyspark.sql import functions as F
-- MAGIC from datetime import datetime, timedelta, timezone
-- MAGIC 
-- MAGIC # ---------- CONFIG ----------
-- MAGIC JOBS = [
-- MAGIC     # (main table,     staging table,           date column in lakehouse)
-- MAGIC     ("Paid_AppInput",   "Paid_AppInput_Staging",  "SubmittedDate&Time"),
-- MAGIC     ("Paid_Audit",     "Paid_Audit_Staging",    "SubmittedDate&Time"),
-- MAGIC ]
-- MAGIC days_back = 7
-- MAGIC 
-- MAGIC today      = datetime.now(timezone(timedelta(hours=5, minutes=30))).date()
-- MAGIC start_date = today - timedelta(days=days_back)
-- MAGIC end_date   = today                                   # exclusive -> up to yesterday
-- MAGIC print(f"Window: {start_date} to {end_date - timedelta(days=1)}\n")
-- MAGIC 
-- MAGIC fmts = ["yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd",
-- MAGIC         "dd-MM-yyyy HH:mm:ss", "dd-MM-yyyy", "dd/MM/yyyy HH:mm:ss", "dd/MM/yyyy"]
-- MAGIC def date_sql_for(col):
-- MAGIC     s = f"trim(cast(`{col}` as string))"
-- MAGIC     return "to_date(coalesce(" + ", ".join(
-- MAGIC         [f"try_to_timestamp({s}, '{f}')" for f in fmts] + [f"try_to_timestamp({s})"]) + "))"
-- MAGIC 
-- MAGIC def replace_window(tgt, stg_name, date_col):
-- MAGIC     date_sql = date_sql_for(date_col)
-- MAGIC     d = F.expr(date_sql)
-- MAGIC     tgt_schema = spark.read.table(tgt).schema
-- MAGIC     stg = spark.read.table(stg_name)
-- MAGIC     missing = [f.name for f in tgt_schema if f.name not in stg.columns]
-- MAGIC     if missing:
-- MAGIC         raise Exception(f"{stg_name} is missing columns: {missing}")
-- MAGIC     stg = stg.select([F.col(f"`{f.name}`").cast(f.dataType).alias(f.name) for f in tgt_schema])
-- MAGIC 
-- MAGIC     win = stg.filter((d >= F.lit(start_date)) & (d < F.lit(end_date)))
-- MAGIC     cnt = win.count()
-- MAGIC     if cnt == 0:
-- MAGIC         raise Exception(f"{stg_name}: no rows in window - {tgt} untouched.")
-- MAGIC 
-- MAGIC     cond = f"{date_sql} >= '{start_date}' AND {date_sql} < '{end_date}'"
-- MAGIC     old = spark.table(tgt).filter(cond).count()
-- MAGIC     (win.write.format("delta").mode("overwrite")
-- MAGIC         .option("replaceWhere", cond).saveAsTable(tgt))
-- MAGIC     print(f"✔ {tgt}: before={old}, after={cnt}")
-- MAGIC 
-- MAGIC errors = []
-- MAGIC for tgt, stg_name, dcol in JOBS:
-- MAGIC     try:
-- MAGIC         replace_window(tgt, stg_name, dcol)
-- MAGIC     except Exception as e:
-- MAGIC         print(f"✘ {tgt}: {e}")
-- MAGIC         errors.append(f"{tgt}: {e}")
-- MAGIC if errors:
-- MAGIC     raise Exception("\n".join(errors))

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
