defmodule AlbumExample.Controllers.AlbumController do
  @moduledoc """
  Album API controller
  """

  alias AlbumExample.Album, as: AlbumContext
  alias AlbumExample.Schemas.Album

  def index(_conn, _params) do
    album_list = AlbumContext.list_album()
    {:ok, album_list}
  end

  def add(_conn, params) do
    case AlbumContext.create_album(params) do
      {:ok, album} ->
        {:ok, %{id: album.id}}

      {:error, changeset} ->
        errors = format_errors(changeset)
        {:error, 400, "Validation error: #{errors}"}
    end
  end

  def edit(_conn, %{"id" => id} = params) do
    case parse_id(id) do
      {:ok, album_id} ->
        case AlbumContext.get_album(album_id) do
          %Album{} = album ->
            case AlbumContext.update_album(album, params) do
              {:ok, _album} ->
                {:ok, %{success: true}}

              {:error, changeset} ->
                errors = format_errors(changeset)
                {:error, 400, "Validation error: #{errors}"}
            end

          nil ->
            {:error, 404, "Album not found"}
        end

      :error ->
        {:error, 400, "Invalid album ID"}
    end
  end

  def delete(_conn, %{"id" => id}) do
    case parse_id(id) do
      {:ok, album_id} ->
        case AlbumContext.get_album(album_id) do
          %Album{} = album ->
            case AlbumContext.delete_album(album) do
              {:ok, _album} ->
                {:ok, %{success: true}}

              {:error, _changeset} ->
                {:error, 500, "Failed to delete album"}
            end

          nil ->
            {:error, 404, "Album not found"}
        end

      :error ->
        {:error, 400, "Invalid album ID"}
    end
  end

  def delete(_conn, _params) do
    {:error, 400, "Missing album ID"}
  end

  # Helper functions
  defp parse_id(id) when is_binary(id) do
    case Integer.parse(id) do
      {parsed_id, ""} -> {:ok, parsed_id}
      _ -> :error
    end
  end

  defp parse_id(id) when is_integer(id), do: {:ok, id}
  defp parse_id(_), do: :error

  defp format_errors(changeset) do
    changeset.errors
    |> Enum.map(fn {field, {message, _}} ->
      "#{field}: #{message}"
    end)
    |> Enum.join(", ")
  end
end
