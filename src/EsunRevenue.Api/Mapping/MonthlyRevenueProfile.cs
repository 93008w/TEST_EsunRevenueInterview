using AutoMapper;
using EsunRevenue.Api.Contracts;
using EsunRevenue.Api.Models;

namespace EsunRevenue.Api.Mapping;

public class MonthlyRevenueProfile : Profile
{
    public MonthlyRevenueProfile()
    {
        CreateMap<CreateMonthlyRevenueRequest, MonthlyRevenueRecord>();
        CreateMap<MonthlyRevenueRecord, MonthlyRevenueResponse>();
    }
}
