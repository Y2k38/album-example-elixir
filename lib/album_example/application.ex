defmodule AlbumExample.Application do
  @moduledoc """
  The AlbumExample Application.
  """

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Start telemetry supervisor for monitoring
      AlbumExample.Telemetry,
      # Start the database connection pool
      AlbumExample.Database,
      # Start the HTTP endpoint
      {Plug.Cowboy, scheme: :http, plug: AlbumExample.Router, options: cowboy_options()}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: AlbumExample.Supervisor]
    Supervisor.start_link(children, opts)
  end

  defp cowboy_options do
    # Use Application.get_env which was set in runtime.exs
    port = Application.get_env(:album_example, :server_port, 3000)
    [port: port]
  end
end
