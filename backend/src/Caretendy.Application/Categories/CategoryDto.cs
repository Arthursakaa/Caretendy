namespace Caretendy.Application.Categories;

public sealed record CategoryDto(
    Guid Id,
    string Name,
    string Slug,
    string IconKey,
    bool IsSystem,
    int SortOrder);
