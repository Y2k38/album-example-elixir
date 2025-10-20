defmodule AlbumExample.Router do
  @moduledoc """
  Main HTTP router for Album API
  """

  use Plug.Router
  require Logger

  alias AlbumExample.Routes.{Album, K8s}

  plug :match
  plug Plug.Parsers,
    parsers: [:json],
    pass: ["application/json"],
    json_decoder: Jason
  plug :dispatch

  # Forward album routes to Album router
  forward "/album", to: Album

  # Forward health check routes to K8s router
  forward "/health", to: K8s, strip: ["health"]
  forward "/ready", to: K8s, strip: ["ready"]

  # Catch all
  match _ do
    send_resp(conn, 404, Jason.encode!(%{error: "Not Found"}))
  end
end
