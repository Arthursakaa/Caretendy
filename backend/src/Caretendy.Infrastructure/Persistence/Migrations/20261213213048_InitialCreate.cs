using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Caretendy.Infrastructure.Persistence.Migrations;

/// <inheritdoc />
public partial class _20261213213048_InitialCreate : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.CreateTable(
            name: "categories",
            columns: table => new
            {
                id = table.Column<Guid>(type: "uuid", nullable: false),
                name = table.Column<string>(type: "character varying(80)", maxLength: 80, nullable: false),
                slug = table.Column<string>(type: "character varying(80)", maxLength: 80, nullable: false),
                icon_key = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                is_system = table.Column<bool>(type: "boolean", nullable: false, defaultValue: true),
                sort_order = table.Column<int>(type: "integer", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_categories", x => x.id);
            });

        migrationBuilder.CreateTable(
            name: "users",
            columns: table => new
            {
                id = table.Column<Guid>(type: "uuid", nullable: false),
                display_name = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                email = table.Column<string>(type: "character varying(320)", maxLength: 320, nullable: false),
                password_hash = table.Column<string>(type: "text", nullable: false),
                default_currency = table.Column<string>(type: "character varying(3)", maxLength: 3, nullable: false, defaultValue: "IDR"),
                is_active = table.Column<bool>(type: "boolean", nullable: false, defaultValue: true),
                created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                updated_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_users", x => x.id);
            });

        migrationBuilder.CreateTable(
            name: "assets",
            columns: table => new
            {
                id = table.Column<Guid>(type: "uuid", nullable: false),
                user_id = table.Column<Guid>(type: "uuid", nullable: false),
                category_id = table.Column<Guid>(type: "uuid", nullable: false),
                name = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: false),
                description = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: true),
                brand = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                model = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                serial_number = table.Column<string>(type: "character varying(150)", maxLength: 150, nullable: true),
                purchase_date = table.Column<DateOnly>(type: "date", nullable: true),
                purchase_price = table.Column<decimal>(type: "numeric(12,2)", precision: 12, scale: 2, nullable: true),
                warranty_expiry_date = table.Column<DateOnly>(type: "date", nullable: true),
                location_note = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: true),
                currency_code = table.Column<string>(type: "character varying(3)", maxLength: 3, nullable: false, defaultValue: "IDR"),
                is_archived = table.Column<bool>(type: "boolean", nullable: false, defaultValue: false),
                created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                updated_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_assets", x => x.id);
                table.CheckConstraint("ck_assets_purchase_price_non_negative", "purchase_price IS NULL OR purchase_price >= 0");
                table.ForeignKey(
                    name: "FK_assets_categories_category_id",
                    column: x => x.category_id,
                    principalTable: "categories",
                    principalColumn: "id",
                    onDelete: ReferentialAction.Restrict);
                table.ForeignKey(
                    name: "FK_assets_users_user_id",
                    column: x => x.user_id,
                    principalTable: "users",
                    principalColumn: "id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "refresh_tokens",
            columns: table => new
            {
                id = table.Column<Guid>(type: "uuid", nullable: false),
                user_id = table.Column<Guid>(type: "uuid", nullable: false),
                token_hash = table.Column<string>(type: "text", nullable: false),
                expires_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                revoked_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true),
                replaced_by_token_id = table.Column<Guid>(type: "uuid", nullable: true),
                device_label = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_refresh_tokens", x => x.id);
                table.ForeignKey(
                    name: "FK_refresh_tokens_refresh_tokens_replaced_by_token_id",
                    column: x => x.replaced_by_token_id,
                    principalTable: "refresh_tokens",
                    principalColumn: "id",
                    onDelete: ReferentialAction.SetNull);
                table.ForeignKey(
                    name: "FK_refresh_tokens_users_user_id",
                    column: x => x.user_id,
                    principalTable: "users",
                    principalColumn: "id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "maintenance_schedules",
            columns: table => new
            {
                id = table.Column<Guid>(type: "uuid", nullable: false),
                user_id = table.Column<Guid>(type: "uuid", nullable: false),
                asset_id = table.Column<Guid>(type: "uuid", nullable: false),
                title = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: false),
                description = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: true),
                due_date = table.Column<DateOnly>(type: "date", nullable: false),
                recurrence_type = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                recurrence_interval = table.Column<int>(type: "integer", nullable: false, defaultValue: 1),
                estimated_cost = table.Column<decimal>(type: "numeric(12,2)", precision: 12, scale: 2, nullable: true),
                currency_code = table.Column<string>(type: "character varying(3)", maxLength: 3, nullable: false, defaultValue: "IDR"),
                reminder_days_before = table.Column<int>(type: "integer", nullable: true),
                is_active = table.Column<bool>(type: "boolean", nullable: false, defaultValue: true),
                completed_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true),
                created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                updated_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_maintenance_schedules", x => x.id);
                table.CheckConstraint("ck_schedules_estimated_cost_non_negative", "estimated_cost IS NULL OR estimated_cost >= 0");
                table.CheckConstraint("ck_schedules_interval_positive", "recurrence_interval >= 1");
                table.CheckConstraint("ck_schedules_reminder_non_negative", "reminder_days_before IS NULL OR reminder_days_before >= 0");
                table.ForeignKey(
                    name: "FK_maintenance_schedules_assets_asset_id",
                    column: x => x.asset_id,
                    principalTable: "assets",
                    principalColumn: "id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_maintenance_schedules_users_user_id",
                    column: x => x.user_id,
                    principalTable: "users",
                    principalColumn: "id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "maintenance_logs",
            columns: table => new
            {
                id = table.Column<Guid>(type: "uuid", nullable: false),
                user_id = table.Column<Guid>(type: "uuid", nullable: false),
                asset_id = table.Column<Guid>(type: "uuid", nullable: false),
                schedule_id = table.Column<Guid>(type: "uuid", nullable: true),
                title = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: false),
                description = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: true),
                performed_date = table.Column<DateOnly>(type: "date", nullable: false),
                provider_name = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: true),
                cost = table.Column<decimal>(type: "numeric(12,2)", precision: 12, scale: 2, nullable: true),
                currency_code = table.Column<string>(type: "character varying(3)", maxLength: 3, nullable: false, defaultValue: "IDR"),
                notes = table.Column<string>(type: "character varying(2000)", maxLength: 2000, nullable: true),
                created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                updated_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_maintenance_logs", x => x.id);
                table.CheckConstraint("ck_logs_cost_non_negative", "cost IS NULL OR cost >= 0");
                table.ForeignKey(
                    name: "FK_maintenance_logs_assets_asset_id",
                    column: x => x.asset_id,
                    principalTable: "assets",
                    principalColumn: "id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_maintenance_logs_maintenance_schedules_schedule_id",
                    column: x => x.schedule_id,
                    principalTable: "maintenance_schedules",
                    principalColumn: "id",
                    onDelete: ReferentialAction.SetNull);
                table.ForeignKey(
                    name: "FK_maintenance_logs_users_user_id",
                    column: x => x.user_id,
                    principalTable: "users",
                    principalColumn: "id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.InsertData(
            table: "categories",
            columns: new[] { "id", "icon_key", "is_system", "name", "slug", "sort_order" },
            values: new object[,]
            {
                { new Guid("11111111-1111-1111-1111-111111111101"), "cat_electronics", true, "Electronics", "electronics", 1 },
                { new Guid("11111111-1111-1111-1111-111111111102"), "cat_appliances", true, "Home Appliances", "home-appliances", 2 },
                { new Guid("11111111-1111-1111-1111-111111111103"), "cat_vehicles", true, "Vehicles", "vehicles", 3 },
                { new Guid("11111111-1111-1111-1111-111111111104"), "cat_furniture", true, "Furniture", "furniture", 4 },
                { new Guid("11111111-1111-1111-1111-111111111105"), "cat_tools", true, "Tools & Equipment", "tools-equipment", 5 },
                { new Guid("11111111-1111-1111-1111-111111111106"), "cat_personal_items", true, "Personal Items", "personal-items", 6 },
                { new Guid("11111111-1111-1111-1111-111111111107"), "cat_sports", true, "Sports & Outdoor", "sports-outdoor", 7 },
                { new Guid("11111111-1111-1111-1111-111111111108"), "cat_musical_instruments", true, "Musical Instruments", "musical-instruments", 8 },
                { new Guid("11111111-1111-1111-1111-111111111109"), "cat_other", true, "Other", "other", 9 }
            });

        migrationBuilder.CreateIndex(
            name: "IX_assets_category_id",
            table: "assets",
            column: "category_id");

        migrationBuilder.CreateIndex(
            name: "ix_assets_user_archived_created",
            table: "assets",
            columns: new[] { "user_id", "is_archived", "created_at" });

        migrationBuilder.CreateIndex(
            name: "ix_assets_user_category",
            table: "assets",
            columns: new[] { "user_id", "category_id" });

        migrationBuilder.CreateIndex(
            name: "ix_assets_user_name",
            table: "assets",
            columns: new[] { "user_id", "name" });

        migrationBuilder.CreateIndex(
            name: "ix_categories_slug",
            table: "categories",
            column: "slug",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "ix_logs_asset_performed_desc",
            table: "maintenance_logs",
            columns: new[] { "asset_id", "performed_date" },
            descending: new[] { false, true });

        migrationBuilder.CreateIndex(
            name: "ix_logs_schedule_id",
            table: "maintenance_logs",
            column: "schedule_id");

        migrationBuilder.CreateIndex(
            name: "ix_logs_user_performed_desc",
            table: "maintenance_logs",
            columns: new[] { "user_id", "performed_date" },
            descending: new[] { false, true });

        migrationBuilder.CreateIndex(
            name: "ix_schedules_asset_due",
            table: "maintenance_schedules",
            columns: new[] { "asset_id", "due_date" });

        migrationBuilder.CreateIndex(
            name: "ix_schedules_user_active_due",
            table: "maintenance_schedules",
            columns: new[] { "user_id", "is_active", "due_date" });

        migrationBuilder.CreateIndex(
            name: "IX_refresh_tokens_replaced_by_token_id",
            table: "refresh_tokens",
            column: "replaced_by_token_id");

        migrationBuilder.CreateIndex(
            name: "ix_refresh_tokens_token_hash",
            table: "refresh_tokens",
            column: "token_hash",
            unique: true);

        migrationBuilder.CreateIndex(
            name: "ix_refresh_tokens_user_id",
            table: "refresh_tokens",
            column: "user_id");

        migrationBuilder.CreateIndex(
            name: "ix_users_email",
            table: "users",
            column: "email",
            unique: true);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropTable(
            name: "maintenance_logs");

        migrationBuilder.DropTable(
            name: "refresh_tokens");

        migrationBuilder.DropTable(
            name: "maintenance_schedules");

        migrationBuilder.DropTable(
            name: "assets");

        migrationBuilder.DropTable(
            name: "categories");

        migrationBuilder.DropTable(
            name: "users");
    }
}
