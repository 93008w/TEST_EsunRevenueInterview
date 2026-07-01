using EsunRevenue.Api.Models;

namespace EsunRevenue.Api.Data;

public interface IMonthlyRevenueRepository
{
    Task<IReadOnlyList<MonthlyRevenueRecord>> GetAsync(string? companyCode, CancellationToken cancellationToken);
    Task<long> InsertAsync(MonthlyRevenueRecord record, CancellationToken cancellationToken);
}
