CREATE PROCEDURE silver.usp_load_userattendance
AS
BEGIN
    DECLARE @now   datetime2(0) = DATEADD(minute, 330, SYSUTCDATETIME());  -- India time
    DECLARE @Year  int = YEAR(@now);
    DECLARE @Month int = MONTH(@now);

    DELETE FROM silver.userattendance
    WHERE [Year] = @Year AND [Month] = @Month;

    INSERT INTO silver.userattendance
    SELECT * FROM silver.vw_userattendance
    WHERE [Year] = @Year AND [Month] = @Month;
END;

GO