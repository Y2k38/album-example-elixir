defmodule AlbumExample.Application do
  @moduledoc """
  The AlbumExample Application.
  """

  use Application

  @impl true
  def start(_type, _args) do
    # Load runtime configuration
    config = AlbumExample.ConfigLoader.load_config()

    children = [
      # Start telemetry supervisor for monitoring
      AlbumExample.Telemetry,
      # Start the database connection pool
      AlbumExample.Database,
      # Start the HTTP endpoint
      {Plug.Cowboy, scheme: :http, plug: AlbumExample.Router, options: cowboy_options(config)}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: AlbumExample.Supervisor]
    Supervisor.start_link(children, opts)
  end

  defp cowboy_options(config) do
    port = Map.get(config, :server_port, "3000") |> String.to_integer()
    [port: port]
  end
end
