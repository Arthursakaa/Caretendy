using Caretendy.Domain.Entities;
using Caretendy.Domain.Enums;
using Caretendy.Infrastructure.Persistence.Seed;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace Caretendy.Infrastructure.Persistence.Configurations;

internal sealed class UserConfiguration : IEntityTypeConfiguration<User>
{
    public void Configure(EntityTypeBuilder<User> builder)
    {
        builder.ToTable("users");
        builder.HasKey(u => u.Id);

        builder.Property(u => u.Id).HasColumnName("id");
        builder.Property(u => u.DisplayName).HasColumnName("display_name").HasMaxLength(100).IsRequired();
        builder.Property(u => u.Email).HasColumnName("email").HasMaxLength(320).IsRequired();
        builder.Property(u => u.PasswordHash).HasColumnName("password_hash").IsRequired();
        builder.Property(u => u.DefaultCurrency).HasColumnName("default_currency").HasMaxLength(3).HasDefaultValue("IDR").IsRequired();
        builder.Property(u => u.IsActive).HasColumnName("is_active").HasDefaultValue(true).IsRequired();
        builder.Property(u => u.CreatedAt).HasColumnName("created_at").IsRequired();
        builder.Property(u => u.UpdatedAt).HasColumnName("updated_at").IsRequired();

        builder.HasIndex(u => u.Email).IsUnique().HasDatabaseName("ix_users_email");
    }
}

