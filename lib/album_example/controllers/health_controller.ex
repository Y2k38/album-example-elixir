defmodule AlbumExample.Controllers.HealthController do
  @moduledoc """
  Health check controller
  """

  alias AlbumExample.Repo

  def health(_conn, _params) do
    {:ok, %{
      status: "healthy",
      timestamp: DateTime.utc_now() |> DateTime.to_iso8601(),
      service: "album-api",
      version: Application.spec(:album_example, :vsn) |> to_string()
    }}
  end

  def ready(_conn, _params) do
    case Repo.query("SELECT 1") do
      {:ok, _} ->
        {:ok, "ready"}
      {:error, _} ->
        {:error, 503, "not ready"}
    end
  end
end
