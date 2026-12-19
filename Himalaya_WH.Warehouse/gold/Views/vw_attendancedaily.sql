CREATE VIEW gold.vw_attendancedaily AS
WITH um AS
(
    SELECT
        u.*,
        UPPER(u.EmpUserID)                                   AS UserKey,
        DATEFROMPARTS(u.[Year], u.[Month], 1)                AS MonthStart,
        DAY(EOMONTH(DATEFROMPARTS(u.[Year], u.[Month], 1)))  AS DaysInMonth,
        LEAD(u.DOJ_Date) OVER (PARTITION BY UPPER(u.PositionCode)
                               ORDER BY u.DOJ_Date)          AS NextEmpDOJ,
        CASE WHEN LAG(u.DOJ_Date) OVER (PARTITION BY UPPER(u.PositionCode)
                                        ORDER BY u.DOJ_Date) IS NULL
             THEN 0 ELSE 1 END                               AS PrevEmpExists
    FROM silver.usermaster u
),
att AS
(
    SELECT UPPER(UserName) AS UserKey, [Year], [Month], DayNum,
           MAX(AttStatus)  AS AttStatus
    FROM silver.userattendance
    WHERE DayNum IS NOT NULL
    GROUP BY UPPER(UserName), [Year], [Month], DayNum
),
days AS
(
    SELECT v AS DayNum
    FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),
                 (11),(12),(13),(14),(15),(16),(17),(18),(19),(20),
                 (21),(22),(23),(24),(25),(26),(27),(28),(29),(30),(31)) d(v)
),
calc AS
(
    SELECT
        um.*,
        d.DayNum,
        CASE
            -- Day doesn't exist in this month
            WHEN d.DayNum > um.DaysInMonth THEN NULL
            -- Before DOJ (DOJ in this month)
            WHEN MONTH(um.DOJ_Date) = um.[Month] AND YEAR(um.DOJ_Date) = um.[Year]
             AND d.DayNum < DAY(um.DOJ_Date)
            THEN CASE WHEN um.PrevEmpExists = 0 THEN 'V' ELSE NULL END
            -- After DOR (DOR in this month)
            WHEN um.DOR_Date IS NOT NULL
             AND MONTH(um.DOR_Date) = um.[Month] AND YEAR(um.DOR_Date) = um.[Year]
             AND d.DayNum > DAY(um.DOR_Date)
            THEN CASE WHEN um.NextEmpDOJ IS NULL
                        OR MONTH(um.NextEmpDOJ) <> um.[Month]
                        OR YEAR(um.NextEmpDOJ)  <> um.[Year]
                        OR DAY(um.NextEmpDOJ)   >  d.DayNum
                      THEN 'V' ELSE NULL END
            -- Left in a prior month, next employee joined on/before this day
            WHEN um.DOR_Date IS NOT NULL
             AND um.DOR_Date < um.MonthStart
             AND um.NextEmpDOJ IS NOT NULL
             AND MONTH(um.NextEmpDOJ) = um.[Month] AND YEAR(um.NextEmpDOJ) = um.[Year]
             AND DAY(um.NextEmpDOJ) <= d.DayNum
            THEN NULL
            ELSE ISNULL(a.AttStatus, 'A')
        END AS AttendanceStatus
    FROM um
    CROSS JOIN days d
    LEFT JOIN att a
           ON a.UserKey  = um.UserKey
          AND a.[Year]   = um.[Year]
          AND a.[Month]  = um.[Month]
          AND a.DayNum   = d.DayNum
)
SELECT
    [Year],
    [Month],
    YearMonthKey,
    CASE WHEN DayNum <= DaysInMonth
         THEN DATEFROMPARTS([Year], [Month], DayNum) END          AS [Date],
    DayNum,
    CONCAT([Year], '_', RIGHT('00' + CAST([Month] AS varchar(2)), 2), '_', EmpUserID)
                                                                  AS MonthYearUserKey,
    Region, State, City, SupervisorName, ASM, SO,
    PositionCode, EmpYomaID, EmpUserID, EmployeeName, Designation, EmployeeStatus,
    WeekOff,
    DOJ_Date                                                      AS DOJ,
    DOR_Date                                                      AS LastWorkingDate,
    AttendanceStatus
FROM calc
WHERE AttendanceStatus IS NOT NULL;

GO