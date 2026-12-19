CREATE PROCEDURE gold.usp_load_attendanceregister
AS
BEGIN
    DECLARE @now   datetime2(0) = DATEADD(minute, 330, SYSUTCDATETIME());  -- India time
    DECLARE @Year  int = YEAR(@now);
    DECLARE @Month int = MONTH(@now);

    DELETE FROM gold.attendanceregister
    WHERE [Year] = @Year AND [Month] = @Month;

    INSERT INTO gold.attendanceregister
    SELECT * FROM gold.vw_attendanceregister
    WHERE [Year] = @Year AND [Month] = @Month;
END;

GO