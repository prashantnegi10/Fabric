CREATE VIEW silver.vw_userattendance AS
SELECT
    ISPAttendanceMasterExportId                                   AS AttendanceId,
    [Year],
    [Month],
    [Year] * 100 + [Month]                                        AS YearMonthKey,
    CAST(TRY_CONVERT(datetime2(0), [Date], 105) AS date)          AS AttendanceDate,
    DAY(CAST(TRY_CONVERT(datetime2(0), [Date], 105) AS date))     AS DayNum,
    TRIM([UserName])                                              AS UserName,
    [EmployeeId], [FullName], [Designation],
    TRIM([Region]) AS Region, TRIM([State]) AS State, TRIM([City]) AS City,
    [RSMCode], [BranchCode], [ASMCode], [SOCode], [SupervisorCode], [ISPCode],
    TRIM([PositionCode])                                          AS PositionCode,
    TRY_CAST([In-Time]  AS time(0))                               AS InTime,
    TRY_CAST([Out-Time] AS time(0))                               AS OutTime,
    TRIM([Status])                                                AS Status,
    CASE
        WHEN [Status] IN ('Present','Meeting','Training')                           THEN 'P'
        WHEN [Status] = 'Absent'                                                    THEN 'A'
        WHEN [Status] = 'Leave'                                                     THEN 'L'
        WHEN [Status] IN ('Compensatory Off','Bandh / Strike','Week Off','WeekOff') THEN 'WO'
        WHEN [Status] IN ('National Hoilday','Holiday','Regional Holiday')          THEN 'H'
        WHEN [Status] = 'Vacant'                                                    THEN 'V'
        ELSE 'A'
    END                                                           AS AttStatus,
    [LeaveType], [ApprovalStatus], [EmployeeStatus], [CoveredStatus], [MerchandisingStatus]
FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY ISPAttendanceMasterExportId
                                 ORDER BY ISPAttendanceMasterExportId) AS rn
    FROM bronze.userattendance      -- ← use your exact Bronze table name
) b
WHERE rn = 1
  AND LOWER([UserName]) NOT LIKE '%test%'
  AND LOWER([UserName]) NOT LIKE '%sup%';

GO