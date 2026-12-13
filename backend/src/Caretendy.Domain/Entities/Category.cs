namespace Caretendy.Domain.Entities;

public sealed class Category
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public required string Name { get; set; }
    public required string Slug { get; set; }
    public required string IconKey { get; set; }
    public bool IsSystem { get; set; } = true;
    public int SortOrder { get; set; }

    public ICollection<Asset> Assets { get; set; } = [];
}
