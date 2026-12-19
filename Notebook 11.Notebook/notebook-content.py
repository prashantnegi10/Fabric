# Fabric notebook source

# METADATA ********************

# META {
# META   "kernel_info": {
# META     "name": "synapse_pyspark"
# META   },
# META   "dependencies": {
# META     "lakehouse": {
# META       "default_lakehouse": "941eb963-bc77-4afd-a30e-0f20ee4f91e8",
# META       "default_lakehouse_name": "Himalaya_LH",
# META       "default_lakehouse_workspace_id": "c526fa68-b203-435f-af77-ee5ab1646ef9",
# META       "known_lakehouses": [
# META         {
# META           "id": "941eb963-bc77-4afd-a30e-0f20ee4f91e8"
# META         }
# META       ]
# META     }
# META   }
# META }

# CELL ********************

# MAGIC %%pyspark
# MAGIC # ============================================================
# MAGIC # GOLD: Monthly attendance register (Day 1..31) + summary
# MAGIC # + MonthYearUserKey
# MAGIC # ============================================================
# MAGIC from pyspark.sql import functions as F
# MAGIC from pyspark.sql.window import Window
# MAGIC 
# MAGIC # ---------- CONFIG ----------
# MAGIC src_table  = "slv_userattendance"
# MAGIC gold_table = "gold_userattendance"
# MAGIC date_col   = "VisitDate"
# MAGIC status_col = "Status"
# MAGIC user_col   = "UserName"
# MAGIC 
# MAGIC # Columns to keep per user (first non-null value in the month)
# MAGIC ATTR_COLS = ["EmployeeId", "FullName", "Designation", "Region", "State", "City",
# MAGIC              "RSMCode", "BranchCode", "ASMCode", "SOCode", "SupervisorCode", "ISPCode"]
# MAGIC 
# MAGIC # Status text -> code   (keys in UPPER CASE, add any extra values you see)
# MAGIC STATUS_MAP = {
# MAGIC     "P": "P",  "PRESENT": "P",
# MAGIC     "A": "A",  "ABSENT": "A",
# MAGIC     "L": "L",  "LEAVE": "L",
# MAGIC     "WO": "WO", "WEEK OFF": "WO", "WEEKOFF": "WO", "WEEKLY OFF": "WO",
# MAGIC     "H": "H",  "HOLIDAY": "H",
# MAGIC     "CO": "CO", "COMP OFF": "CO", "COMPOFF": "CO", "COMP-OFF": "CO",
# MAGIC     "S": "S",  "STRIKE": "S",
# MAGIC     "M": "M",  "MEETING": "M",
# MAGIC     "V": "V",  "VACANT": "V", "VACANT DAY": "V",
# MAGIC }
# MAGIC 
# MAGIC # If a user has more than one status on the same day, the first one in this list wins
# MAGIC PRIORITY = ["P", "CO", "M", "S", "H", "WO", "L", "A", "V"]
# MAGIC 
# MAGIC def c(x): return F.col(f"`{x}`")
# MAGIC 
# MAGIC # ---------- 1. Parse date (text or timestamp) ----------
# MAGIC fmts = ["dd-MM-yyyy HH:mm:ss", "dd-MM-yyyy", "dd/MM/yyyy HH:mm:ss", "dd/MM/yyyy",
# MAGIC         "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd"]
# MAGIC s = f"trim(cast(`{date_col}` as string))"
# MAGIC date_expr = F.expr("to_date(coalesce(" + ", ".join(
# MAGIC     [f"try_to_timestamp({s}, '{f}')" for f in fmts] + [f"try_to_timestamp({s})"]) + "))")
# MAGIC 
# MAGIC # ---------- 2. Map status -> code, priority ----------
# MAGIC smap = F.create_map(*[x for k, v in STATUS_MAP.items() for x in (F.lit(k), F.lit(v))])
# MAGIC pmap = F.create_map(*[x for i, k in enumerate(PRIORITY) for x in (F.lit(k), F.lit(i))])
# MAGIC 
# MAGIC df = (spark.read.table(src_table)
# MAGIC       .withColumn("_d", date_expr)
# MAGIC       .filter(F.col("_d").isNotNull())
# MAGIC       .withColumn("Year",  F.year("_d"))
# MAGIC       .withColumn("Month", F.month("_d"))
# MAGIC       .withColumn("Day",   F.dayofmonth("_d"))
# MAGIC       .withColumn("_u",    F.trim(c(user_col)))
# MAGIC       .withColumn("_raw",  F.upper(F.trim(c(status_col))))
# MAGIC       .withColumn("Code",  F.coalesce(smap[F.col("_raw")], F.col("_raw")))   # unknown -> keep text
# MAGIC       .withColumn("_prio", F.coalesce(pmap[F.col("Code")], F.lit(99))))
# MAGIC 
# MAGIC # Unknown status values (not in STATUS_MAP) - check these
# MAGIC unknown = df.filter(smap[F.col("_raw")].isNull()).groupBy("_raw").count()
# MAGIC if unknown.count() > 0:
# MAGIC     print("⚠ Status values not in STATUS_MAP (kept as-is, not counted):")
# MAGIC     display(unknown)
# MAGIC 
# MAGIC # ---------- 3. One status per user per day ----------
# MAGIC w = Window.partitionBy("Year", "Month", "_u", "Day").orderBy("_prio")
# MAGIC daily = df.withColumn("_rn", F.row_number().over(w)).filter("_rn = 1")
# MAGIC 
# MAGIC # ---------- 4. User attributes per month ----------
# MAGIC attrs = (df.groupBy("Year", "Month", "_u")
# MAGIC            .agg(*[F.first(c(a), ignorenulls=True).alias(a) for a in ATTR_COLS if a in df.columns]))
# MAGIC 
# MAGIC # ---------- 5. Pivot days 1..31 ----------
# MAGIC days = [str(d) for d in range(1, 32)]
# MAGIC pivot = (daily.withColumn("Day", F.col("Day").cast("string"))
# MAGIC               .groupBy("Year", "Month", "_u")
# MAGIC               .pivot("Day", days)
# MAGIC               .agg(F.first("Code")))
# MAGIC 
# MAGIC # ---------- 6. Counts ----------
# MAGIC def count_code(code):
# MAGIC     return sum(F.when(F.col(f"`{d}`") == code, 1).otherwise(0) for d in days)
# MAGIC 
# MAGIC counts = {
# MAGIC     "Present": "P", "Absent": "A", "Leave": "L", "Week_Off": "WO", "Holiday": "H",
# MAGIC     "Comp_Off": "CO", "Strike": "S", "Meeting": "M", "Vacant_Day": "V",
# MAGIC }
# MAGIC for name, code in counts.items():
# MAGIC     pivot = pivot.withColumn(name, count_code(code))
# MAGIC 
# MAGIC pivot = (pivot
# MAGIC     .withColumn("Planned_Mandays",
# MAGIC         F.col("Present") + F.col("Absent") + F.col("Leave") + F.col("Week_Off") +
# MAGIC         F.col("Holiday") + F.col("Comp_Off") + F.col("Strike") + F.col("Meeting") +
# MAGIC         F.col("Vacant_Day"))
# MAGIC     .withColumn("Ach_Mandays",
# MAGIC         F.col("Present") + F.col("Week_Off") + F.col("Holiday") +
# MAGIC         F.col("Comp_Off") + F.col("Strike") + F.col("Meeting"))
# MAGIC     .withColumn("Ach_Mandays_Pct",
# MAGIC         F.when(F.col("Planned_Mandays") > 0,
# MAGIC                F.round(F.col("Ach_Mandays") * 100.0 / F.col("Planned_Mandays"), 2))))
# MAGIC 
# MAGIC # ---------- 7. Final table + MonthYearUserKey ----------
# MAGIC gold = (pivot.join(attrs, ["Year", "Month", "_u"], "left")
# MAGIC              .withColumnRenamed("_u", user_col))
# MAGIC 
# MAGIC # 2026_07_userid
# MAGIC gold = gold.withColumn(
# MAGIC     "MonthYearUserKey",
# MAGIC     F.concat_ws("_",
# MAGIC                 F.col("Year").cast("string"),
# MAGIC                 F.lpad(F.col("Month").cast("string"), 2, "0"),
# MAGIC                 F.col(user_col)))
# MAGIC 
# MAGIC attr_present = [a for a in ATTR_COLS if a in gold.columns]
# MAGIC gold = gold.select("Year", "Month", user_col, "MonthYearUserKey", *attr_present,
# MAGIC                    *[F.col(f"`{d}`") for d in days],
# MAGIC                    *counts.keys(), "Planned_Mandays", "Ach_Mandays", "Ach_Mandays_Pct") \
# MAGIC            .withColumn("gold_load_ts", F.current_timestamp())
# MAGIC 
# MAGIC (gold.write.format("delta").mode("overwrite")
# MAGIC      .option("overwriteSchema", "true").saveAsTable(gold_table))
# MAGIC 
# MAGIC print(f"Gold rows: {spark.table(gold_table).count()}")
# MAGIC display(spark.table(gold_table)
# MAGIC         .select("Year", "Month", user_col, "MonthYearUserKey", "Present", "Ach_Mandays_Pct")
# MAGIC         .orderBy(F.desc("Year"), F.desc("Month"), user_col).limit(20))

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************


# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
