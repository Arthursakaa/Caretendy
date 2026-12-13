using Caretendy.Domain.Enums;

namespace Caretendy.Domain.Entities;

public sealed class MaintenanceSchedule
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public Guid AssetId { get; set; }
    public required string Title { get; set; }
    public string? Description { get; set; }
    public DateOnly DueDate { get; set; }
    public RecurrenceType RecurrenceType { get; set; } = RecurrenceType.None;
    public int RecurrenceInterval { get; set; } = 1;
    public decimal? EstimatedCost { get; set; }
    public string CurrencyCode { get; set; } = "IDR";
    public int? ReminderDaysBefore { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTimeOffset? CompletedAt { get; set; }
    public DateTimeOffset CreatedAt { get; set; } = DateTimeOffset.UtcNow;
    public DateTimeOffset UpdatedAt { get; set; } = DateTimeOffset.UtcNow;

    public User? User { get; set; }
    public Asset? Asset { get; set; }
    public ICollection<MaintenanceLog> MaintenanceLogs { get; set; } = [];

    /// <summary>
    /// Computes the next due date with month-end and leap-day clamping
    /// (<c>TECHNICAL_ARCHITECTURE.md</c> §8).
    /// </summary>
    public DateOnly? ComputeNextDueDate()
    {
        if (RecurrenceType == RecurrenceType.None)
        {
            return null;
        }

        var step = Math.Max(1, RecurrenceInterval);
        return RecurrenceType switch
        {
            RecurrenceType.Daily => DueDate.AddDays(step),
            RecurrenceType.Weekly => DueDate.AddDays(7 * step),
            RecurrenceType.Monthly => DueDate.AddMonths(step),
            RecurrenceType.Yearly => DueDate.AddYears(step),
            _ => null
        };
    }
}
