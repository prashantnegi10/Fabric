CREATE PROCEDURE silver.usp_load_usermaster
AS
BEGIN
    DECLARE @now   datetime2(0) = DATEADD(minute, 330, SYSUTCDATETIME());  -- India time
    DECLARE @Year  int = YEAR(@now);
    DECLARE @Month int = MONTH(@now);

    DELETE FROM silver.usermaster
    WHERE [Year] = @Year AND [Month] = @Month;

    INSERT INTO silver.usermaster
    SELECT * FROM silver.vw_usermaster
    WHERE [Year] = @Year AND [Month] = @Month;
END;

GO