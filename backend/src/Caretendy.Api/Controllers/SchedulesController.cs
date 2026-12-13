using Caretendy.Api.Extensions;
using Caretendy.Application.Common;
using Caretendy.Application.MaintenanceLogs;
using Caretendy.Application.Schedules;
using Caretendy.Domain.Entities;
using Caretendy.Domain.Enums;
using Caretendy.Infrastructure.Persistence;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Caretendy.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/schedules")]
public sealed class SchedulesController(CaretendyDbContext dbContext) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<PagedResult<ScheduleDto>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<PagedResult<ScheduleDto>>> List(
        [FromQuery] string status = "all",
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

        var (safePage, safePageSize) = PagedResult<ScheduleDto>.Normalize(page, pageSize);
        var today = DateOnly.FromDateTime(DateTime.UtcNow);

        var query = dbContext.MaintenanceSchedules
            .AsNoTracking()
            .Include(s => s.Asset)
            .Where(s => s.UserId == userId);

        if (assetId.HasValue)
        {
            query = query.Where(s => s.AssetId == assetId.Value);
        }

        if (fromDate.HasValue)
        {
            query = query.Where(s => s.DueDate >= fromDate.Value);
        }

        if (toDate.HasValue)
        {
            query = query.Where(s => s.DueDate <= toDate.Value);
        }

        query = status.Trim().ToLowerInvariant() switch
        {
            "overdue" => query.Where(s => s.IsActive && s.DueDate < today),
            "due" or "today" => query.Where(s => s.IsActive && s.DueDate == today),
            "upcoming" => query.Where(s => s.IsActive && s.DueDate > today),
            "inactive" => query.Where(s => !s.IsActive),
            _ => query.Where(s => s.IsActive)
        };

        var totalCount = await query.CountAsync(ct);

        var schedules = await query
            .OrderBy(s => s.DueDate)
            .Skip((safePage - 1) * safePageSize)
            .Take(safePageSize)
            .ToListAsync(ct);

        var items = schedules.Select(s => ToScheduleDto(s, today)).ToList();
        return Ok(new PagedResult<ScheduleDto>(items, safePage, safePageSize, totalCount));
    }

    [HttpGet("{scheduleId:guid}")]
    [ProducesResponseType<ScheduleDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ScheduleDto>> GetById(Guid scheduleId, CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var schedule = await dbContext.MaintenanceSchedules
            .AsNoTracking()
            .Include(s => s.Asset)
            .FirstOrDefaultAsync(s => s.Id == scheduleId && s.UserId == userId, ct);

        if (schedule is null)
        {
            return Problem(
                type: "not_found",
                title: "Maintenance schedule not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        return Ok(ToScheduleDto(schedule, today));
    }

    [HttpPost]
    [ProducesResponseType<ScheduleDto>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ScheduleDto>> Create(
        [FromBody] UpsertScheduleRequest request,
        CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        if (!TryParseRecurrenceType(request.RecurrenceType, out var recurrenceType))
        {
            return Problem(
                type: "validation_error",
                title: "Invalid recurrenceType. Allowed: none, daily, weekly, monthly, yearly.",
                statusCode: StatusCodes.Status400BadRequest);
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

        if (asset.IsArchived)
        {
            return Problem(
                type: "validation_error",
                title: "Cannot create a schedule for an archived asset.",
                statusCode: StatusCodes.Status400BadRequest);
        }

        var now = DateTimeOffset.UtcNow;
        var schedule = new MaintenanceSchedule
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            AssetId = asset.Id,
            Title = request.Title.Trim(),
            Description = CleanOptional(request.Description),
            DueDate = request.DueDate,
            RecurrenceType = recurrenceType,
            RecurrenceInterval = recurrenceType == RecurrenceType.None ? 1 : Math.Max(1, request.RecurrenceInterval),
            EstimatedCost = request.EstimatedCost,
            CurrencyCode = NormalizeCurrency(request.CurrencyCode),
            ReminderDaysBefore = request.ReminderDaysBefore,
            IsActive = true,
            CreatedAt = now,
            UpdatedAt = now
        };

        dbContext.MaintenanceSchedules.Add(schedule);
        await dbContext.SaveChangesAsync(ct);

        schedule.Asset = asset;
        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        return CreatedAtAction(
            nameof(GetById),
            new { scheduleId = schedule.Id },
            ToScheduleDto(schedule, today));
    }

    [HttpPut("{scheduleId:guid}")]
    [ProducesResponseType<ScheduleDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ScheduleDto>> Update(
        Guid scheduleId,
        [FromBody] UpsertScheduleRequest request,
        CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        if (!TryParseRecurrenceType(request.RecurrenceType, out var recurrenceType))
        {
            return Problem(
                type: "validation_error",
                title: "Invalid recurrenceType. Allowed: none, daily, weekly, monthly, yearly.",
                statusCode: StatusCodes.Status400BadRequest);
        }

        var schedule = await dbContext.MaintenanceSchedules
            .Include(s => s.Asset)
            .FirstOrDefaultAsync(s => s.Id == scheduleId && s.UserId == userId, ct);

        if (schedule is null)
        {
            return Problem(
                type: "not_found",
                title: "Maintenance schedule not found.",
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

        schedule.AssetId = asset.Id;
        schedule.Title = request.Title.Trim();
        schedule.Description = CleanOptional(request.Description);
        schedule.DueDate = request.DueDate;
        schedule.RecurrenceType = recurrenceType;
        schedule.RecurrenceInterval = recurrenceType == RecurrenceType.None ? 1 : Math.Max(1, request.RecurrenceInterval);
        schedule.EstimatedCost = request.EstimatedCost;
        if (!string.IsNullOrWhiteSpace(request.CurrencyCode))
        {
            schedule.CurrencyCode = NormalizeCurrency(request.CurrencyCode);
        }
        schedule.ReminderDaysBefore = request.ReminderDaysBefore;
        schedule.UpdatedAt = DateTimeOffset.UtcNow;

        await dbContext.SaveChangesAsync(ct);

        schedule.Asset = asset;
        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        return Ok(ToScheduleDto(schedule, today));
    }

    [HttpPatch("{scheduleId:guid}/deactivate")]
    [ProducesResponseType<ScheduleDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ScheduleDto>> Deactivate(Guid scheduleId, CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var schedule = await dbContext.MaintenanceSchedules
            .Include(s => s.Asset)
            .FirstOrDefaultAsync(s => s.Id == scheduleId && s.UserId == userId, ct);

        if (schedule is null)
        {
            return Problem(
                type: "not_found",
                title: "Maintenance schedule not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        schedule.IsActive = false;
        schedule.UpdatedAt = DateTimeOffset.UtcNow;
        await dbContext.SaveChangesAsync(ct);

        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        return Ok(ToScheduleDto(schedule, today));
    }

    /// <summary>
    /// Atomically creates a linked maintenance log and updates the schedule
    /// (advancing recurring due date or deactivating one-time schedules).
    /// </summary>
    [HttpPost("{scheduleId:guid}/complete")]
    [ProducesResponseType<CompleteScheduleResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<CompleteScheduleResponse>> Complete(
        Guid scheduleId,
        [FromBody] CompleteScheduleRequest request,
        CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var useTransaction = dbContext.Database.IsRelational();
        await using var transaction = useTransaction
            ? await dbContext.Database.BeginTransactionAsync(ct)
            : null;

        var schedule = await dbContext.MaintenanceSchedules
            .Include(s => s.Asset)
            .FirstOrDefaultAsync(s => s.Id == scheduleId && s.UserId == userId, ct);

        if (schedule is null)
        {
            return Problem(
                type: "not_found",
                title: "Maintenance schedule not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        if (!schedule.IsActive)
        {
            return Problem(
                type: "schedule_inactive",
                title: "This schedule is already completed or inactive.",
                statusCode: StatusCodes.Status409Conflict);
        }

        var now = DateTimeOffset.UtcNow;
        var log = new MaintenanceLog
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            AssetId = schedule.AssetId,
            ScheduleId = schedule.Id,
            Title = schedule.Title,
            Description = CleanOptional(request.Description) ?? schedule.Description,
            PerformedDate = request.PerformedDate,
            ProviderName = CleanOptional(request.ProviderName),
            Cost = request.Cost,
            CurrencyCode = NormalizeCurrency(request.CurrencyCode ?? schedule.CurrencyCode),
            Notes = CleanOptional(request.Notes),
            CreatedAt = now,
            UpdatedAt = now
        };

        dbContext.MaintenanceLogs.Add(log);

        var nextDue = schedule.ComputeNextDueDate();
        if (nextDue.HasValue)
        {
            schedule.DueDate = nextDue.Value;
        }
        else
        {
            schedule.IsActive = false;
            schedule.CompletedAt = now;
        }
        schedule.UpdatedAt = now;

        await dbContext.SaveChangesAsync(ct);

        if (transaction is not null)
        {
            await transaction.CommitAsync(ct);
        }

        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        log.Asset = schedule.Asset;
        return Ok(new CompleteScheduleResponse(
            ToScheduleDto(schedule, today),
            MaintenanceLogsController.ToLogDto(log)));
    }

    internal static ScheduleDto ToScheduleDto(MaintenanceSchedule schedule, DateOnly today)
    {
        var computedStatus = !schedule.IsActive
            ? "inactive"
            : schedule.DueDate < today
                ? "overdue"
                : schedule.DueDate == today
                    ? "due_today"
                    : schedule.DueDate <= today.AddDays(7)
                        ? "due_soon"
                        : "upcoming";

        return new ScheduleDto(
            schedule.Id,
            schedule.AssetId,
            schedule.Asset?.Name ?? string.Empty,
            schedule.Title,
            schedule.Description,
            schedule.DueDate,
            schedule.RecurrenceType.ToString().ToLowerInvariant(),
            schedule.RecurrenceInterval,
            schedule.EstimatedCost,
            schedule.CurrencyCode,
            schedule.ReminderDaysBefore,
            schedule.IsActive,
            computedStatus,
            schedule.CompletedAt,
            schedule.UpdatedAt);
    }

    private static bool TryParseRecurrenceType(string raw, out RecurrenceType recurrenceType) =>
        Enum.TryParse(raw.Trim(), ignoreCase: true, out recurrenceType);

    private static string? CleanOptional(string? value)
    {
        var trimmed = value?.Trim();
        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }

    private static string NormalizeCurrency(string? currency) =>
        string.IsNullOrWhiteSpace(currency) ? "IDR" : currency.Trim().ToUpperInvariant();
}