internal sealed class RefreshTokenConfiguration : IEntityTypeConfiguration<RefreshToken>
{
    public void Configure(EntityTypeBuilder<RefreshToken> builder)
    {
        builder.ToTable("refresh_tokens");
        builder.HasKey(t => t.Id);

        builder.Property(t => t.Id).HasColumnName("id");
        builder.Property(t => t.UserId).HasColumnName("user_id").IsRequired();
        builder.Property(t => t.TokenHash).HasColumnName("token_hash").IsRequired();
        builder.Property(t => t.ExpiresAt).HasColumnName("expires_at").IsRequired();
        builder.Property(t => t.CreatedAt).HasColumnName("created_at").IsRequired();
        builder.Property(t => t.RevokedAt).HasColumnName("revoked_at");
        builder.Property(t => t.ReplacedByTokenId).HasColumnName("replaced_by_token_id");
        builder.Property(t => t.DeviceLabel).HasColumnName("device_label").HasMaxLength(120);

        builder.HasIndex(t => t.TokenHash).IsUnique().HasDatabaseName("ix_refresh_tokens_token_hash");
        builder.HasIndex(t => t.UserId).HasDatabaseName("ix_refresh_tokens_user_id");

        builder.HasOne(t => t.User)
            .WithMany(u => u.RefreshTokens)
            .HasForeignKey(t => t.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(t => t.ReplacedByToken)
            .WithMany()
            .HasForeignKey(t => t.ReplacedByTokenId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}

internal sealed class CategoryConfiguration : IEntityTypeConfiguration<Category>
{
    public void Configure(EntityTypeBuilder<Category> builder)
    {
        builder.ToTable("categories");
        builder.HasKey(c => c.Id);

        builder.Property(c => c.Id).HasColumnName("id");
        builder.Property(c => c.Name).HasColumnName("name").HasMaxLength(80).IsRequired();
        builder.Property(c => c.Slug).HasColumnName("slug").HasMaxLength(80).IsRequired();
        builder.Property(c => c.IconKey).HasColumnName("icon_key").HasMaxLength(60).IsRequired();
        builder.Property(c => c.IsSystem).HasColumnName("is_system").HasDefaultValue(true).IsRequired();
        builder.Property(c => c.SortOrder).HasColumnName("sort_order").IsRequired();

        builder.HasIndex(c => c.Slug).IsUnique().HasDatabaseName("ix_categories_slug");

        builder.HasData(SystemCategoriesSeed.Categories);
    }
}

internal sealed class AssetConfiguration : IEntityTypeConfiguration<Asset>
{
    public void Configure(EntityTypeBuilder<Asset> builder)
    {
        builder.ToTable("assets", t =>
        {
            t.HasCheckConstraint("ck_assets_purchase_price_non_negative", "purchase_price IS NULL OR purchase_price >= 0");
        });
        builder.HasKey(a => a.Id);

        builder.Property(a => a.Id).HasColumnName("id");
        builder.Property(a => a.UserId).HasColumnName("user_id").IsRequired();
        builder.Property(a => a.CategoryId).HasColumnName("category_id").IsRequired();
        builder.Property(a => a.Name).HasColumnName("name").HasMaxLength(120).IsRequired();
        builder.Property(a => a.Description).HasColumnName("description").HasMaxLength(1000);
        builder.Property(a => a.Brand).HasColumnName("brand").HasMaxLength(100);
        builder.Property(a => a.Model).HasColumnName("model").HasMaxLength(100);
        builder.Property(a => a.SerialNumber).HasColumnName("serial_number").HasMaxLength(150);
        builder.Property(a => a.PurchaseDate).HasColumnName("purchase_date");
        builder.Property(a => a.PurchasePrice).HasColumnName("purchase_price").HasPrecision(12, 2);
        builder.Property(a => a.WarrantyExpiryDate).HasColumnName("warranty_expiry_date");
        builder.Property(a => a.LocationNote).HasColumnName("location_note").HasMaxLength(200);
        builder.Property(a => a.CurrencyCode).HasColumnName("currency_code").HasMaxLength(3).HasDefaultValue("IDR").IsRequired();
        builder.Property(a => a.IsArchived).HasColumnName("is_archived").HasDefaultValue(false).IsRequired();
        builder.Property(a => a.CreatedAt).HasColumnName("created_at").IsRequired();
        builder.Property(a => a.UpdatedAt).HasColumnName("updated_at").IsRequired();

        builder.HasIndex(a => new { a.UserId, a.IsArchived, a.CreatedAt }).HasDatabaseName("ix_assets_user_archived_created");
        builder.HasIndex(a => new { a.UserId, a.Name }).HasDatabaseName("ix_assets_user_name");
        builder.HasIndex(a => new { a.UserId, a.CategoryId }).HasDatabaseName("ix_assets_user_category");

        builder.HasOne(a => a.User)
            .WithMany(u => u.Assets)
            .HasForeignKey(a => a.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(a => a.Category)
            .WithMany(c => c.Assets)
            .HasForeignKey(a => a.CategoryId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}

internal sealed class MaintenanceScheduleConfiguration : IEntityTypeConfiguration<MaintenanceSchedule>
{
    public void Configure(EntityTypeBuilder<MaintenanceSchedule> builder)
    {
        builder.ToTable("maintenance_schedules", t =>
        {
            t.HasCheckConstraint("ck_schedules_interval_positive", "recurrence_interval >= 1");
            t.HasCheckConstraint("ck_schedules_estimated_cost_non_negative", "estimated_cost IS NULL OR estimated_cost >= 0");
            t.HasCheckConstraint("ck_schedules_reminder_non_negative", "reminder_days_before IS NULL OR reminder_days_before >= 0");
        });
        builder.HasKey(s => s.Id);

        builder.Property(s => s.Id).HasColumnName("id");
        builder.Property(s => s.UserId).HasColumnName("user_id").IsRequired();
        builder.Property(s => s.AssetId).HasColumnName("asset_id").IsRequired();
        builder.Property(s => s.Title).HasColumnName("title").HasMaxLength(120).IsRequired();
        builder.Property(s => s.Description).HasColumnName("description").HasMaxLength(1000);
        builder.Property(s => s.DueDate).HasColumnName("due_date").IsRequired();
        builder.Property(s => s.RecurrenceType)
            .HasColumnName("recurrence_type")
            .HasMaxLength(20)
            .HasConversion(
                v => v.ToString().ToLowerInvariant(),
                v => Enum.Parse<RecurrenceType>(v, true))
            .IsRequired();
        builder.Property(s => s.RecurrenceInterval).HasColumnName("recurrence_interval").HasDefaultValue(1).IsRequired();
        builder.Property(s => s.EstimatedCost).HasColumnName("estimated_cost").HasPrecision(12, 2);
        builder.Property(s => s.CurrencyCode).HasColumnName("currency_code").HasMaxLength(3).HasDefaultValue("IDR").IsRequired();
        builder.Property(s => s.ReminderDaysBefore).HasColumnName("reminder_days_before");
        builder.Property(s => s.IsActive).HasColumnName("is_active").HasDefaultValue(true).IsRequired();
        builder.Property(s => s.CompletedAt).HasColumnName("completed_at");
        builder.Property(s => s.CreatedAt).HasColumnName("created_at").IsRequired();
        builder.Property(s => s.UpdatedAt).HasColumnName("updated_at").IsRequired();

        builder.HasIndex(s => new { s.UserId, s.IsActive, s.DueDate }).HasDatabaseName("ix_schedules_user_active_due");
        builder.HasIndex(s => new { s.AssetId, s.DueDate }).HasDatabaseName("ix_schedules_asset_due");

        builder.HasOne(s => s.User)
            .WithMany(u => u.MaintenanceSchedules)
            .HasForeignKey(s => s.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(s => s.Asset)
            .WithMany(a => a.MaintenanceSchedules)
            .HasForeignKey(s => s.AssetId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}

internal sealed class MaintenanceLogConfiguration : IEntityTypeConfiguration<MaintenanceLog>
{
    public void Configure(EntityTypeBuilder<MaintenanceLog> builder)
    {
        builder.ToTable("maintenance_logs", t =>
        {
            t.HasCheckConstraint("ck_logs_cost_non_negative", "cost IS NULL OR cost >= 0");
        });
        builder.HasKey(l => l.Id);

        builder.Property(l => l.Id).HasColumnName("id");
        builder.Property(l => l.UserId).HasColumnName("user_id").IsRequired();
        builder.Property(l => l.AssetId).HasColumnName("asset_id").IsRequired();
        builder.Property(l => l.ScheduleId).HasColumnName("schedule_id");
        builder.Property(l => l.Title).HasColumnName("title").HasMaxLength(120).IsRequired();
        builder.Property(l => l.Description).HasColumnName("description").HasMaxLength(1000);
        builder.Property(l => l.PerformedDate).HasColumnName("performed_date").IsRequired();
        builder.Property(l => l.ProviderName).HasColumnName("provider_name").HasMaxLength(120);
        builder.Property(l => l.Cost).HasColumnName("cost").HasPrecision(12, 2);
        builder.Property(l => l.CurrencyCode).HasColumnName("currency_code").HasMaxLength(3).HasDefaultValue("IDR").IsRequired();
        builder.Property(l => l.Notes).HasColumnName("notes").HasMaxLength(2000);
        builder.Property(l => l.CreatedAt).HasColumnName("created_at").IsRequired();
        builder.Property(l => l.UpdatedAt).HasColumnName("updated_at").IsRequired();

        builder.HasIndex(l => new { l.UserId, l.PerformedDate })
            .IsDescending(false, true)
            .HasDatabaseName("ix_logs_user_performed_desc");
        builder.HasIndex(l => new { l.AssetId, l.PerformedDate })
            .IsDescending(false, true)
            .HasDatabaseName("ix_logs_asset_performed_desc");
        builder.HasIndex(l => l.ScheduleId).HasDatabaseName("ix_logs_schedule_id");

        builder.HasOne(l => l.User)
            .WithMany(u => u.MaintenanceLogs)
            .HasForeignKey(l => l.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(l => l.Asset)
            .WithMany(a => a.MaintenanceLogs)
            .HasForeignKey(l => l.AssetId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(l => l.Schedule)
            .WithMany(s => s.MaintenanceLogs)
            .HasForeignKey(l => l.ScheduleId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
