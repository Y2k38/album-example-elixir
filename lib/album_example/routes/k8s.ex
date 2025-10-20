defmodule AlbumExample.Routes.K8s do
  @moduledoc """
  Kubernetes health check routes
  """

  use Plug.Router

  alias AlbumExample.Controllers.HealthController

  plug :match
  plug :dispatch

  # Health check endpoints
  get "/health" do
    handle_response(conn, HealthController.health(conn, conn.params))
  end

  get "/ready" do
    handle_response(conn, HealthController.ready(conn, conn.params))
  end

  # Catch all for health routes
  match _ do
    send_resp(conn, 404, Jason.encode!(%{error: "Health endpoint not found"}))
  end

  # Response handler
  defp handle_response(conn, response) do
    case response do
      {:ok, data} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(200, Jason.encode!(data))

      {:error, status, message} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(status, Jason.encode!(%{error: message}))

      {:error, message} ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(500, Jason.encode!(%{error: message}))
    end
  end
end
