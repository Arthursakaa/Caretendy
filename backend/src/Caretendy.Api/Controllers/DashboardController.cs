using Caretendy.Api.Extensions;
using Caretendy.Application.Dashboard;
using Caretendy.Application.Schedules;
using Caretendy.Infrastructure.Persistence;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Caretendy.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/dashboard")]
public sealed class DashboardController(CaretendyDbContext dbContext) : ControllerBase
{
    [HttpGet("summary")]
    [ProducesResponseType<DashboardSummaryDto>(StatusCodes.Status200OK)]
    public async Task<ActionResult<DashboardSummaryDto>> Summary(CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var monthStart = new DateOnly(today.Year, today.Month, 1);
        var nextMonthStart = monthStart.AddMonths(1);

        var activeAssetCount = await dbContext.Assets
            .AsNoTracking()
            .CountAsync(a => a.UserId == userId && !a.IsArchived, ct);

        var activeScheduleDates = await dbContext.MaintenanceSchedules
            .AsNoTracking()
            .Where(s => s.UserId == userId && s.IsActive)
            .Select(s => s.DueDate)
            .ToListAsync(ct);

        var overdueCount = activeScheduleDates.Count(d => d < today);
        var dueTodayCount = activeScheduleDates.Count(d => d == today);
        var upcomingCount = activeScheduleDates.Count(d => d > today);

        var currentMonthCosts = await dbContext.MaintenanceLogs
            .AsNoTracking()
            .Where(l =>
                l.UserId == userId &&
                l.PerformedDate >= monthStart &&
                l.PerformedDate < nextMonthStart &&
                l.Cost != null)
            .Select(l => l.Cost!.Value)
            .ToListAsync(ct);

        var currency = await dbContext.Users
            .AsNoTracking()
            .Where(u => u.Id == userId)
            .Select(u => u.DefaultCurrency)
            .FirstOrDefaultAsync(ct) ?? "IDR";

        return Ok(new DashboardSummaryDto(
            activeAssetCount,
            overdueCount,
            dueTodayCount,
            upcomingCount,
            currentMonthCosts.Sum(),
            currency));
    }

    [HttpGet("upcoming")]
    [ProducesResponseType<IReadOnlyList<ScheduleDto>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<ScheduleDto>>> Upcoming(
        [FromQuery] int limit = 5,
        CancellationToken ct = default)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var safeLimit = Math.Clamp(limit, 1, 20);
        var today = DateOnly.FromDateTime(DateTime.UtcNow);

        var schedules = await dbContext.MaintenanceSchedules
            .AsNoTracking()
            .Include(s => s.Asset)
            .Where(s => s.UserId == userId && s.IsActive)
            .OrderBy(s => s.DueDate)
            .Take(safeLimit)
            .ToListAsync(ct);

        var result = schedules.Select(s => SchedulesController.ToScheduleDto(s, today)).ToList();
        return Ok(result);
    }
}
