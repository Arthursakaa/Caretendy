using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using Caretendy.Application.Auth;
using Caretendy.Application.Categories;
using Caretendy.Infrastructure.Persistence;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace Caretendy.IntegrationTests;

public sealed class CaretendyApiFactory : WebApplicationFactory<Program>
{
    private readonly string _databaseName = $"CaretendyTestDb_{Guid.NewGuid():N}";

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseEnvironment("Development");
        builder.ConfigureAppConfiguration((_, config) =>
        {
            config.AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["ConnectionStrings:DefaultConnection"] = "Host=localhost;Database=unused",
                ["Jwt:Issuer"] = "Caretendy.Api.Test",
                ["Jwt:Audience"] = "Caretendy.Mobile.Test",
                ["Jwt:SigningKey"] = "CaretendyTestSigningKey_AtLeast32CharactersLong_2026!",
                ["Jwt:AccessTokenMinutes"] = "15",
                ["Jwt:RefreshTokenDays"] = "30"
            });
        });

        builder.ConfigureServices(services =>
        {
            services.RemoveAll<IDbContextOptionsConfiguration<CaretendyDbContext>>();
            services.RemoveAll<DbContextOptions<CaretendyDbContext>>();
            services.RemoveAll<CaretendyDbContext>();

            services.AddDbContext<CaretendyDbContext>(options =>
                options.UseInMemoryDatabase(_databaseName));

            using var scope = services.BuildServiceProvider().CreateScope();
            var db = scope.ServiceProvider.GetRequiredService<CaretendyDbContext>();
            db.Database.EnsureCreated();
        });
    }
}

public sealed class AuthAndHealthEndpointsTests(CaretendyApiFactory factory)
    : IClassFixture<CaretendyApiFactory>
{
    private readonly HttpClient _client = factory.CreateClient();

    [Fact]
    public async Task HealthEndpoints_ReturnOk()
    {
        var liveResponse = await _client.GetAsync("/api/v1/health/live");
        var readyResponse = await _client.GetAsync("/api/v1/health/ready");

        Assert.Equal(HttpStatusCode.OK, liveResponse.StatusCode);
        Assert.Equal(HttpStatusCode.OK, readyResponse.StatusCode);
    }

    [Fact]
    public async Task AuthLifecycle_RegisterMeCategoriesRefreshLogoutLogin()
    {
        var email = $"arthur.{Guid.NewGuid():N}@caretendy.app";
        const string password = "CarePassword123!";

        // 1. Register
        var registerResp = await _client.PostAsJsonAsync(
            "/api/v1/auth/register",
            new RegisterRequest("Arthur Saka", email, password, "Pixel Emulator"));

        Assert.Equal(HttpStatusCode.Created, registerResp.StatusCode);
        var registered = await registerResp.Content.ReadFromJsonAsync<AuthResponse>();
        Assert.NotNull(registered);
        Assert.Equal("Arthur Saka", registered.User.DisplayName);
        Assert.Equal(email, registered.User.Email);
        Assert.False(string.IsNullOrWhiteSpace(registered.AccessToken));
        Assert.False(string.IsNullOrWhiteSpace(registered.RefreshToken));

        // 2. Duplicate register -> 409 Conflict
        var dupResp = await _client.PostAsJsonAsync(
            "/api/v1/auth/register",
            new RegisterRequest("Arthur Duplicate", email, password));
        Assert.Equal(HttpStatusCode.Conflict, dupResp.StatusCode);

        // 3. Protected /auth/me with Bearer token
        var meRequest = new HttpRequestMessage(HttpMethod.Get, "/api/v1/auth/me");
        meRequest.Headers.Authorization = new AuthenticationHeaderValue("Bearer", registered.AccessToken);
        var meResp = await _client.SendAsync(meRequest);
        Assert.Equal(HttpStatusCode.OK, meResp.StatusCode);
        var profile = await meResp.Content.ReadFromJsonAsync<UserProfileDto>();
        Assert.Equal(registered.User.Id, profile?.Id);

        // 4. Protected /categories returns all 9 seeded system categories
        var catRequest = new HttpRequestMessage(HttpMethod.Get, "/api/v1/categories");
        catRequest.Headers.Authorization = new AuthenticationHeaderValue("Bearer", registered.AccessToken);
        var catResp = await _client.SendAsync(catRequest);
        Assert.Equal(HttpStatusCode.OK, catResp.StatusCode);
        var categories = await catResp.Content.ReadFromJsonAsync<List<CategoryDto>>();
        Assert.NotNull(categories);
        Assert.Equal(9, categories.Count);

        // 5. Refresh rotates token & revokes old token
        var refreshResp = await _client.PostAsJsonAsync(
            "/api/v1/auth/refresh",
            new RefreshRequest(registered.RefreshToken));
        Assert.Equal(HttpStatusCode.OK, refreshResp.StatusCode);
        var refreshed = await refreshResp.Content.ReadFromJsonAsync<AuthResponse>();
        Assert.NotNull(refreshed);
        Assert.NotEqual(registered.RefreshToken, refreshed.RefreshToken);

        // Reusing revoked refresh token -> 401
        var reuseResp = await _client.PostAsJsonAsync(
            "/api/v1/auth/refresh",
            new RefreshRequest(registered.RefreshToken));
        Assert.Equal(HttpStatusCode.Unauthorized, reuseResp.StatusCode);

        // 6. Logout revokes new refresh token
        var logoutResp = await _client.PostAsJsonAsync(
            "/api/v1/auth/logout",
            new LogoutRequest(refreshed.RefreshToken));
        Assert.Equal(HttpStatusCode.NoContent, logoutResp.StatusCode);

        var afterLogoutRefresh = await _client.PostAsJsonAsync(
            "/api/v1/auth/refresh",
            new RefreshRequest(refreshed.RefreshToken));
        Assert.Equal(HttpStatusCode.Unauthorized, afterLogoutRefresh.StatusCode);

        // 7. Login with invalid vs valid password
        var badLogin = await _client.PostAsJsonAsync(
            "/api/v1/auth/login",
            new LoginRequest(email, "WrongPassword!"));
        Assert.Equal(HttpStatusCode.Unauthorized, badLogin.StatusCode);

        var goodLogin = await _client.PostAsJsonAsync(
            "/api/v1/auth/login",
            new LoginRequest(email, password));
        Assert.Equal(HttpStatusCode.OK, goodLogin.StatusCode);
    }
}
