using EsunRevenue.Api.Models;
using Microsoft.Data.SqlClient;
using System.Data;

namespace EsunRevenue.Api.Data;

public class MonthlyRevenueRepository : IMonthlyRevenueRepository
{
    private readonly string _connectionString;

    public MonthlyRevenueRepository(IConfiguration configuration)
    {
        _connectionString = configuration.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("Connection string 'DefaultConnection' is missing.");
    }

    public async Task<IReadOnlyList<MonthlyRevenueRecord>> GetAsync(string? companyCode, CancellationToken cancellationToken)
    {
        var records = new List<MonthlyRevenueRecord>();

        await using var connection = new SqlConnection(_connectionString);
        await using var command = new SqlCommand("dbo.usp_MonthlyRevenue_Select", connection)
        {
            CommandType = CommandType.StoredProcedure
        };

        command.Parameters.Add("@CompanyCode", SqlDbType.NVarChar, 20).Value = DbValue(companyCode);

        await connection.OpenAsync(cancellationToken);
        await using var reader = await command.ExecuteReaderAsync(cancellationToken);

        while (await reader.ReadAsync(cancellationToken))
        {
            records.Add(MapRecord(reader));
        }

        return records;
    }

    public async Task<long> InsertAsync(MonthlyRevenueRecord record, CancellationToken cancellationToken)
    {
        await using var connection = new SqlConnection(_connectionString);
        await using var command = new SqlCommand("dbo.usp_MonthlyRevenue_Insert", connection)
        {
            CommandType = CommandType.StoredProcedure
        };

        command.Parameters.Add("@ReportDate", SqlDbType.Char, 7).Value = record.ReportDate;
        command.Parameters.Add("@DataMonth", SqlDbType.Char, 5).Value = record.DataMonth;
        command.Parameters.Add("@CompanyCode", SqlDbType.NVarChar, 20).Value = record.CompanyCode;
        command.Parameters.Add("@CompanyName", SqlDbType.NVarChar, 100).Value = record.CompanyName;
        command.Parameters.Add("@Industry", SqlDbType.NVarChar, 100).Value = record.Industry;
        command.Parameters.Add("@CurrentMonthRevenue", SqlDbType.BigInt).Value = DbValue(record.CurrentMonthRevenue);
        command.Parameters.Add("@PreviousMonthRevenue", SqlDbType.BigInt).Value = DbValue(record.PreviousMonthRevenue);
        command.Parameters.Add("@PreviousYearMonthRevenue", SqlDbType.BigInt).Value = DbValue(record.PreviousYearMonthRevenue);
        AddDecimal(command, "@MoMChangePercent", record.MoMChangePercent);
        AddDecimal(command, "@YoYChangePercent", record.YoYChangePercent);
        command.Parameters.Add("@CurrentMonthCumulativeRevenue", SqlDbType.BigInt).Value = DbValue(record.CurrentMonthCumulativeRevenue);
        command.Parameters.Add("@PreviousYearCumulativeRevenue", SqlDbType.BigInt).Value = DbValue(record.PreviousYearCumulativeRevenue);
        AddDecimal(command, "@CumulativeChangePercent", record.CumulativeChangePercent);
        command.Parameters.Add("@Remark", SqlDbType.NVarChar, 1000).Value = DbValue(record.Remark);

        await connection.OpenAsync(cancellationToken);
        var result = await command.ExecuteScalarAsync(cancellationToken);
        return Convert.ToInt64(result);
    }

    private static object DbValue<T>(T? value)
    {
        return value is null ? DBNull.Value : value;
    }

    private static void AddDecimal(SqlCommand command, string name, decimal? value)
    {
        var parameter = command.Parameters.Add(name, SqlDbType.Decimal);
        parameter.Precision = 38;
        parameter.Scale = 18;
        parameter.Value = DbValue(value);
    }

    private static MonthlyRevenueRecord MapRecord(SqlDataReader reader)
    {
        return new MonthlyRevenueRecord
        {
            Id = reader.GetInt64(reader.GetOrdinal("Id")),
            ReportDate = reader.GetString(reader.GetOrdinal("出表日期")).Trim(),
            DataMonth = reader.GetString(reader.GetOrdinal("資料年月")).Trim(),
            CompanyCode = reader.GetString(reader.GetOrdinal("公司代號")),
            CompanyName = reader.GetString(reader.GetOrdinal("公司名稱")),
            Industry = reader.GetString(reader.GetOrdinal("產業別")),
            CurrentMonthRevenue = GetNullable<long>(reader, "營業收入-當月營收"),
            PreviousMonthRevenue = GetNullable<long>(reader, "營業收入-上月營收"),
            PreviousYearMonthRevenue = GetNullable<long>(reader, "營業收入-去年當月營收"),
            MoMChangePercent = GetNullable<decimal>(reader, "營業收入-上月比較增減(%)"),
            YoYChangePercent = GetNullable<decimal>(reader, "營業收入-去年同月增減(%)"),
            CurrentMonthCumulativeRevenue = GetNullable<long>(reader, "累計營業收入-當月累計營收"),
            PreviousYearCumulativeRevenue = GetNullable<long>(reader, "累計營業收入-去年累計營收"),
            CumulativeChangePercent = GetNullable<decimal>(reader, "累計營業收入-前期比較增減(%)"),
            Remark = GetNullable<string>(reader, "備註")
        };
    }

    private static T? GetNullable<T>(SqlDataReader reader, string name)
    {
        var ordinal = reader.GetOrdinal(name);
        return reader.IsDBNull(ordinal) ? default : reader.GetFieldValue<T>(ordinal);
    }
}
