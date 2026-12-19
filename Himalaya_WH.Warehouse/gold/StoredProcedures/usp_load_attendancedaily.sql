CREATE PROCEDURE gold.usp_load_attendancedaily
AS
BEGIN
    DECLARE @now   datetime2(0) = DATEADD(minute, 330, SYSUTCDATETIME());  -- India time
    DECLARE @Year  int = YEAR(@now);
    DECLARE @Month int = MONTH(@now);

    DELETE FROM gold.attendancedaily
    WHERE [Year] = @Year AND [Month] = @Month;

    INSERT INTO gold.attendancedaily
    SELECT * FROM gold.vw_attendancedaily
    WHERE [Year] = @Year AND [Month] = @Month;
END;

GO