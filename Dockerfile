# Build stage
FROM elixir:1.18.4-otp-28-alpine AS builder

# Install build dependencies
RUN apk add --no-cache build-base git

WORKDIR /app

# Install hex and rebar
RUN mix local.hex --force && \
    mix local.rebar --force

# Copy mix files
COPY mix.exs mix.lock ./

# Set build environment to prod
ENV MIX_ENV=prod

# Install dependencies
RUN mix deps.get --only prod

# Copy source code
COPY . .

# Compile the application
RUN mix compile

# Build release
RUN mix release

# Runtime stage  
FROM alpine:3.22.2

# Install runtime dependencies
RUN apk add --no-cache \
    openssl \
    ncurses-libs \
    libstdc++ \
    ca-certificates

# Create runtime user www-data
RUN addgroup -S www-data && adduser -S -G www-data -u 1000 -s /bin/ash www-data

WORKDIR /app

# Copy the release from builder stage
COPY --from=builder /app/_build/prod/rel/album_example ./
RUN chown -R www-data:www-data /app

USER www-data
EXPOSE 3000

CMD ["./bin/album_example", "start"]