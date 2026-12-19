CREATE VIEW gold.vw_attendanceregister AS
WITH reg AS
(
    SELECT
        [Year],
        [Month],
        YearMonthKey,
        MonthYearUserKey,
        EmpUserID,
        MAX(Region)          AS Region,
        MAX(State)           AS State,
        MAX(City)            AS City,
        MAX(SupervisorName)  AS SupervisorName,
        MAX(ASM)             AS ASM,
        MAX(SO)              AS SO,
        MAX(PositionCode)    AS PositionCode,
        MAX(EmpYomaID)       AS EmpYomaID,
        MAX(EmployeeName)    AS EmployeeName,
        MAX(Designation)     AS Designation,
        MAX(EmployeeStatus)  AS EmployeeStatus,
        MAX(WeekOff)         AS WeekOff,
        MAX(DOJ)             AS DOJ,
        MAX(LastWorkingDate) AS LastWorkingDate,

        -- Day columns 1 to 31
        MAX(CASE WHEN DayNum = 1  THEN AttendanceStatus END) AS [1],
        MAX(CASE WHEN DayNum = 2  THEN AttendanceStatus END) AS [2],
        MAX(CASE WHEN DayNum = 3  THEN AttendanceStatus END) AS [3],
        MAX(CASE WHEN DayNum = 4  THEN AttendanceStatus END) AS [4],
        MAX(CASE WHEN DayNum = 5  THEN AttendanceStatus END) AS [5],
        MAX(CASE WHEN DayNum = 6  THEN AttendanceStatus END) AS [6],
        MAX(CASE WHEN DayNum = 7  THEN AttendanceStatus END) AS [7],
        MAX(CASE WHEN DayNum = 8  THEN AttendanceStatus END) AS [8],
        MAX(CASE WHEN DayNum = 9  THEN AttendanceStatus END) AS [9],
        MAX(CASE WHEN DayNum = 10 THEN AttendanceStatus END) AS [10],
        MAX(CASE WHEN DayNum = 11 THEN AttendanceStatus END) AS [11],
        MAX(CASE WHEN DayNum = 12 THEN AttendanceStatus END) AS [12],
        MAX(CASE WHEN DayNum = 13 THEN AttendanceStatus END) AS [13],
        MAX(CASE WHEN DayNum = 14 THEN AttendanceStatus END) AS [14],
        MAX(CASE WHEN DayNum = 15 THEN AttendanceStatus END) AS [15],
        MAX(CASE WHEN DayNum = 16 THEN AttendanceStatus END) AS [16],
        MAX(CASE WHEN DayNum = 17 THEN AttendanceStatus END) AS [17],
        MAX(CASE WHEN DayNum = 18 THEN AttendanceStatus END) AS [18],
        MAX(CASE WHEN DayNum = 19 THEN AttendanceStatus END) AS [19],
        MAX(CASE WHEN DayNum = 20 THEN AttendanceStatus END) AS [20],
        MAX(CASE WHEN DayNum = 21 THEN AttendanceStatus END) AS [21],
        MAX(CASE WHEN DayNum = 22 THEN AttendanceStatus END) AS [22],
        MAX(CASE WHEN DayNum = 23 THEN AttendanceStatus END) AS [23],
        MAX(CASE WHEN DayNum = 24 THEN AttendanceStatus END) AS [24],
        MAX(CASE WHEN DayNum = 25 THEN AttendanceStatus END) AS [25],
        MAX(CASE WHEN DayNum = 26 THEN AttendanceStatus END) AS [26],
        MAX(CASE WHEN DayNum = 27 THEN AttendanceStatus END) AS [27],
        MAX(CASE WHEN DayNum = 28 THEN AttendanceStatus END) AS [28],
        MAX(CASE WHEN DayNum = 29 THEN AttendanceStatus END) AS [29],
        MAX(CASE WHEN DayNum = 30 THEN AttendanceStatus END) AS [30],
        MAX(CASE WHEN DayNum = 31 THEN AttendanceStatus END) AS [31],

        -- Status counts
        SUM(CASE WHEN AttendanceStatus = 'P'  THEN 1 ELSE 0 END) AS Present,
        SUM(CASE WHEN AttendanceStatus = 'L'  THEN 1 ELSE 0 END) AS [Leave],
        SUM(CASE WHEN AttendanceStatus = 'A'  THEN 1 ELSE 0 END) AS Absent,
        SUM(CASE WHEN AttendanceStatus = 'WO' THEN 1 ELSE 0 END) AS WeeklyOff,
        SUM(CASE WHEN AttendanceStatus = 'H'  THEN 1 ELSE 0 END) AS Holiday,
        SUM(CASE WHEN AttendanceStatus = 'V'  THEN 1 ELSE 0 END) AS VacantDays
    FROM gold.attendancedaily
    GROUP BY [Year], [Month], YearMonthKey, MonthYearUserKey, EmpUserID
)
SELECT
    reg.*,
    Present + [Leave] + Absent + VacantDays + WeeklyOff + Holiday   AS PlannedMandays,
    Present + WeeklyOff + Holiday                                   AS AchMandays,
    ROUND( (Present + WeeklyOff + Holiday) * 100.0
           / NULLIF(Present + [Leave] + Absent + VacantDays + WeeklyOff + Holiday, 0), 2)
                                                                    AS PctAchMandays
FROM reg;

GO