using System.ComponentModel.DataAnnotations;

namespace Caretendy.Application.MaintenanceLogs;

public sealed record UpsertMaintenanceLogRequest(
    [Required] Guid AssetId,
    Guid? ScheduleId,
    [Required, StringLength(120, MinimumLength = 1)] string Title,
    [StringLength(1000)] string? Description,
    [Required] DateOnly PerformedDate,
    [StringLength(120)] string? ProviderName = null,
    [Range(0, 9999999999.99)] decimal? Cost = null,
    [StringLength(3, MinimumLength = 3)] string? CurrencyCode = null,
    [StringLength(2000)] string? Notes = null);

public sealed record MaintenanceLogDto(
    Guid Id,
    Guid AssetId,
    string AssetName,
    Guid? ScheduleId,
    string Title,
    string? Description,
    DateOnly PerformedDate,
    string? ProviderName,
    decimal? Cost,
    string CurrencyCode,
    string? Notes,
    DateTimeOffset CreatedAt,
    DateTimeOffset UpdatedAt);
