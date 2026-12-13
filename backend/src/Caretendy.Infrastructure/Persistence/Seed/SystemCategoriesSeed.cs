using Caretendy.Domain.Entities;

namespace Caretendy.Infrastructure.Persistence.Seed;

/// <summary>
/// Deterministic, idempotent seed data for Caretendy's 9 system categories
/// (<c>DATABASE_SCHEMA.md</c> §7).
/// </summary>
public static class SystemCategoriesSeed
{
    public static readonly IReadOnlyList<Category> Categories =
    [
        new()
        {
            Id = Guid.Parse("11111111-1111-1111-1111-111111111101"),
            Name = "Electronics",
            Slug = "electronics",
            IconKey = "cat_electronics",
            IsSystem = true,
            SortOrder = 1
        },
        new()
        {
            Id = Guid.Parse("11111111-1111-1111-1111-111111111102"),
            Name = "Home Appliances",
            Slug = "home-appliances",
            IconKey = "cat_appliances",
            IsSystem = true,
            SortOrder = 2
        },
        new()
        {
            Id = Guid.Parse("11111111-1111-1111-1111-111111111103"),
            Name = "Vehicles",
            Slug = "vehicles",
            IconKey = "cat_vehicles",
            IsSystem = true,
            SortOrder = 3
        },
        new()
        {
            Id = Guid.Parse("11111111-1111-1111-1111-111111111104"),
            Name = "Furniture",
            Slug = "furniture",
            IconKey = "cat_furniture",
            IsSystem = true,
            SortOrder = 4
        },
        new()
        {
            Id = Guid.Parse("11111111-1111-1111-1111-111111111105"),
            Name = "Tools & Equipment",
            Slug = "tools-equipment",
            IconKey = "cat_tools",
            IsSystem = true,
            SortOrder = 5
        },
        new()
        {
            Id = Guid.Parse("11111111-1111-1111-1111-111111111106"),
            Name = "Personal Items",
            Slug = "personal-items",
            IconKey = "cat_personal_items",
            IsSystem = true,
            SortOrder = 6
        },
        new()
        {
            Id = Guid.Parse("11111111-1111-1111-1111-111111111107"),
            Name = "Sports & Outdoor",
            Slug = "sports-outdoor",
            IconKey = "cat_sports",
            IsSystem = true,
            SortOrder = 7
        },
        new()
        {
            Id = Guid.Parse("11111111-1111-1111-1111-111111111108"),
            Name = "Musical Instruments",
            Slug = "musical-instruments",
            IconKey = "cat_musical_instruments",
            IsSystem = true,
            SortOrder = 8
        },
        new()
        {
            Id = Guid.Parse("11111111-1111-1111-1111-111111111109"),
            Name = "Other",
            Slug = "other",
            IconKey = "cat_other",
            IsSystem = true,
            SortOrder = 9
        }
    ];
}
