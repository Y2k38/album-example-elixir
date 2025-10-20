defmodule AlbumExample.Database do
  @moduledoc """
  Direct SQL database operations using Postgrex
  """

  use GenServer
  require Logger

  @pool_name :album_example_pool

  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  def init(_opts) do
    # Parse DATABASE_URL - Postgrex requires individual parameters
    database_url = System.get_env("DATABASE_URL", "postgres://postgres:postgres@localhost:5432/album_example")

    pool_opts = parse_database_url(database_url)

    Logger.info("Connecting to database: #{pool_opts[:hostname]}:#{pool_opts[:port]}/#{pool_opts[:database]}")

    case Postgrex.start_link(pool_opts) do
      {:ok, pid} ->
        Logger.info("Database connection pool started successfully with #{pool_opts[:pool_size]} connections")
        {:ok, %{pool: pid}}

      {:error, reason} ->
        Logger.error("Failed to start database connection pool: #{inspect(reason)}")
        {:stop, reason}
    end
  end

  # Parse DATABASE_URL into individual Postgrex connection parameters
  defp parse_database_url(url) do
    uri = URI.parse(url)
    [username, password] = if uri.userinfo do
      String.split(uri.userinfo, ":", parts: 2)
    else
      ["postgres", ""]
    end

    [
      name: @pool_name,
      hostname: uri.host || "localhost",
      port: uri.port || 5432,
      username: username,
      password: password,
      database: String.trim_leading(uri.path || "/postgres", "/"),
      pool_size: String.to_integer(System.get_env("DB_MAX_CONNECTIONS", "20")),
      timeout: String.to_integer(System.get_env("DB_TIMEOUT_SECONDS", "5")) * 1000,
      queue_target: 5000,
      queue_interval: 1000
    ]
  end

  def query(sql, params \\ []) do
    try do
      Postgrex.query(@pool_name, sql, params)
    rescue
      error ->
        Logger.error("Database query failed: #{inspect(error)}")
        {:error, error}
    end
  end

  def query!(sql, params \\ []) do
    case query(sql, params) do
      {:ok, result} -> result
      {:error, error} -> raise error
    end
  end


end
