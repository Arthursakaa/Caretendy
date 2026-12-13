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

## Deploy to Cloud (Hugging Face Spaces — Free, No Credit Card)
The repository includes `backend/Dockerfile`, `backend/SPACE_README.md`, and `.github/workflows/deploy-backend-hf.yml` for deploying to Hugging Face Spaces (`Docker` SDK, 2 vCPU / 16 GB RAM free, no credit card required).

1. Create a Space at `https://huggingface.co/new-space` with **Space SDK: Docker (Blank)** (e.g., `caretendy-api`).
2. In your Space **Settings → Variables and secrets**, add Secrets:
   - `ConnectionStrings__DefaultConnection` = `<Supabase Session Pooler Npgsql string>`
   - `Jwt__SigningKey` = `<32+ char random secret>`
   And Variables:
   - `ASPNETCORE_ENVIRONMENT` = `Production`
   - `HttpsRedirection__Enabled` = `false`
   - `Jwt__Issuer` = `Caretendy.Api`
   - `Jwt__Audience` = `Caretendy.Mobile`
3. Add `HF_TOKEN` (GitHub Repository Secret, Hugging Face Write token) and `HF_SPACE_ID` (GitHub Repository Variable, e.g. `<hf-username>/caretendy-api`), then run the **Deploy Caretendy API to Hugging Face Spaces** workflow in GitHub Actions.
4. Once Running, verify `https://<hf-username>-caretendy-api.hf.space/api/v1/health/ready` returns `{"status":"ready"}`, then build the Android APK with:
   ```powershell
   cd mobile/caretendy_app
   flutter build apk --release --dart-define=API_BASE_URL=https://<hf-username>-caretendy-api.hf.space
   ```



