using System.ComponentModel.DataAnnotations;

namespace Caretendy.Application.Assets;

public sealed record UpsertAssetRequest(
    [Required] Guid CategoryId,
    [Required, StringLength(120, MinimumLength = 1)] string Name,
    [StringLength(1000)] string? Description = null,
    [StringLength(100)] string? Brand = null,
    [StringLength(100)] string? Model = null,
    [StringLength(150)] string? SerialNumber = null,
    DateOnly? PurchaseDate = null,
    [Range(0, 9999999999.99)] decimal? PurchasePrice = null,
    DateOnly? WarrantyExpiryDate = null,
    [StringLength(200)] string? LocationNote = null,
    [StringLength(3, MinimumLength = 3)] string? CurrencyCode = null);

public sealed record ArchiveAssetRequest(bool IsArchived = true);

public sealed record AssetNextScheduleDto(
    Guid Id,
    string Title,
    DateOnly DueDate,
    string RecurrenceType,
    int RecurrenceInterval);

public sealed record AssetSummaryDto(
    Guid Id,
    Guid CategoryId,
    string CategoryName,
    string CategorySlug,
    string Name,
    string? Brand,
    string? Model,
    bool IsArchived,
    string CurrencyCode,
    DateTimeOffset UpdatedAt,
    AssetNextScheduleDto? NextSchedule);

public sealed record AssetRecentLogDto(
    Guid Id,
    string Title,
    DateOnly PerformedDate,
    decimal? Cost,
    string CurrencyCode,
    string? ProviderName);

public sealed record AssetDetailDto(
    Guid Id,
    Guid CategoryId,
    string CategoryName,
    string CategorySlug,
    string Name,
    string? Description,
    string? Brand,
    string? Model,
    string? SerialNumber,
    DateOnly? PurchaseDate,
    decimal? PurchasePrice,
    DateOnly? WarrantyExpiryDate,
    string? LocationNote,
    string CurrencyCode,
    bool IsArchived,
    DateTimeOffset CreatedAt,
    DateTimeOffset UpdatedAt,
    decimal TotalMaintenanceCost,
    AssetNextScheduleDto? NextSchedule,
    IReadOnlyList<AssetRecentLogDto> RecentLogs);
