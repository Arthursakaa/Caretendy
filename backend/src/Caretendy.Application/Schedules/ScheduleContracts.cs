using System.ComponentModel.DataAnnotations;
using Caretendy.Application.MaintenanceLogs;

namespace Caretendy.Application.Schedules;

public sealed record UpsertScheduleRequest(
    [Required] Guid AssetId,
    [Required, StringLength(120, MinimumLength = 1)] string Title,
    [StringLength(1000)] string? Description,
    [Required] DateOnly DueDate,
    [Required, StringLength(20)] string RecurrenceType = "none",
    [Range(1, 365)] int RecurrenceInterval = 1,
    [Range(0, 9999999999.99)] decimal? EstimatedCost = null,
    [StringLength(3, MinimumLength = 3)] string? CurrencyCode = null,
    [Range(0, 365)] int? ReminderDaysBefore = null);

public sealed record CompleteScheduleRequest(
    [Required] DateOnly PerformedDate,
    [Range(0, 9999999999.99)] decimal? Cost = null,
    [StringLength(3, MinimumLength = 3)] string? CurrencyCode = null,
    [StringLength(120)] string? ProviderName = null,
    [StringLength(2000)] string? Notes = null,
    [StringLength(1000)] string? Description = null);

public sealed record ScheduleDto(
    Guid Id,
    Guid AssetId,
    string AssetName,
    string Title,
    string? Description,
    DateOnly DueDate,
    string RecurrenceType,
    int RecurrenceInterval,
    decimal? EstimatedCost,
    string CurrencyCode,
    int? ReminderDaysBefore,
    bool IsActive,
    string Status,
    DateTimeOffset? CompletedAt,
    DateTimeOffset UpdatedAt);

public sealed record CompleteScheduleResponse(
    ScheduleDto Schedule,
    MaintenanceLogDto CreatedLog);
