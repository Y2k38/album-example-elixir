defmodule AlbumExample.Router do
  use Plug.Router

  alias AlbumExample.Routes.{HealthRoutes, AlbumRoutes}

  plug Plug.Logger
  plug :match
  plug Plug.Parsers, parsers: [:json], json_decoder: Jason
  plug :dispatch

  # Health check route
  get "/health" do
    HealthRoutes.call(conn, :health)
  end

  # Ready check route
  get "/ready" do
    HealthRoutes.call(conn, :ready)
  end

  # Album routes - forward everything under /album to AlbumRoutes
  forward "/album", to: AlbumRoutes

  # Catch-all for undefined routes
  match _ do
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(404, Jason.encode!(%{error: "Not found"}))
  end
end
