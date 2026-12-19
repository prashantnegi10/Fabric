CREATE TABLE [gold].[attendancedaily] (
    [Year]             VARCHAR (8000) NULL,
    [Month]            VARCHAR (8000) NULL,
    [YearMonthKey]     INT            NULL,
    [Date]             DATE           NULL,
    [DayNum]           INT            NOT NULL,
    [MonthYearUserKey] VARCHAR (8000) NOT NULL,
    [Region]           VARCHAR (8000) NULL,
    [State]            VARCHAR (8000) NULL,
    [City]             VARCHAR (8000) NULL,
    [SupervisorName]   VARCHAR (8000) NULL,
    [ASM]              VARCHAR (8000) NULL,
    [SO]               VARCHAR (8000) NULL,
    [PositionCode]     VARCHAR (8000) NULL,
    [EmpYomaID]        VARCHAR (8000) NULL,
    [EmpUserID]        VARCHAR (8000) NULL,
    [EmployeeName]     VARCHAR (8000) NULL,
    [Designation]      VARCHAR (8000) NULL,
    [EmployeeStatus]   VARCHAR (8000) NULL,
    [WeekOff]          VARCHAR (8000) NULL,
    [DOJ]              DATE           NULL,
    [LastWorkingDate]  DATE           NULL,
    [AttendanceStatus] VARCHAR (2)    NULL
);


GO