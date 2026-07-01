USE [EsunRevenueDb];
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_MonthlyRevenue_Insert]
    @ReportDate CHAR(7),
    @DataMonth CHAR(5),
    @CompanyCode NVARCHAR(20),
    @CompanyName NVARCHAR(100),
    @Industry NVARCHAR(100),
    @CurrentMonthRevenue BIGINT = NULL,
    @PreviousMonthRevenue BIGINT = NULL,
    @PreviousYearMonthRevenue BIGINT = NULL,
    @MoMChangePercent DECIMAL(38,18) = NULL,
    @YoYChangePercent DECIMAL(38,18) = NULL,
    @CurrentMonthCumulativeRevenue BIGINT = NULL,
    @PreviousYearCumulativeRevenue BIGINT = NULL,
    @CumulativeChangePercent DECIMAL(38,18) = NULL,
    @Remark NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[MonthlyRevenue]
    (
        [出表日期],
        [資料年月],
        [公司代號],
        [公司名稱],
        [產業別],
        [營業收入-當月營收],
        [營業收入-上月營收],
        [營業收入-去年當月營收],
        [營業收入-上月比較增減(%)],
        [營業收入-去年同月增減(%)],
        [累計營業收入-當月累計營收],
        [累計營業收入-去年累計營收],
        [累計營業收入-前期比較增減(%)],
        [備註]
    )
    VALUES
    (
        @ReportDate,
        @DataMonth,
        @CompanyCode,
        @CompanyName,
        @Industry,
        @CurrentMonthRevenue,
        @PreviousMonthRevenue,
        @PreviousYearMonthRevenue,
        @MoMChangePercent,
        @YoYChangePercent,
        @CurrentMonthCumulativeRevenue,
        @PreviousYearCumulativeRevenue,
        @CumulativeChangePercent,
        NULLIF(@Remark, N'')
    );

    SELECT CAST(SCOPE_IDENTITY() AS BIGINT) AS [Id];
END
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_MonthlyRevenue_Select]
    @CompanyCode NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        [Id],
        [出表日期],
        [資料年月],
        [公司代號],
        [公司名稱],
        [產業別],
        [營業收入-當月營收],
        [營業收入-上月營收],
        [營業收入-去年當月營收],
        [營業收入-上月比較增減(%)],
        [營業收入-去年同月增減(%)],
        [累計營業收入-當月累計營收],
        [累計營業收入-去年累計營收],
        [累計營業收入-前期比較增減(%)],
        [備註]
    FROM [dbo].[MonthlyRevenue]
    WHERE NULLIF(@CompanyCode, N'') IS NULL
       OR [公司代號] = @CompanyCode
    ORDER BY [公司代號], [資料年月] DESC, [出表日期] DESC;
END
GO
