using Caretendy.Domain.Entities;
using Caretendy.Domain.Enums;

namespace Caretendy.UnitTests;

public sealed class MaintenanceScheduleRecurrenceTests
{
    [Fact]
    public void OneTimeSchedule_ReturnsNullNextDueDate()
    {
        var schedule = new MaintenanceSchedule
        {
            Title = "Inspect battery",
            DueDate = new DateOnly(2026, 12, 14),
            RecurrenceType = RecurrenceType.None
        };

        Assert.Null(schedule.ComputeNextDueDate());
    }

    [Fact]
    public void MonthlySchedule_ClampsEndOfMonthForNonLeapAndLeapYears()
    {
        var nonLeap = new MaintenanceSchedule
        {
            Title = "Filter wash",
            DueDate = new DateOnly(2026, 1, 31),
            RecurrenceType = RecurrenceType.Monthly,
            RecurrenceInterval = 1
        };

        var leap = new MaintenanceSchedule
        {
            Title = "Filter wash",
            DueDate = new DateOnly(2028, 1, 31),
            RecurrenceType = RecurrenceType.Monthly,
            RecurrenceInterval = 1
        };

        Assert.Equal(new DateOnly(2026, 2, 28), nonLeap.ComputeNextDueDate());
        Assert.Equal(new DateOnly(2028, 2, 29), leap.ComputeNextDueDate());
    }

    [Fact]
    public void YearlySchedule_ClampsLeapDayInNonLeapYear()
    {
        var schedule = new MaintenanceSchedule
        {
            Title = "Annual inspection",
            DueDate = new DateOnly(2024, 2, 29),
            RecurrenceType = RecurrenceType.Yearly,
            RecurrenceInterval = 1
        };

        Assert.Equal(new DateOnly(2025, 2, 28), schedule.ComputeNextDueDate());
    }

    [Fact]
    public void WeeklySchedule_AddsSevenTimesIntervalDays()
    {
        var schedule = new MaintenanceSchedule
        {
            Title = "Check tire pressure",
            DueDate = new DateOnly(2026, 12, 14),
            RecurrenceType = RecurrenceType.Weekly,
            RecurrenceInterval = 2
        };

        Assert.Equal(new DateOnly(2026, 12, 28), schedule.ComputeNextDueDate());
    }
}
