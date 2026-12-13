namespace Caretendy.Application.Dashboard;

public sealed record DashboardSummaryDto(
    int ActiveAssetCount,
    int OverdueScheduleCount,
    int DueTodayCount,
    int UpcomingScheduleCount,
    decimal CurrentMonthMaintenanceCost,
    string CurrencyCode);
