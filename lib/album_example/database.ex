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
    # Get database configuration from Application environment
    # This is set in config/runtime.exs from .env, etcd, or environment variables
    db_config = Application.get_env(:album_example, :database, [])

    unless db_config != [] do
      raise "Database configuration is missing! Please check config/runtime.exs"
    end

    Logger.info("Connecting to database: #{db_config[:hostname]}:#{db_config[:port]}/#{db_config[:database]}")

    # Merge pool name into configuration
    pool_opts = Keyword.put(db_config, :name, @pool_name)

    case Postgrex.start_link(pool_opts) do
      {:ok, pid} ->
        Logger.info("Database connection pool started successfully with #{pool_opts[:pool_size]} connections")
        {:ok, %{pool: pid}}

      {:error, reason} ->
        Logger.error("Failed to start database connection pool: #{inspect(reason)}")
        {:stop, reason}
    end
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
