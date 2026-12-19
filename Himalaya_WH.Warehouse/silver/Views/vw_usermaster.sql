CREATE VIEW silver.vw_usermaster AS
SELECT
    [Year],
    [Month],
    [Year] * 100 + [Month]              AS YearMonthKey,
    TRIM([Emp User ID])                 AS EmpUserID,
    TRIM([Emp Yoma ID])                 AS EmpYomaID,
    TRIM([Employee Name])               AS EmployeeName,
    TRIM([Position Code])               AS PositionCode,
    TRIM([Designation])                 AS Designation,
    TRIM([Employee Status])             AS EmployeeStatus,
    TRIM([Region])                      AS Region,
    TRIM([State])                       AS State,
    TRIM([City])                        AS City,
    TRIM([Supervisor Name])             AS SupervisorName,
    TRIM([ASM])                         AS ASM,
    TRIM([SO])                          AS SO,
    [Week Off]                          AS WeekOff,
    [DOJ]                               AS DOJ_Text,
    [DOR]                               AS DOR_Text,
    TRY_CONVERT(date, [DOJ], 105)       AS DOJ_Date,
    TRY_CONVERT(date, [DOR], 105)       AS DOR_Date
FROM bronze.usermaster;      -- ← use your exact Bronze table name

GO