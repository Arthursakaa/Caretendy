using Caretendy.Application.Auth;
using Caretendy.Domain.Entities;
using Caretendy.Infrastructure.Persistence;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace Caretendy.Infrastructure.Authentication;

public sealed class AuthService(
    CaretendyDbContext dbContext,
    IPasswordHasher<User> passwordHasher,
    TokenService tokenService) : IAuthService
{
    public async Task<AuthOperationResult> RegisterAsync(
        RegisterRequest request,
        CancellationToken ct = default)
    {
        var normalizedEmail = request.Email.Trim().ToLowerInvariant();
        var displayName = request.DisplayName.Trim();

        var exists = await dbContext.Users
            .AsNoTracking()
            .AnyAsync(u => u.Email == normalizedEmail, ct);

        if (exists)
        {
            return new AuthOperationResult(
                Succeeded: false,
                ErrorCode: "duplicate_email",
                ErrorMessage: "An account with this email already exists.",
                StatusCode: 409);
        }

        var now = DateTimeOffset.UtcNow;
        var user = new User
        {
            Id = Guid.NewGuid(),
            DisplayName = displayName,
            Email = normalizedEmail,
            PasswordHash = string.Empty,
            DefaultCurrency = "IDR",
            IsActive = true,
            CreatedAt = now,
            UpdatedAt = now
        };
        user.PasswordHash = passwordHasher.HashPassword(user, request.Password);

        var (accessToken, accessExpiresAt) = tokenService.CreateAccessToken(user, now);
        var (plainRefresh, refreshHash, refreshExpiresAt) = tokenService.CreateRefreshToken(now);

        var refreshTokenEntity = new RefreshToken
        {
            Id = Guid.NewGuid(),
            UserId = user.Id,
            TokenHash = refreshHash,
            ExpiresAt = refreshExpiresAt,
            CreatedAt = now,
            DeviceLabel = request.DeviceLabel?.Trim()
        };

        dbContext.Users.Add(user);
        dbContext.RefreshTokens.Add(refreshTokenEntity);
        await dbContext.SaveChangesAsync(ct);

        return new AuthOperationResult(
            Succeeded: true,
            StatusCode: 201,
            Data: new AuthResponse(
                ToProfileDto(user),
                accessToken,
                accessExpiresAt,
                plainRefresh,
                refreshExpiresAt));
    }

    public async Task<AuthOperationResult> LoginAsync(
        LoginRequest request,
        CancellationToken ct = default)
    {
        var normalizedEmail = request.Email.Trim().ToLowerInvariant();
        var user = await dbContext.Users
            .FirstOrDefaultAsync(u => u.Email == normalizedEmail && u.IsActive, ct);

        if (user is null)
        {
            return InvalidCredentials();
        }

        var verification = passwordHasher.VerifyHashedPassword(user, user.PasswordHash, request.Password);
        if (verification == PasswordVerificationResult.Failed)
        {
            return InvalidCredentials();
        }

        if (verification == PasswordVerificationResult.SuccessRehashNeeded)
        {
            user.PasswordHash = passwordHasher.HashPassword(user, request.Password);
            user.UpdatedAt = DateTimeOffset.UtcNow;
        }

        var now = DateTimeOffset.UtcNow;
        var (accessToken, accessExpiresAt) = tokenService.CreateAccessToken(user, now);
        var (plainRefresh, refreshHash, refreshExpiresAt) = tokenService.CreateRefreshToken(now);

        dbContext.RefreshTokens.Add(new RefreshToken
        {
            Id = Guid.NewGuid(),
            UserId = user.Id,
            TokenHash = refreshHash,
            ExpiresAt = refreshExpiresAt,
            CreatedAt = now,
            DeviceLabel = request.DeviceLabel?.Trim()
        });
        await dbContext.SaveChangesAsync(ct);

        return new AuthOperationResult(
            Succeeded: true,
            StatusCode: 200,
            Data: new AuthResponse(
                ToProfileDto(user),
                accessToken,
                accessExpiresAt,
                plainRefresh,
                refreshExpiresAt));
    }

    public async Task<AuthOperationResult> RefreshAsync(
        RefreshRequest request,
        CancellationToken ct = default)
    {
        var tokenHash = TokenService.HashToken(request.RefreshToken);
        var now = DateTimeOffset.UtcNow;

        var existingToken = await dbContext.RefreshTokens
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.TokenHash == tokenHash, ct);

        if (existingToken is null || !existingToken.IsActive(now) || existingToken.User is null || !existingToken.User.IsActive)
        {
            return new AuthOperationResult(
                Succeeded: false,
                ErrorCode: "invalid_refresh_token",
                ErrorMessage: "Session expired or invalid. Please sign in again.",
                StatusCode: 401);
        }

        var user = existingToken.User;
        var (accessToken, accessExpiresAt) = tokenService.CreateAccessToken(user, now);
        var (plainRefresh, nextHash, refreshExpiresAt) = tokenService.CreateRefreshToken(now);

        var replacement = new RefreshToken
        {
            Id = Guid.NewGuid(),
            UserId = user.Id,
            TokenHash = nextHash,
            ExpiresAt = refreshExpiresAt,
            CreatedAt = now,
            DeviceLabel = request.DeviceLabel?.Trim() ?? existingToken.DeviceLabel
        };

        existingToken.RevokedAt = now;
        existingToken.ReplacedByTokenId = replacement.Id;

        dbContext.RefreshTokens.Add(replacement);
        await dbContext.SaveChangesAsync(ct);

        return new AuthOperationResult(
            Succeeded: true,
            StatusCode: 200,
            Data: new AuthResponse(
                ToProfileDto(user),
                accessToken,
                accessExpiresAt,
                plainRefresh,
                refreshExpiresAt));
    }

    public async Task LogoutAsync(LogoutRequest request, CancellationToken ct = default)
    {
        var tokenHash = TokenService.HashToken(request.RefreshToken);
        var existingToken = await dbContext.RefreshTokens
            .FirstOrDefaultAsync(t => t.TokenHash == tokenHash && t.RevokedAt == null, ct);

        if (existingToken is null)
        {
            return;
        }

        existingToken.RevokedAt = DateTimeOffset.UtcNow;
        await dbContext.SaveChangesAsync(ct);
    }

    public async Task<UserProfileDto?> GetProfileAsync(Guid userId, CancellationToken ct = default)
    {
        var user = await dbContext.Users
            .AsNoTracking()
            .FirstOrDefaultAsync(u => u.Id == userId && u.IsActive, ct);

        return user is null ? null : ToProfileDto(user);
    }

    private static AuthOperationResult InvalidCredentials() =>
        new(
            Succeeded: false,
            ErrorCode: "invalid_credentials",
            ErrorMessage: "Invalid email or password.",
            StatusCode: 401);

    private static UserProfileDto ToProfileDto(User user) =>
        new(user.Id, user.DisplayName, user.Email, user.DefaultCurrency, user.CreatedAt);
}
