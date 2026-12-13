# Caretendy Backend (ASP.NET Core Web API + PostgreSQL / Supabase)

## Architecture
- `Caretendy.Domain` — Entities (`User`, `RefreshToken`, `Category`, `Asset`, `MaintenanceSchedule`, `MaintenanceLog`), enums, and recurrence domain logic.
- `Caretendy.Application` — Request/response DTO contracts and service interfaces (`/api/v1`).
- `Caretendy.Infrastructure` — EF Core + Npgsql PostgreSQL `CaretendyDbContext`, snake_case configurations, 9 seeded system categories, PBKDF2 password hashing, and rotating JWT/refresh-token auth service.
- `Caretendy.Api` — ASP.NET Core controllers, Problem Details error handling, JWT Bearer auth, OpenAPI, and `/api/v1/health/*`.

## Connect to Supabase PostgreSQL (Local Development)
1. In your Supabase Dashboard, open **Project Settings → Database → Connection string** (use the **Session Pooler** or **Direct** connection details).
2. Store secrets safely with **.NET User Secrets** (never commit passwords or signing keys):
   ```powershell
   cd backend/src/Caretendy.Api
   dotnet user-secrets init
   dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Host=aws-0-<region>.pooler.supabase.com;Port=5432;Database=postgres;Username=postgres.<project-ref>;Password=<DB_PASSWORD>;SSL Mode=Require;Trust Server Certificate=true"
   dotnet user-secrets set "Jwt:SigningKey" "<RANDOM_SECRET_AT_LEAST_32_CHARS>"
   ```
3. Apply EF Core migrations to Supabase:
   ```powershell
   cd backend
   dotnet ef database update --project src/Caretendy.Infrastructure --startup-project src/Caretendy.Api
   ```
4. Run the API:
   ```powershell
   dotnet run --project src/Caretendy.Api
   ```
   OpenAPI spec (Development): `https://localhost:<port>/openapi/v1.json`
   Health endpoints: `/api/v1/health/live` and `/api/v1/health/ready`

## Running Tests
```powershell
cd backend
dotnet test Caretendy.sln
```
