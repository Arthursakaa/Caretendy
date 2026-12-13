using Caretendy.Api.Extensions;
using Caretendy.Application.Common;
using Caretendy.Application.MaintenanceLogs;
using Caretendy.Domain.Entities;
using Caretendy.Infrastructure.Persistence;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Caretendy.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/maintenance-logs")]
public sealed class MaintenanceLogsController(CaretendyDbContext dbContext) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<PagedResult<MaintenanceLogDto>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<PagedResult<MaintenanceLogDto>>> List(
        [FromQuery] Guid? assetId = null,
        [FromQuery] DateOnly? fromDate = null,
        [FromQuery] DateOnly? toDate = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        CancellationToken ct = default)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var (safePage, safePageSize) = PagedResult<MaintenanceLogDto>.Normalize(page, pageSize);

        var query = dbContext.MaintenanceLogs
            .AsNoTracking()
            .Include(l => l.Asset)
            .Where(l => l.UserId == userId);

        if (assetId.HasValue)
        {
            query = query.Where(l => l.AssetId == assetId.Value);
        }

        if (fromDate.HasValue)
        {
            query = query.Where(l => l.PerformedDate >= fromDate.Value);
        }

        if (toDate.HasValue)
        {
            query = query.Where(l => l.PerformedDate <= toDate.Value);
        }

        var totalCount = await query.CountAsync(ct);

        var logs = await query
            .OrderByDescending(l => l.PerformedDate)
            .ThenByDescending(l => l.CreatedAt)
            .Skip((safePage - 1) * safePageSize)
            .Take(safePageSize)
            .ToListAsync(ct);

        var items = logs.Select(ToLogDto).ToList();
        return Ok(new PagedResult<MaintenanceLogDto>(items, safePage, safePageSize, totalCount));
    }

    [HttpGet("{logId:guid}")]
    [ProducesResponseType<MaintenanceLogDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MaintenanceLogDto>> GetById(Guid logId, CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var log = await dbContext.MaintenanceLogs
            .AsNoTracking()
            .Include(l => l.Asset)
            .FirstOrDefaultAsync(l => l.Id == logId && l.UserId == userId, ct);

        if (log is null)
        {
            return Problem(
                type: "not_found",
                title: "Maintenance log not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        return Ok(ToLogDto(log));
    }

    [HttpPost]
    [ProducesResponseType<MaintenanceLogDto>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MaintenanceLogDto>> Create(
        [FromBody] UpsertMaintenanceLogRequest request,
        CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var asset = await dbContext.Assets
            .AsNoTracking()
            .FirstOrDefaultAsync(a => a.Id == request.AssetId && a.UserId == userId, ct);

        if (asset is null)
        {
            return Problem(
                type: "not_found",
                title: "Asset not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        if (request.ScheduleId.HasValue)
        {
            var ownsSchedule = await dbContext.MaintenanceSchedules
                .AsNoTracking()
                .AnyAsync(s =>
                    s.Id == request.ScheduleId.Value &&
                    s.UserId == userId &&
                    s.AssetId == asset.Id, ct);

            if (!ownsSchedule)
            {
                return Problem(
                    type: "not_found",
                    title: "Linked maintenance schedule not found.",
                    statusCode: StatusCodes.Status404NotFound);
            }
        }

        var now = DateTimeOffset.UtcNow;
        var log = new MaintenanceLog
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            AssetId = asset.Id,
            ScheduleId = request.ScheduleId,
            Title = request.Title.Trim(),
            Description = CleanOptional(request.Description),
            PerformedDate = request.PerformedDate,
            ProviderName = CleanOptional(request.ProviderName),
            Cost = request.Cost,
            CurrencyCode = NormalizeCurrency(request.CurrencyCode),
            Notes = CleanOptional(request.Notes),
            CreatedAt = now,
            UpdatedAt = now
        };

        dbContext.MaintenanceLogs.Add(log);
        await dbContext.SaveChangesAsync(ct);

        log.Asset = asset;
        return CreatedAtAction(
            nameof(GetById),
            new { logId = log.Id },
            ToLogDto(log));
    }

    [HttpPut("{logId:guid}")]
    [ProducesResponseType<MaintenanceLogDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MaintenanceLogDto>> Update(
        Guid logId,
        [FromBody] UpsertMaintenanceLogRequest request,
        CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var log = await dbContext.MaintenanceLogs
            .Include(l => l.Asset)
            .FirstOrDefaultAsync(l => l.Id == logId && l.UserId == userId, ct);

        if (log is null)
        {
            return Problem(
                type: "not_found",
                title: "Maintenance log not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        var asset = await dbContext.Assets
            .AsNoTracking()
            .FirstOrDefaultAsync(a => a.Id == request.AssetId && a.UserId == userId, ct);

        if (asset is null)
        {
            return Problem(
                type: "not_found",
                title: "Asset not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        log.AssetId = asset.Id;
        log.Title = request.Title.Trim();
        log.Description = CleanOptional(request.Description);
        log.PerformedDate = request.PerformedDate;
        log.ProviderName = CleanOptional(request.ProviderName);
        log.Cost = request.Cost;
        if (!string.IsNullOrWhiteSpace(request.CurrencyCode))
        {
            log.CurrencyCode = NormalizeCurrency(request.CurrencyCode);
        }
        log.Notes = CleanOptional(request.Notes);
        log.UpdatedAt = DateTimeOffset.UtcNow;

        await dbContext.SaveChangesAsync(ct);
        log.Asset = asset;
        return Ok(ToLogDto(log));
    }

    [HttpDelete("{logId:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(Guid logId, CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var log = await dbContext.MaintenanceLogs
            .FirstOrDefaultAsync(l => l.Id == logId && l.UserId == userId, ct);

        if (log is null)
        {
            return Problem(
                type: "not_found",
                title: "Maintenance log not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        dbContext.MaintenanceLogs.Remove(log);
        await dbContext.SaveChangesAsync(ct);
        return NoContent();
    }

    internal static MaintenanceLogDto ToLogDto(MaintenanceLog log) =>
        new(
            log.Id,
            log.AssetId,
            log.Asset?.Name ?? string.Empty,
            log.ScheduleId,
            log.Title,
            log.Description,
            log.PerformedDate,
            log.ProviderName,
            log.Cost,
            log.CurrencyCode,
            log.Notes,
            log.CreatedAt,
            log.UpdatedAt);

    private static string? CleanOptional(string? value)
    {
        var trimmed = value?.Trim();
        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }

    private static string NormalizeCurrency(string? currency) =>
        string.IsNullOrWhiteSpace(currency) ? "IDR" : currency.Trim().ToUpperInvariant();
}
