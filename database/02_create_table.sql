USE [EsunRevenueDb];
GO

IF OBJECT_ID(N'dbo.MonthlyRevenue', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[MonthlyRevenue]
    (
        [Id] BIGINT IDENTITY(1,1) NOT NULL,
        [出表日期] CHAR(7) NOT NULL,
        [資料年月] CHAR(5) NOT NULL,
        [公司代號] NVARCHAR(20) NOT NULL,
        [公司名稱] NVARCHAR(100) NOT NULL,
        [產業別] NVARCHAR(100) NOT NULL,
        [營業收入-當月營收] BIGINT NULL,
        [營業收入-上月營收] BIGINT NULL,
        [營業收入-去年當月營收] BIGINT NULL,
        [營業收入-上月比較增減(%)] DECIMAL(38,18) NULL,
        [營業收入-去年同月增減(%)] DECIMAL(38,18) NULL,
        [累計營業收入-當月累計營收] BIGINT NULL,
        [累計營業收入-去年累計營收] BIGINT NULL,
        [累計營業收入-前期比較增減(%)] DECIMAL(38,18) NULL,
        [備註] NVARCHAR(1000) NULL,
        CONSTRAINT [PK_MonthlyRevenue] PRIMARY KEY CLUSTERED ([Id] ASC),
        CONSTRAINT [UQ_MonthlyRevenue_ReportMonthCompany] UNIQUE ([出表日期], [資料年月], [公司代號])
    );
END
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE [name] = N'IX_MonthlyRevenue_CompanyCode'
      AND [object_id] = OBJECT_ID(N'dbo.MonthlyRevenue')
)
BEGIN
    CREATE NONCLUSTERED INDEX [IX_MonthlyRevenue_CompanyCode]
    ON [dbo].[MonthlyRevenue] ([公司代號])
    INCLUDE ([資料年月], [公司名稱], [產業別]);
END
GO
