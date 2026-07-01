using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using Microsoft.Data.SqlClient;

namespace EsunRevenue.Api.Filters;

public class ApiExceptionFilter : IExceptionFilter
{
    private readonly ILogger<ApiExceptionFilter> _logger;

    public ApiExceptionFilter(ILogger<ApiExceptionFilter> logger)
    {
        _logger = logger;
    }

    public void OnException(ExceptionContext context)
    {
        _logger.LogError(context.Exception, "Unhandled API exception.");

        var statusCode = context.Exception is SqlException { Number: 2601 or 2627 }
            ? StatusCodes.Status409Conflict
            : StatusCodes.Status500InternalServerError;

        var message = statusCode == StatusCodes.Status409Conflict
            ? "The monthly revenue row already exists."
            : "An unexpected error occurred.";

        context.Result = new ObjectResult(new { message })
        {
            StatusCode = statusCode
        };
        context.ExceptionHandled = true;
    }
}
