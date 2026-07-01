using AutoMapper;
using EsunRevenue.Api.Contracts;
using EsunRevenue.Api.Data;
using MediatR;

namespace EsunRevenue.Api.Features.MonthlyRevenues;

public record GetMonthlyRevenuesQuery(string? CompanyCode) : IRequest<IReadOnlyList<MonthlyRevenueResponse>>;

public class GetMonthlyRevenuesQueryHandler : IRequestHandler<GetMonthlyRevenuesQuery, IReadOnlyList<MonthlyRevenueResponse>>
{
    private readonly IMonthlyRevenueRepository _repository;
    private readonly IMapper _mapper;

    public GetMonthlyRevenuesQueryHandler(IMonthlyRevenueRepository repository, IMapper mapper)
    {
        _repository = repository;
        _mapper = mapper;
    }

    public async Task<IReadOnlyList<MonthlyRevenueResponse>> Handle(GetMonthlyRevenuesQuery query, CancellationToken cancellationToken)
    {
        var records = await _repository.GetAsync(query.CompanyCode, cancellationToken);
        return _mapper.Map<IReadOnlyList<MonthlyRevenueResponse>>(records);
    }
}
