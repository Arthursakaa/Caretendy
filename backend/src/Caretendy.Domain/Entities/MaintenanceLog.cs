namespace Caretendy.Domain.Entities;

public sealed class MaintenanceLog
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public Guid AssetId { get; set; }
    public Guid? ScheduleId { get; set; }
    public required string Title { get; set; }
    public string? Description { get; set; }
    public DateOnly PerformedDate { get; set; }
    public string? ProviderName { get; set; }
    public decimal? Cost { get; set; }
    public string CurrencyCode { get; set; } = "IDR";
    public string? Notes { get; set; }
    public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow;
    public DateTimeOffset UpdatedAt { get; set; } = DateTimeOffset.UtcNow;

    public User? User { get; set; }
    public Asset? Asset { get; set; }
    public MaintenanceSchedule? Schedule { get; set; }
}
