using System.ComponentModel.DataAnnotations;

namespace Caretendy.Application.Auth;

public sealed record RegisterRequest(
    [Required, StringLength(100, MinimumLength = 2)] string DisplayName,
    [Required, EmailAddress, StringLength(320)] string Email,
    [Required, StringLength(128, MinimumLength = 8)] string Password,
    [StringLength(120)] string? DeviceLabel = null);

public sealed record LoginRequest(
    [Required, EmailAddress, StringLength(320)] string Email,
    [Required, StringLength(128, MinimumLength = 1)] string Password,
    [StringLength(120)] string? DeviceLabel = null);

public sealed record RefreshRequest(
    [Required] string RefreshToken,
    [StringLength(120)] string? DeviceLabel = null);

public sealed record LogoutRequest(
    [Required] string RefreshToken);

public sealed record UserProfileDto(
    Guid Id,
    string DisplayName,
    string Email,
    string DefaultCurrency,
    DateTimeOffset CreatedAt);

public sealed record AuthResponse(
    UserProfileDto User,
    string AccessToken,
    DateTimeOffset AccessTokenExpiresAt,
    string RefreshToken,
    DateTimeOffset RefreshTokenExpiresAt);

public sealed record AuthOperationResult(
    bool Succeeded,
    AuthResponse? Data = null,
    string? ErrorCode = null,
    string? ErrorMessage = null,
    int StatusCode = 200);

public interface IAuthService
{
    Task<AuthOperationResult> RegisterAsync(RegisterRequest request, CancellationToken ct = default);
    Task<AuthOperationResult> LoginAsync(LoginRequest request, CancellationToken ct = default);
    Task<AuthOperationResult> RefreshAsync(RefreshRequest request, CancellationToken ct = default);
    Task LogoutAsync(LogoutRequest request, CancellationToken ct = default);
    Task<UserProfileDto?> GetProfileAsync(Guid userId, CancellationToken ct = default);
}
