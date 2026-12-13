using Caretendy.Api.Extensions;
using Caretendy.Application.Assets;
using Caretendy.Application.Common;
using Caretendy.Domain.Entities;
using Caretendy.Infrastructure.Persistence;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Caretendy.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/assets")]
public sealed class AssetsController(CaretendyDbContext dbContext) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<PagedResult<AssetSummaryDto>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<PagedResult<AssetSummaryDto>>> List(
        [FromQuery] string? search = null,
        [FromQuery] Guid? categoryId = null,
        [FromQuery] bool includeArchived = false,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        CancellationToken ct = default)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var (safePage, safePageSize) = PagedResult<AssetSummaryDto>.Normalize(page, pageSize);

        var query = dbContext.Assets
            .AsNoTracking()
            .Include(a => a.Category)
            .Include(a => a.MaintenanceSchedules)
            .Where(a => a.UserId == userId);

        if (!includeArchived)
        {
            query = query.Where(a => !a.IsArchived);
        }

        if (categoryId.HasValue)
        {
            query = query.Where(a => a.CategoryId == categoryId.Value);
        }

        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim().ToLowerInvariant();
            query = query.Where(a =>
                a.Name.ToLower().Contains(term) ||
                (a.Brand != null && a.Brand.ToLower().Contains(term)) ||
                (a.Model != null && a.Model.ToLower().Contains(term)));
        }

        var totalCount = await query.CountAsync(ct);

        var assets = await query
            .OrderByDescending(a => a.UpdatedAt)
            .Skip((safePage - 1) * safePageSize)
            .Take(safePageSize)
            .ToListAsync(ct);

        var items = assets.Select(ToSummaryDto).ToList();
        return Ok(new PagedResult<AssetSummaryDto>(items, safePage, safePageSize, totalCount));
    }

    [HttpGet("{assetId:guid}")]
    [ProducesResponseType<AssetDetailDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<AssetDetailDto>> GetById(Guid assetId, CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var asset = await dbContext.Assets
            .AsNoTracking()
            .Include(a => a.Category)
            .Include(a => a.MaintenanceSchedules)
            .Include(a => a.MaintenanceLogs)
            .FirstOrDefaultAsync(a => a.Id == assetId && a.UserId == userId, ct);

        if (asset is null)
        {
            return Problem(
                type: "not_found",
                title: "Asset not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        return Ok(ToDetailDto(asset));
    }

    [HttpPost]
    [ProducesResponseType<AssetDetailDto>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<AssetDetailDto>> Create(
        [FromBody] UpsertAssetRequest request,
        CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var category = await dbContext.Categories
            .AsNoTracking()
            .FirstOrDefaultAsync(c => c.Id == request.CategoryId, ct);

        if (category is null)
        {
            return Problem(
                type: "validation_error",
                title: "Selected category does not exist.",
                statusCode: StatusCodes.Status400BadRequest);
        }

        var now = DateTimeOffset.UtcNow;
        var asset = new Asset
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            CategoryId = category.Id,
            Name = request.Name.Trim(),
            Description = CleanOptional(request.Description),
            Brand = CleanOptional(request.Brand),
            Model = CleanOptional(request.Model),
            SerialNumber = CleanOptional(request.SerialNumber),
            PurchaseDate = request.PurchaseDate,
            PurchasePrice = request.PurchasePrice,
            WarrantyExpiryDate = request.WarrantyExpiryDate,
            LocationNote = CleanOptional(request.LocationNote),
            CurrencyCode = NormalizeCurrency(request.CurrencyCode),
            IsArchived = false,
            CreatedAt = now,
            UpdatedAt = now
        };

        dbContext.Assets.Add(asset);
        await dbContext.SaveChangesAsync(ct);

        asset.Category = category;
        return CreatedAtAction(
            nameof(GetById),
            new { assetId = asset.Id },
            ToDetailDto(asset));
    }

    [HttpPut("{assetId:guid}")]
    [ProducesResponseType<AssetDetailDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<AssetDetailDto>> Update(
        Guid assetId,
        [FromBody] UpsertAssetRequest request,
        CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var asset = await dbContext.Assets
            .Include(a => a.Category)
            .Include(a => a.MaintenanceSchedules)
            .Include(a => a.MaintenanceLogs)
            .FirstOrDefaultAsync(a => a.Id == assetId && a.UserId == userId, ct);

        if (asset is null)
        {
            return Problem(
                type: "not_found",
                title: "Asset not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        var category = await dbContext.Categories
            .AsNoTracking()
            .FirstOrDefaultAsync(c => c.Id == request.CategoryId, ct);

        if (category is null)
        {
            return Problem(
                type: "validation_error",
                title: "Selected category does not exist.",
                statusCode: StatusCodes.Status400BadRequest);
        }

        asset.CategoryId = category.Id;
        asset.Name = request.Name.Trim();
        asset.Description = CleanOptional(request.Description);
        asset.Brand = CleanOptional(request.Brand);
        asset.Model = CleanOptional(request.Model);
        asset.SerialNumber = CleanOptional(request.SerialNumber);
        asset.PurchaseDate = request.PurchaseDate;
        asset.PurchasePrice = request.PurchasePrice;
        asset.WarrantyExpiryDate = request.WarrantyExpiryDate;
        asset.LocationNote = CleanOptional(request.LocationNote);
        if (!string.IsNullOrWhiteSpace(request.CurrencyCode))
        {
            asset.CurrencyCode = NormalizeCurrency(request.CurrencyCode);
        }
        asset.UpdatedAt = DateTimeOffset.UtcNow;

        await dbContext.SaveChangesAsync(ct);
        asset.Category = category;
        return Ok(ToDetailDto(asset));
    }

    [HttpPatch("{assetId:guid}/archive")]
    [ProducesResponseType<AssetDetailDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<AssetDetailDto>> Archive(
        Guid assetId,
        [FromBody] ArchiveAssetRequest? request = null,
        CancellationToken ct = default)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var asset = await dbContext.Assets
            .Include(a => a.Category)
            .Include(a => a.MaintenanceSchedules)
            .Include(a => a.MaintenanceLogs)
            .FirstOrDefaultAsync(a => a.Id == assetId && a.UserId == userId, ct);

        if (asset is null)
        {
            return Problem(
                type: "not_found",
                title: "Asset not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        asset.IsArchived = request?.IsArchived ?? true;
        asset.UpdatedAt = DateTimeOffset.UtcNow;
        await dbContext.SaveChangesAsync(ct);

        return Ok(ToDetailDto(asset));
    }

    [HttpDelete("{assetId:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(Guid assetId, CancellationToken ct)
    {
        if (!User.TryGetUserId(out var userId))
        {
            return Unauthorized();
        }

        var asset = await dbContext.Assets
            .FirstOrDefaultAsync(a => a.Id == assetId && a.UserId == userId, ct);

        if (asset is null)
        {
            return Problem(
                type: "not_found",
                title: "Asset not found.",
                statusCode: StatusCodes.Status404NotFound);
        }

        dbContext.Assets.Remove(asset);
        await dbContext.SaveChangesAsync(ct);
        return NoContent();
    }

    private static AssetSummaryDto ToSummaryDto(Asset asset)
    {
        var next = asset.MaintenanceSchedules
            .Where(s => s.IsActive)
            .OrderBy(s => s.DueDate)
            .FirstOrDefault();

        return new AssetSummaryDto(
            asset.Id,
            asset.CategoryId,
            asset.Category?.Name ?? "Other",
            asset.Category?.Slug ?? "other",
            asset.Name,
            asset.Brand,
            asset.Model,
            asset.IsArchived,
            asset.CurrencyCode,
            asset.UpdatedAt,
            next is null
                ? null
                : new AssetNextScheduleDto(
                    next.Id,
                    next.Title,
                    next.DueDate,
                    next.RecurrenceType.ToString().ToLowerInvariant(),
                    next.RecurrenceInterval));
    }

    private static AssetDetailDto ToDetailDto(Asset asset)
    {
        var next = asset.MaintenanceSchedules
            .Where(s => s.IsActive)
            .OrderBy(s => s.DueDate)
            .FirstOrDefault();

        var recentLogs = asset.MaintenanceLogs
            .OrderByDescending(l => l.PerformedDate)
            .ThenByDescending(l => l.CreatedAt)
            .Take(5)
            .Select(l => new AssetRecentLogDto(
                l.Id,
                l.Title,
                l.PerformedDate,
                l.Cost,
                l.CurrencyCode,
                l.ProviderName))
            .ToList();

        var totalCost = asset.MaintenanceLogs.Sum(l => l.Cost ?? 0m);

        return new AssetDetailDto(
            asset.Id,
            asset.CategoryId,
            asset.Category?.Name ?? "Other",
            asset.Category?.Slug ?? "other",
            asset.Name,
            asset.Description,
            asset.Brand,
            asset.Model,
            asset.SerialNumber,
            asset.PurchaseDate,
            asset.PurchasePrice,
            asset.WarrantyExpiryDate,
            asset.LocationNote,
            asset.CurrencyCode,
            asset.IsArchived,
            asset.CreatedAt,
            asset.UpdatedAt,
            totalCost,
            next is null
                ? null
                : new AssetNextScheduleDto(
                    next.Id,
                    next.Title,
                    next.DueDate,
                    next.RecurrenceType.ToString().ToLowerInvariant(),
                    next.RecurrenceInterval),
            recentLogs);
    }

    private static string? CleanOptional(string? value)
    {
        var trimmed = value?.Trim();
        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }

    private static string NormalizeCurrency(string? currency) =>
        string.IsNullOrWhiteSpace(currency) ? "IDR" : currency.Trim().ToUpperInvariant();
}
