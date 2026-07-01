namespace EsunRevenue.Api.Contracts;

public class MonthlyRevenueResponse
{
    public long Id { get; set; }
    public string ReportDate { get; set; } = string.Empty;
    public string DataMonth { get; set; } = string.Empty;
    public string CompanyCode { get; set; } = string.Empty;
    public string CompanyName { get; set; } = string.Empty;
    public string Industry { get; set; } = string.Empty;
    public long? CurrentMonthRevenue { get; set; }
    public long? PreviousMonthRevenue { get; set; }
    public long? PreviousYearMonthRevenue { get; set; }
    public decimal? MoMChangePercent { get; set; }
    public decimal? YoYChangePercent { get; set; }
    public long? CurrentMonthCumulativeRevenue { get; set; }
    public long? PreviousYearCumulativeRevenue { get; set; }
    public decimal? CumulativeChangePercent { get; set; }
    public string? Remark { get; set; }
}
