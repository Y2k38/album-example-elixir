import Config

# ============================================================================
# 1. Configuration Loaders (Three Mutually Exclusive Sources)
# ============================================================================
# Priority: Environment Variables > etcd > .env file
# Only ONE source will be used (first non-nil wins)

# Loader 1: Environment Variables (Highest Priority)
load_from_environment = fn ->
  if System.get_env("DATABASE_URL") do
    IO.puts("[CONFIG] Loading from environment variables")

    %{
      app_name: System.get_env("APP_NAME"),
      app_version: System.get_env("APP_VERSION"),
      mix_env: System.get_env("MIX_ENV"),
      database_url: System.get_env("DATABASE_URL"),
      db_max_connections: System.get_env("DB_MAX_CONNECTIONS"),
      db_timeout_seconds: System.get_env("DB_TIMEOUT_SECONDS"),
      server_host: System.get_env("SERVER_HOST"),
      server_port: System.get_env("SERVER_PORT"),
      log_level: System.get_env("LOG_LEVEL"),
      enable_logging: System.get_env("ENABLE_LOGGING"),
      enable_telemetry: System.get_env("ENABLE_TELEMETRY")
    }
    |> Enum.reject(fn {_, v} -> is_nil(v) end)
    |> Map.new()
  else
    nil
  end
end

# Loader 2: etcd/Consul/Remote Config Center (Medium Priority)
load_from_etcd = fn ->
  etcd_url = System.get_env("ETCD_CONFIG_URL")

  if etcd_url do
    IO.puts("[CONFIG] Loading from etcd: #{etcd_url}")
    # TODO: Implement actual etcd client integration
    # Example:
    # case HTTPoison.get(etcd_url) do
    #   {:ok, %{body: body}} -> Jason.decode!(body)
    #   _ -> %{}
    # end
    %{}
  else
    nil
  end
end

# Loader 3: Local .env File (Lowest Priority)
load_from_env_file = fn ->
  # Support both dev and release modes
  possible_paths = [
    ".env",                                                    # Current working directory (release)
    Path.join([__DIR__, "..", ".env"]),                        # Project root (dev)
    Path.join([System.get_env("RELEASE_ROOT", "."), ".env"])   # Release root
  ]

  env_file = Enum.find(possible_paths, &File.exists?/1)

  if env_file do
    IO.puts("[CONFIG] Loading from .env file: #{env_file}")

    env_file
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.reject(&String.starts_with?(&1, "#"))
    |> Enum.reduce(%{}, fn line, acc ->
      case String.split(line, "=", parts: 2) do
        [key, value] when key != "" and value != "" ->
          Map.put(acc, String.to_atom(String.downcase(String.trim(key))), String.trim(value))
        _ ->
          acc
      end
    end)
  else
    IO.puts("[CONFIG] No .env file found, using defaults")
    %{}
  end
end

# Load configuration (mutually exclusive, first non-nil wins)
raw_config =
  load_from_environment.() ||
  load_from_etcd.() ||
  load_from_env_file.() ||
  %{}

# ============================================================================
# 2. Database Configuration
# ============================================================================

database_url = raw_config[:database_url]

unless database_url do
  raise "DATABASE_URL is required! Please set it in .env, etcd, or environment variables."
end

# Parse DATABASE_URL (postgresql://user:pass@host:port/dbname)
uri = URI.parse(database_url)
[username, password] = if uri.userinfo do
  String.split(uri.userinfo, ":", parts: 2)
else
  ["postgres", ""]
end

db_config = [
  hostname: uri.host || "localhost",
  port: uri.port || 5432,
  username: username,
  password: password,
  database: String.trim_leading(uri.path || "/postgres", "/"),
  pool_size: String.to_integer(raw_config[:db_max_connections] || "10"),
  timeout: String.to_integer(raw_config[:db_timeout_seconds] || "30") * 1000,
  queue_target: 5000,
  queue_interval: 1000
]

# ============================================================================
# 3. Server Configuration
# ============================================================================

server_config = [
  server_host: raw_config[:server_host] || "0.0.0.0",
  server_port: String.to_integer(raw_config[:server_port] || "3000")
]

# ============================================================================
# 4. Application Metadata
# ============================================================================

app_metadata = [
  app_name: raw_config[:app_name] || "album-example",
  app_version: raw_config[:app_version] || "0.1.0"
]

# ============================================================================
# 5. Telemetry Configuration
# ============================================================================

enable_telemetry = case String.downcase(raw_config[:enable_telemetry] || "true") do
  "true" -> true
  "false" -> false
  "1" -> true
  "0" -> false
  _ -> true
end

# ============================================================================
# 6. Logger Configuration
# ============================================================================

enable_logging = case String.downcase(raw_config[:enable_logging] || "true") do
  "true" -> true
  "false" -> false
  "0" -> false
  "no" -> false
  _ -> true
end

log_level = if enable_logging do
  case String.downcase(raw_config[:log_level] || "info") do
    "debug" -> :debug
    "info" -> :info
    "warning" -> :warning
    "warn" -> :warning
    "error" -> :error
    _ -> :info
  end
else
  :emergency  # Disable all logging
end

# ============================================================================
# 7. Apply All Configurations
# ============================================================================

# Application config
config :album_example,
  Keyword.merge(server_config, [
    database: db_config,
    enable_telemetry: enable_telemetry
  ] ++ app_metadata)

# Logger config
config :logger,
  level: log_level

config :logger, :console,
  format: "$time [$level] $message\n"
