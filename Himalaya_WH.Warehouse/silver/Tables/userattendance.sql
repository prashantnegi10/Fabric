CREATE TABLE [silver].[userattendance] (
    [AttendanceId]        BIGINT         NULL,
    [Year]                VARCHAR (8000) NULL,
    [Month]               VARCHAR (8000) NULL,
    [YearMonthKey]        INT            NULL,
    [AttendanceDate]      DATE           NULL,
    [DayNum]              INT            NULL,
    [UserName]            VARCHAR (8000) NULL,
    [EmployeeId]          VARCHAR (8000) NULL,
    [FullName]            VARCHAR (8000) NULL,
    [Designation]         VARCHAR (8000) NULL,
    [Region]              VARCHAR (8000) NULL,
    [State]               VARCHAR (8000) NULL,
    [City]                VARCHAR (8000) NULL,
    [RSMCode]             VARCHAR (8000) NULL,
    [BranchCode]          VARCHAR (8000) NULL,
    [ASMCode]             VARCHAR (8000) NULL,
    [SOCode]              VARCHAR (8000) NULL,
    [SupervisorCode]      VARCHAR (8000) NULL,
    [ISPCode]             VARCHAR (8000) NULL,
    [PositionCode]        VARCHAR (8000) NULL,
    [InTime]              TIME (0)       NULL,
    [OutTime]             TIME (0)       NULL,
    [Status]              VARCHAR (8000) NULL,
    [AttStatus]           VARCHAR (2)    NOT NULL,
    [LeaveType]           VARCHAR (8000) NULL,
    [ApprovalStatus]      VARCHAR (8000) NULL,
    [EmployeeStatus]      VARCHAR (8000) NULL,
    [CoveredStatus]       VARCHAR (8000) NULL,
    [MerchandisingStatus] VARCHAR (8000) NULL
);


GO