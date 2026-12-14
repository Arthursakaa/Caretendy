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

## Deploy to Cloud (Back4App Containers / Zeabur — Free, No Credit Card)
`backend/Dockerfile` binds dynamically to `$PORT` (default `8080`) with Workstation GC (`DOTNET_gcServer=0`) so it runs smoothly inside 256–512 MB free containers while connecting outbound to Supabase PostgreSQL (Session Pooler, port `5432`).

### Option 1: Back4App Containers (No Credit Card)
1. Push your repository to GitHub (`git push origin main`).
2. Sign in to [back4app.com](https://www.back4app.com) with GitHub (no credit card required) and create a new **Containers** app connected to your repo.
3. Set **Root Directory** to `backend`.
4. Add Environment Variables:
   - `ASPNETCORE_ENVIRONMENT` = `Production`
   - `HttpsRedirection__Enabled` = `false`
   - `Jwt__Issuer` = `Caretendy.Api`
   - `Jwt__Audience` = `Caretendy.Mobile`
   - `Jwt__SigningKey` = `<32+ char random secret>`
   - `ConnectionStrings__DefaultConnection` = `<Supabase Session Pooler Npgsql string>`
5. Deploy and verify `https://<your-app>.containers.back4app.com/api/v1/health/ready` returns `{"status":"ready"}`.

### Option 2: Zeabur (No Credit Card, 512 MB Free)
1. Sign in at [zeabur.com](https://zeabur.com) with GitHub.
2. Add Service → **Git** → select your repository and set root directory / Dockerfile path to `backend/Dockerfile`, then set the same 6 Environment Variables above and bind a public `.zeabur.app` domain on port `8080`.

### Build Release Android APK
```powershell
cd mobile
flutter build apk --release
```
*(The app defaults `API_BASE_URL` to the live SnapDeploy cloud backend `https://caretendy-d11c5.containers.snapdeploy.app`. Pass `--dart-define=API_BASE_URL=https://<your-cloud-api-domain>` to override.)*




