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

This application uses a **modern dynamic configuration system** that loads settings at runtime from multiple sources.

### Configuration Sources (Mutually Exclusive)

The application loads configuration from **only ONE source** at a time, selected by priority:

1. **Environment Variables** (Highest Priority)
   - Recommended for production, Docker, Kubernetes
   - If `DATABASE_URL` environment variable is set, all config comes from environment variables
   - Other sources are ignored
   
2. **etcd/Consul** (Medium Priority)  
   - Centralized configuration management
   - Activated by setting `ETCD_CONFIG_URL` environment variable
   - Falls back to .env file if etcd is not available
   
3. **.env File** (Lowest Priority)
   - Local development convenience
   - Automatically searched in: project root, current directory, or `$RELEASE_ROOT/.env`
   - Only used if no environment variables are set

**Important**: These are mutually exclusive. When environment variables are set, the .env file is completely ignored.

### Supported Configuration Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| **Database** | | | |
| `DATABASE_URL` | **Yes** | - | PostgreSQL connection string<br>Format: `postgresql://user:pass@host:port/database` |
| `DB_MAX_CONNECTIONS` | No | `10` | Database connection pool size |
| `DB_TIMEOUT_SECONDS` | No | `30` | Database query timeout (seconds) |
| **Server** | | | |
| `SERVER_HOST` | No | `0.0.0.0` | Server bind address |
| `SERVER_PORT` | No | `3000` | Server listening port |
| **Logging** | | | |
| `LOG_LEVEL` | No | `info` | Log level: `debug`, `info`, `warning`, `error` |
| `ENABLE_LOGGING` | No | `true` | Master logging switch: `true`, `false`, `1`, `0`, `yes`, `no` |
| **Telemetry** | | | |
| `ENABLE_TELEMETRY` | No | `true` | Enable VM and system monitoring |
| **Application** | | | |
| `APP_NAME` | No | `album-example` | Application name (metadata) |
| `APP_VERSION` | No | `0.1.0` | Application version (metadata) |
| **Advanced** | | | |
| `ETCD_CONFIG_URL` | No | - | etcd endpoint URL (enables etcd config mode) |

### Development Setup (Using .env File)

```bash
# 1. Copy example environment file
cp .env.example .env

# 2. Edit .env with your settings
vim .env  # or nano, code, etc.

# 3. Run application (automatically loads .env)
make run
```

Console output will show:
```
[CONFIG] Loading from .env file: /path/to/project/.env
```

### Production Deployment (Using Environment Variables)

```bash
# Set environment variables (completely overrides .env file)
export DATABASE_URL=postgresql://prod_user:pass@prod_host:5432/prod_db
export DB_MAX_CONNECTIONS=50
export SERVER_HOST=0.0.0.0
export SERVER_PORT=8080
export LOG_LEVEL=info
export ENABLE_LOGGING=true
export ENABLE_TELEMETRY=true

# Run application
./album_example start
```

Console output will show:
```
[CONFIG] Loading from environment variables
```

### etcd Configuration (Advanced)

For centralized configuration management:

```bash
# Set etcd endpoint
export ETCD_CONFIG_URL=http://etcd-server:2379/v2/keys/album-example/config

# Application will attempt to fetch config from etcd
# Falls back to .env if etcd is unavailable
```

Console output will show:
```
[CONFIG] Loading from etcd: http://etcd-server:2379/v2/keys/album-example/config
```

**Note**: etcd integration is a placeholder. Implement the HTTP client logic in `config/runtime.exs` when needed.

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

## Project Structure

```
├── config/
│   ├── config.exs                    # Compile-time configuration
│   └── runtime.exs                   # Runtime configuration (multi-source loader)
├── lib/
│   └── album_example/
│       ├── application.ex            # Application supervisor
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
├── scripts/                          # Helper scripts
├── mix.exs                           # Project definition
├── mix.lock                          # Dependency lock file
├── .dockerignore                     # Docker ignore patterns
├── .env                              # Local environment variables (gitignored)
├── .env.example                      # Environment template
├── .gitignore                        # Git ignore patterns
├── Dockerfile                        # Multi-stage container build
└── Makefile                          # Development commands
```

## Notes

- The application uses raw SQL files for database schema instead of migrations for better enterprise compatibility.
- Built-in telemetry provides VM monitoring (memory, processes, connection pools) essential for production operations.
- Missing: centralized logging integration (structured JSON logs to stdout) and distributed tracing (OpenTelemetry / OTLP) are not yet integrated. These should be added before production deployment.

## Contributing

Fork → feature branch → tests & format → PR.

## License

MIT