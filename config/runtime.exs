import Config

# Runtime configuration (loaded at application startup)
# .env file should be loaded by the application before this point

# Database Configuration
database_url = System.get_env("DATABASE_URL")

unless database_url do
  raise "DATABASE_URL environment variable is required!"
end

    # Database configuration is now handled directly in Database module# Server Configuration
server_host = System.get_env("SERVER_HOST") || "0.0.0.0"
server_port = System.get_env("SERVER_PORT") || "3000"

config :album_example,
  server_host: server_host,
  server_port: String.to_integer(server_port)

# Logger Configuration
enable_logging = case String.downcase(System.get_env("ENABLE_LOGGING") || "true") do
  "true" -> true
  "false" -> false
  "0" -> false
  "no" -> false
  _ -> true
end

if enable_logging do
  log_level = case String.downcase(System.get_env("LOG_LEVEL") || "info") do
    "debug" -> :debug
    "info" -> :info
    "warning" -> :warning
    "warn" -> :warning
    "error" -> :error
    _ -> :info
  end

  config :logger, level: log_level
else
  # Disable all logging
  config :logger, level: :emergency
end
