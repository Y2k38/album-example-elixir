# Album Example - Elixir Edition

A RESTful API for managing music albums built with Elixir and the Plug framework.

## Features

- CRUD operations for albums
- Input validation
- PostgreSQL database integration with direct SQL queries
- Health check endpoints
- VM and system telemetry monitoring
- Docker containerization with Alpine Linux
- **Dynamic runtime configuration** with multi-source support

## Tech Stack

- Framework: Plug/Cowboy (lightweight web framework)
- Database: PostgreSQL with Postgrex (direct SQL, no ORM)
- Monitoring: Telemetry (VM and system metrics)
- Runtime: Elixir 1.18.4 / OTP 28
- Containerization: Docker (Alpine runtime)
- **Configuration: Dynamic runtime loading** (.env files + environment variables)

## Configuration Architecture

This application uses a **modern dynamic configuration system** that loads settings at runtime:

### Configuration Sources (Priority Order)
1. **Environment Variables** (Highest priority - production)
2. **.env Files** (Development friendly - local override)

### Supported Variables
```bash
# Database (Required)
DATABASE_URL=postgresql://user:pass@host:5432/db

# Server Settings
SERVER_HOST=localhost          # Default: "0.0.0.0"
SERVER_PORT=3000              # Default: "3000"

# Logging
LOG_LEVEL=debug               # Default: "info" (debug/info/warning/error)
ENABLE_LOGGING=true           # Default: "true" (true/false/1/0/yes/no)
```

### Development Setup
```bash
# Copy example environment file and customize
cp .env.example .env
# Edit .env with your database credentials

# Run application (automatically loads .env)
make run
```

### Production Deployment
```bash
# Set environment variables (override any .env file)
export DATABASE_URL=postgresql://prod_user:pass@prod_host:5432/prod_db
export LOG_LEVEL=info
export ENABLE_LOGGING=true

# Run application
./album_example start
```

## Quick Start

### Local Development

1. Prerequisites:
   - Elixir 1.18+
   - PostgreSQL 18
   - Docker (optional, for containerization)

2. Setup:
```bash
# Copy example environment file and customize
cp .env.example .env
# Edit .env with your database credentials

# Get dependencies
mix deps.get

# Apply schema (example)
psql $DATABASE_URL -f database/schema/001_add_album.sql

# Insert initial data if needed
psql $DATABASE_URL -f database/seeds/001_insert_albums.sql

# Run the application locally
make run
```

3. API Endpoints:
- `GET /album/index` - List all albums
- `POST /album/add` - Create new album
- `POST /album/edit/{id}` - Update album
- `POST /album/delete` - Delete album
- `GET /health` - Liveness check
- `GET /ready` - Readiness check

## Production Deployment

### Production Release (Standalone Binary)

Build a standalone executable for production deployment:

```bash
# Build production release
make release

# Or manually run the built release
_build/prod/rel/album_example/bin/album_example start

# Run in background (daemon mode)
_build/prod/rel/album_example/bin/album_example daemon

# Interactive console
_build/prod/rel/album_example/bin/album_example console
```

⚠️ **Important:** Production environments should use proper environment variable injection through Docker, Kubernetes, systemd, or cloud platform native methods.

The release creates a self-contained executable that includes the Erlang runtime and all dependencies, making it easy to deploy without installing Elixir/Erlang on the target machine.

#### Performance Testing

For performance testing, you can disable telemetry to avoid monitoring overhead:

```bash
# In your .env file
ENABLE_TELEMETRY=false

# Or set environment variable directly
ENABLE_TELEMETRY=false make run
```

### Container Deployment (recommended: CI/CD → Kubernetes)

This project is intended to be packaged via a CI/CD pipeline and deployed to Kubernetes (preferred production flow). The CI system should build the container image, run tests, push the image to your registry, and apply k8s manifests or trigger your release system.

For local/testing use you can still build and run the Docker image:

```bash
# Build local image (for testing)
make docker-build

# Build multi-arch and push (requires buildx and configured registry)
make docker-build-multiarch

# Push image
make docker-push
```

### Kubernetes
Kubernetes manifests are included under `k8s/`, but deployment is not handled by Makefile in this repo. Apply manifests manually or via your CI/CD:

```bash
# Deploy using kubectl
kubectl apply -f k8s/

# Check resources
kubectl get all -l app=album-example-elixir
```

## Development

### Available Make targets
- `make run` — Run in development mode
- `make build` — Build the project
- `make release` — Build production release
- `make test` — Run tests
- `make docker-build` — Build Docker image (local)
- `make docker-build-multiarch` — Build & push multi-arch image (requires buildx)
- `make docker-push` — Push image to registry
- `make docker-clean` — Clean Docker resources
- `make version-info` — Show configured versions
- `make help` — Show all targets

### Code Quality
```bash
mix format
mix credo          # Static code analysis (if installed)
mix test
```

### Quick API Test
```bash
# Test the API (server must be running)
./scripts/test-api.sh

# Test with custom host
./scripts/test-api.sh localhost:3000
```

## Configuration

The application uses environment variables:

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_URL` | PostgreSQL connection string | Required |
| `SERVER_HOST`  | Server bind address | `localhost` |
| `SERVER_PORT`  | Server port | `3000` |
| `LOG_LEVEL`    | Log level (debug, info, warn, error) | `info` |
| `ENABLE_LOGGING` | Enable/disable logging | `true` |
| `ENABLE_TELEMETRY` | Enable VM and system monitoring | `true` |

## Project Structure

```
├── lib/
│   └── album_example/
│       ├── application.ex            # Application supervisor
│       ├── config.exs                # Dynamic runtime configuration
│       ├── database.ex               # Database connection pool (Postgrex)
│       ├── telemetry.ex              # VM and system monitoring
│       ├── router.ex                 # Main HTTP router
│       ├── controllers/
│       │   ├── album_controller.ex   # Album API controller (direct SQL)
│       │   └── health_controller.ex  # Health check controller
│       └── routes/
│           ├── album.ex              # Album routes
│           └── k8s.ex                # Health check routes
├── database/                         # Raw SQL files
│   ├── schema/
│   │   └── 001_add_album.sql         # Database schema
│   └── seeds/
│       └── 001_insert_albums.sql     # Sample data
├── k8s/                              # Kubernetes manifests
├── scripts/                          # Helper scripts (start-with-env.sh, etc.)
├── mix.exs                           # Project definition
├── mix.lock                          # Dependency lock file
├── .dockerignore                     # Docker ignore patterns
├── .env.example                      # Environment template
├── Dockerfile
└── Makefile
```

## Notes

- The application uses raw SQL files for database schema instead of migrations for better enterprise compatibility.
- Built-in telemetry provides VM monitoring (memory, processes, connection pools) essential for production operations.
- Missing: centralized logging integration (structured JSON logs to stdout) and distributed tracing (OpenTelemetry / OTLP) are not yet integrated. These should be added before production deployment.

## Contributing

Fork → feature branch → tests & format → PR.

## License

MIT