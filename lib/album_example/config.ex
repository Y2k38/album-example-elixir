# Runtime configuration loader (simplified)
# This file handles dynamic configuration loading from multiple sources

defmodule AlbumExample.ConfigLoader do
  @moduledoc """
  Dynamic configuration loader supporting:
  - Local .env files
  - Environment variables (highest priority)
  
  NOTE: For maximum performance, consider using compile-time config for production
  """

  def load_config do
    # Skip dynamic loading in production if compile-time config is preferred
    if Application.get_env(:album_example, :use_compile_time_config, false) do
      IO.puts("✓ Using compile-time configuration")
      %{sources: ["compile-time"]}
    else
      load_dynamic_config()
    end
  end
  
  defp load_dynamic_config do
    # Load configuration from sources in priority order
    config = %{}
    |> load_from_env_file()
    |> load_from_environment()
    # TODO: |> load_from_url()        # Remote config from URL
    # TODO: |> load_from_etcd()       # Configuration center (etcd/consul)

        # Apply configuration
    apply_logger_config(config)
    apply_database_config(config)

    IO.puts("✓ Runtime configuration loaded from #{inspect(config[:sources])}")
    config
  end
  end

  # Load from .env file (lowest priority)
  defp load_from_env_file(config) do
    env_file = ".env"

    if File.exists?(env_file) do
      env_vars =
        env_file
        |> File.read!()
        |> parse_env_content()

      config
      |> Map.merge(env_vars)
      |> Map.update(:sources, [".env"], &[".env" | &1])
    else
      config
    end
  end

  # Load from environment variables (highest priority)
  defp load_from_environment(config) do
    env_config = %{
      database_url: System.get_env("DATABASE_URL"),
      server_host: System.get_env("SERVER_HOST"),
      server_port: System.get_env("SERVER_PORT"),
      log_level: System.get_env("LOG_LEVEL"),
      enable_logging: System.get_env("ENABLE_LOGGING")
    }
    |> Enum.reject(fn {_, v} -> is_nil(v) end)
    |> Map.new()

    if map_size(env_config) > 0 do
      config
      |> Map.merge(env_config)
      |> Map.update(:sources, ["env_vars"], &["env_vars" | &1])
    else
      config
    end
  end

  defp parse_env_content(content) do
    content
    |> String.split("\n", trim: true)
    |> Enum.reject(&String.starts_with?(&1, "#"))
    |> Enum.reduce(%{}, fn line, acc ->
      case String.split(line, "=", parts: 2) do
        [key, value] when key != "" and value != "" ->
          Map.put(acc, String.to_atom(String.downcase(String.trim(key))), String.trim(value))
        _ -> acc
      end
    end)
  end

  defp apply_logger_config(config) do
    # Set logger format
    Application.put_env(:logger, :console, format: "$time [$level] $message\n")

    # Configure logging level
    enable_logging = parse_boolean(config[:enable_logging] || "true")

    if enable_logging do
      log_level = parse_log_level(config[:log_level] || "info")
      Logger.configure(level: log_level)
    else
      Logger.configure(level: :emergency)
    end
  end

  defp apply_database_config(config) do
    database_url = config[:database_url]

    unless database_url do
      raise """
      DATABASE_URL is required but not found in any configuration source.

      You can set it via:
      - Environment variable: DATABASE_URL=postgresql://...
      - .env file: DATABASE_URL=postgresql://...
      """
    end

    # Store for later use by Database module
    System.put_env("DATABASE_URL", database_url)

    # Set other database configurations if present
    if db_max_connections = config[:db_max_connections] do
      System.put_env("DB_MAX_CONNECTIONS", db_max_connections)
    end

    if db_timeout_seconds = config[:db_timeout_seconds] do
      System.put_env("DB_TIMEOUT_SECONDS", db_timeout_seconds)
    end
  end

  defp parse_boolean(value) when is_binary(value) do
    String.downcase(value) in ~w(true 1 yes on)
  end
  defp parse_boolean(value), do: !!value

  defp parse_log_level(level) when is_binary(level) do
    case String.downcase(level) do
      "debug" -> :debug
      "info" -> :info
      "warning" -> :warning
      "warn" -> :warning
      "error" -> :error
      _ -> :info
    end
  end
  defp parse_log_level(_), do: :info
end
