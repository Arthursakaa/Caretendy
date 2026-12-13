# Stage 1: Restore & publish ASP.NET Core Web API
FROM mcr.microsoft.com/dotnet/sdk:11.0 AS build
WORKDIR /src

COPY Caretendy.sln ./
COPY src/Caretendy.Domain/Caretendy.Domain.csproj src/Caretendy.Domain/
COPY src/Caretendy.Application/Caretendy.Application.csproj src/Caretendy.Application/
COPY src/Caretendy.Infrastructure/Caretendy.Infrastructure.csproj src/Caretendy.Infrastructure/
COPY src/Caretendy.Api/Caretendy.Api.csproj src/Caretendy.Api/

RUN dotnet restore src/Caretendy.Api/Caretendy.Api.csproj

COPY src/ src/
RUN dotnet publish src/Caretendy.Api/Caretendy.Api.csproj -c Release -o /app/publish --no-restore

# Stage 2: Lightweight ASP.NET Core runtime
FROM mcr.microsoft.com/dotnet/aspnet:11.0 AS runtime
WORKDIR /app

COPY --from=build /app/publish .
RUN chmod -R a+rX /app

ENV ASPNETCORE_ENVIRONMENT=Production
ENV HttpsRedirection__Enabled=false
ENV HOME=/tmp
ENV PORT=8080

EXPOSE 8080

# Bind dynamically to $PORT (matches app_port: 8080 on Hugging Face Spaces)
CMD ["sh", "-c", "ASPNETCORE_URLS=http://0.0.0.0:${PORT:-8080} dotnet Caretendy.Api.dll"]
