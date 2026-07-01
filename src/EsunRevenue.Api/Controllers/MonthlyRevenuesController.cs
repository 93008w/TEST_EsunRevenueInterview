using EsunRevenue.Api.Contracts;
using EsunRevenue.Api.Features.MonthlyRevenues;
using MediatR;
using Microsoft.AspNetCore.Mvc;

namespace EsunRevenue.Api.Controllers;

[ApiController]
[Route("api/monthly-revenues")]
public class MonthlyRevenuesController : ControllerBase
{
    private readonly IMediator _mediator;

    public MonthlyRevenuesController(IMediator mediator)
    {
        _mediator = mediator;
    }

    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyList<MonthlyRevenueResponse>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<MonthlyRevenueResponse>>> Get([FromQuery] string? companyCode)
    {
        var result = await _mediator.Send(new GetMonthlyRevenuesQuery(companyCode));
        return Ok(result);
    }

    [HttpPost]
    [ProducesResponseType(typeof(MonthlyRevenueResponse), StatusCodes.Status201Created)]
    public async Task<ActionResult<MonthlyRevenueResponse>> Create([FromBody] CreateMonthlyRevenueRequest request)
    {
        var result = await _mediator.Send(new CreateMonthlyRevenueCommand(request));
        return CreatedAtAction(nameof(Get), new { companyCode = result.CompanyCode }, result);
    }
}
