defmodule AlbumExample.Routes.Album do
  @moduledoc """
  Album API routes
  """

  use Plug.Router

  alias AlbumExample.Controllers.AlbumController

  plug :match
  plug :dispatch

  # Album CRUD endpoints
  get "/index" do
    handle_response(conn, AlbumController.index(conn, conn.params))
  end

  post "/add" do
    handle_response(conn, AlbumController.add(conn, conn.params))
  end

  post "/edit/:id" do
    params = Map.put(conn.params, "id", conn.path_params["id"])
    handle_response(conn, AlbumController.edit(conn, params))
  end

  post "/delete" do
    handle_response(conn, AlbumController.delete(conn, conn.params))
  end

  # Catch all for album routes
  match _ do
    send_resp(conn, 404, Jason.encode!(%{error: "Album endpoint not found"}))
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
