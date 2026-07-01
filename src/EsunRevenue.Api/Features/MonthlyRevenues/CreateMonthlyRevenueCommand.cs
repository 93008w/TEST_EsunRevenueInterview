using AutoMapper;
using EsunRevenue.Api.Contracts;
using EsunRevenue.Api.Data;
using EsunRevenue.Api.Models;
using MediatR;

namespace EsunRevenue.Api.Features.MonthlyRevenues;

public record CreateMonthlyRevenueCommand(CreateMonthlyRevenueRequest Request) : IRequest<MonthlyRevenueResponse>;

public class CreateMonthlyRevenueCommandHandler : IRequestHandler<CreateMonthlyRevenueCommand, MonthlyRevenueResponse>
{
    private readonly IMonthlyRevenueRepository _repository;
    private readonly IMapper _mapper;

    public CreateMonthlyRevenueCommandHandler(IMonthlyRevenueRepository repository, IMapper mapper)
    {
        _repository = repository;
        _mapper = mapper;
    }

    public async Task<MonthlyRevenueResponse> Handle(CreateMonthlyRevenueCommand command, CancellationToken cancellationToken)
    {
        var record = _mapper.Map<MonthlyRevenueRecord>(command.Request);
        record.Id = await _repository.InsertAsync(record, cancellationToken);

        return _mapper.Map<MonthlyRevenueResponse>(record);
    }
}
