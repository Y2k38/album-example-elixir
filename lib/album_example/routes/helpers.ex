defmodule AlbumExample.Routes.Helpers do
  @moduledoc """
  Common helper functions for route modules
  """

  # Helper function to handle controller responses
  def handle_request(conn, controller, action, params) do
    case apply(controller, action, [conn, params]) do
      {:ok, data} ->
        send_json(conn, 200, data)

      {:error, status, message} when is_binary(message) ->
        send_json(conn, status, %{error: message})

      {:error, status, data} ->
        send_json(conn, status, data)
    end
  end

  # Helper function to send JSON responses
  def send_json(conn, status, data) do
    conn
    |> Plug.Conn.put_resp_content_type("application/json")
    |> Plug.Conn.send_resp(status, Jason.encode!(data))
  end
end
