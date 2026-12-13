using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using Caretendy.Application.Assets;
using Caretendy.Application.Auth;
using Caretendy.Application.Categories;
using Caretendy.Application.Common;
using Caretendy.Application.Dashboard;
using Caretendy.Application.MaintenanceLogs;
using Caretendy.Application.Schedules;

namespace Caretendy.IntegrationTests;

public sealed class CoreApiEndpointsTests(CaretendyApiFactory factory)
    : IClassFixture<CaretendyApiFactory>
{
    private readonly CaretendyApiFactory _factory = factory;

    private async Task<(HttpClient Client, AuthResponse Auth)> CreateAuthenticatedClientAsync(string name)
    {
        var client = _factory.CreateClient();
        var email = $"{name.ToLowerInvariant().Replace(' ', '.')}.{Guid.NewGuid():N}@caretendy.app";
        var resp = await client.PostAsJsonAsync(
            "/api/v1/auth/register",
            new RegisterRequest(name, email, "StrongPass123!"));

        Assert.Equal(HttpStatusCode.Created, resp.StatusCode);
        var auth = (await resp.Content.ReadFromJsonAsync<AuthResponse>())!;
        client.DefaultRequestHeaders.Authorization =
            new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        return (client, auth);
    }

    [Fact]
    public async Task EndToEnd_AssetsSchedulesCompletionLogsDashboard_AndCrossUserIsolation()
    {
        var (userAClient, _) = await CreateAuthenticatedClientAsync("Arthur Owner");
        var (userBClient, _) = await CreateAuthenticatedClientAsync("Other User");

        // 1. Fetch seeded categories
        var categories = await userAClient.GetFromJsonAsync<List<CategoryDto>>("/api/v1/categories");
        Assert.NotNull(categories);
        var electronicsId = categories.First(c => c.Slug == "electronics").Id;

        // 2. Create Asset
        var createAssetResp = await userAClient.PostAsJsonAsync(
            "/api/v1/assets",
            new UpsertAssetRequest(
                CategoryId: electronicsId,
                Name: "ASUS Vivobook Laptop",
                Description: "Work laptop",
                Brand: "ASUS",
                Model: "Vivobook 14",
                PurchaseDate: new DateOnly(2025, 3, 15),
                PurchasePrice: 12500000m,
                CurrencyCode: "IDR"));
        Assert.Equal(HttpStatusCode.Created, createAssetResp.StatusCode);
        var asset = (await createAssetResp.Content.ReadFromJsonAsync<AssetDetailDto>())!;
        Assert.Equal("ASUS Vivobook Laptop", asset.Name);

        // 3. Cross-user isolation: User B gets 404 on User A's asset
        var crossAssetGet = await userBClient.GetAsync($"/api/v1/assets/{asset.Id}");
        Assert.Equal(HttpStatusCode.NotFound, crossAssetGet.StatusCode);

        // 4. Create Recurring Schedule (monthly, interval 3) & One-time Schedule
        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var createRecurringResp = await userAClient.PostAsJsonAsync(
            "/api/v1/schedules",
            new UpsertScheduleRequest(
                AssetId: asset.Id,
                Title: "Clean cooling fan",
                Description: "Blow out intake dust",
                DueDate: new DateOnly(2026, 1, 31),
                RecurrenceType: "monthly",
                RecurrenceInterval: 1,
                EstimatedCost: 150000m));
        Assert.Equal(HttpStatusCode.Created, createRecurringResp.StatusCode);
        var recurring = (await createRecurringResp.Content.ReadFromJsonAsync<ScheduleDto>())!;

        var createOneTimeResp = await userAClient.PostAsJsonAsync(
            "/api/v1/schedules",
            new UpsertScheduleRequest(
                AssetId: asset.Id,
                Title: "Replace battery",
                Description: null,
                DueDate: today,
                RecurrenceType: "none",
                RecurrenceInterval: 1,
                EstimatedCost: 500000m));
        Assert.Equal(HttpStatusCode.Created, createOneTimeResp.StatusCode);
        var oneTime = (await createOneTimeResp.Content.ReadFromJsonAsync<ScheduleDto>())!;

        // Cross-user isolation: User B cannot view or complete User A's schedule
        var crossSchedGet = await userBClient.GetAsync($"/api/v1/schedules/{recurring.Id}");
        Assert.Equal(HttpStatusCode.NotFound, crossSchedGet.StatusCode);

        // 5. Complete recurring schedule -> advances Jan 31 -> Feb 28 & creates linked log
        var completeRecurringResp = await userAClient.PostAsJsonAsync(
            $"/api/v1/schedules/{recurring.Id}/complete",
            new CompleteScheduleRequest(
                PerformedDate: today,
                Cost: 125000m,
                ProviderName: "ASUS Service Center",
                Notes: "Fan cleaned"));
        Assert.Equal(HttpStatusCode.OK, completeRecurringResp.StatusCode);
        var recurringCompletion =
            (await completeRecurringResp.Content.ReadFromJsonAsync<CompleteScheduleResponse>())!;
        Assert.True(recurringCompletion.Schedule.IsActive);
        Assert.Equal(new DateOnly(2026, 2, 28), recurringCompletion.Schedule.DueDate);
        Assert.Equal(recurring.Id, recurringCompletion.CreatedLog.ScheduleId);
        Assert.Equal(125000m, recurringCompletion.CreatedLog.Cost);

        // 6. Complete one-time schedule -> marks inactive; second completion returns 409 Conflict
        var completeOneTimeResp = await userAClient.PostAsJsonAsync(
            $"/api/v1/schedules/{oneTime.Id}/complete",
            new CompleteScheduleRequest(
                PerformedDate: today,
                Cost: 475000m));
        Assert.Equal(HttpStatusCode.OK, completeOneTimeResp.StatusCode);
        var oneTimeCompletion =
            (await completeOneTimeResp.Content.ReadFromJsonAsync<CompleteScheduleResponse>())!;
        Assert.False(oneTimeCompletion.Schedule.IsActive);

        var doubleCompleteResp = await userAClient.PostAsJsonAsync(
            $"/api/v1/schedules/{oneTime.Id}/complete",
            new CompleteScheduleRequest(PerformedDate: today));
        Assert.Equal(HttpStatusCode.Conflict, doubleCompleteResp.StatusCode);

        // 7. Create manual log (without scheduleId)
        var createManualLogResp = await userAClient.PostAsJsonAsync(
            "/api/v1/maintenance-logs",
            new UpsertMaintenanceLogRequest(
                AssetId: asset.Id,
                ScheduleId: null,
                Title: "Screen protector replacement",
                Description: null,
                PerformedDate: today,
                ProviderName: "Self",
                Cost: 50000m));
        Assert.Equal(HttpStatusCode.Created, createManualLogResp.StatusCode);
        var manualLog = (await createManualLogResp.Content.ReadFromJsonAsync<MaintenanceLogDto>())!;

        // Cross-user isolation on log
        var crossLogDelete = await userBClient.DeleteAsync($"/api/v1/maintenance-logs/{manualLog.Id}");
        Assert.Equal(HttpStatusCode.NotFound, crossLogDelete.StatusCode);

        // 8. Verify Dashboard Summary (1 active asset, current month cost = 125k + 475k + 50k = 650k)
        var summary = await userAClient.GetFromJsonAsync<DashboardSummaryDto>("/api/v1/dashboard/summary");
        Assert.NotNull(summary);
        Assert.Equal(1, summary.ActiveAssetCount);
        Assert.Equal(650000m, summary.CurrentMonthMaintenanceCost);

        var upcoming = await userAClient.GetFromJsonAsync<List<ScheduleDto>>("/api/v1/dashboard/upcoming");
        Assert.NotNull(upcoming);
        Assert.Single(upcoming);

        // 9. Verify Assets List search + Archive + Delete
        var listResp = await userAClient.GetFromJsonAsync<PagedResult<AssetSummaryDto>>(
            "/api/v1/assets?search=Vivobook");
        Assert.NotNull(listResp);
        Assert.Equal(1, listResp.TotalCount);

        var archiveResp = await userAClient.PatchAsJsonAsync(
            $"/api/v1/assets/{asset.Id}/archive",
            new ArchiveAssetRequest(IsArchived: true));
        Assert.Equal(HttpStatusCode.OK, archiveResp.StatusCode);

        var activeListAfterArchive = await userAClient.GetFromJsonAsync<PagedResult<AssetSummaryDto>>(
            "/api/v1/assets");
        Assert.Equal(0, activeListAfterArchive?.TotalCount);

        var deleteResp = await userAClient.DeleteAsync($"/api/v1/assets/{asset.Id}");
        Assert.Equal(HttpStatusCode.NoContent, deleteResp.StatusCode);
    }
}
