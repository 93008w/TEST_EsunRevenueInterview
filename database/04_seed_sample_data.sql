USE [EsunRevenueDb];
GO

IF NOT EXISTS (SELECT 1 FROM [dbo].[MonthlyRevenue])
BEGIN
    EXEC [dbo].[usp_MonthlyRevenue_Insert]
        @ReportDate = '1150617',
        @DataMonth = '11505',
        @CompanyCode = N'1101',
        @CompanyName = N'台泥',
        @Industry = N'水泥工業',
        @CurrentMonthRevenue = 12612013,
        @PreviousMonthRevenue = 12213195,
        @PreviousYearMonthRevenue = 12619495,
        @MoMChangePercent = 3.265468208769286,
        @YoYChangePercent = -0.059289218784111405,
        @CurrentMonthCumulativeRevenue = 58084626,
        @PreviousYearCumulativeRevenue = 60273039,
        @CumulativeChangePercent = -3.63083235275394,
        @Remark = N'-';

    EXEC [dbo].[usp_MonthlyRevenue_Insert]
        @ReportDate = '1150617',
        @DataMonth = '11505',
        @CompanyCode = N'2330',
        @CompanyName = N'台積電',
        @Industry = N'半導體業',
        @CurrentMonthRevenue = 416975163,
        @PreviousMonthRevenue = 410725118,
        @PreviousYearMonthRevenue = 320515951,
        @MoMChangePercent = 1.5217099529812539,
        @YoYChangePercent = 30.09498020271696,
        @CurrentMonthCumulativeRevenue = 1961803721,
        @PreviousYearCumulativeRevenue = 1509336555,
        @CumulativeChangePercent = 29.977884289697073,
        @Remark = N'-';

    EXEC [dbo].[usp_MonthlyRevenue_Insert]
        @ReportDate = '1150617',
        @DataMonth = '11505',
        @CompanyCode = N'2317',
        @CompanyName = N'鴻海',
        @Industry = N'其他電子業',
        @CurrentMonthRevenue = 859409333,
        @PreviousMonthRevenue = 832097956,
        @PreviousYearMonthRevenue = 615744933,
        @MoMChangePercent = 3.2822309925251156,
        @YoYChangePercent = 39.572294783301125,
        @CurrentMonthCumulativeRevenue = 3821097773,
        @PreviousYearCumulativeRevenue = 2899283743,
        @CumulativeChangePercent = 31.79454347045604,
        @Remark = N'-';
END
GO
