defmodule AlbumExample.Routes.HealthRoutes do
  use Plug.Router

  alias AlbumExample.Controllers.HealthController
  import AlbumExample.Routes.Helpers

  plug :match
  plug :dispatch

  get "/health" do
    handle_request(conn, HealthController, :health, %{})
  end

  get "/ready" do
    handle_request(conn, HealthController, :ready, %{})
  end
end
