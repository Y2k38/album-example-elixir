defmodule AlbumExample.Controllers.AlbumController do
  @moduledoc """
  Album API controller with direct SQL operations
  """

  alias AlbumExample.Database

  def index(_conn, _params) do
    sql = "SELECT id, artist, title FROM album ORDER BY id"

    case Database.query(sql) do
      {:ok, %{rows: rows}} ->
        albums = Enum.map(rows, fn [id, artist, title] ->
          %{id: id, artist: artist, title: title}
        end)
        {:ok, albums}

      {:error, error} ->
        {:error, 500, "Database error: #{inspect(error)}"}
    end
  end

  def add(_conn, params) do
    with {:ok, artist} <- validate_required(params, "artist"),
         {:ok, title} <- validate_required(params, "title") do

      sql = "INSERT INTO album (artist, title) VALUES ($1, $2) RETURNING id"

      case Database.query(sql, [artist, title]) do
        {:ok, %{rows: [[id]]}} ->
          {:ok, %{id: id}}

        {:error, error} ->
          {:error, 500, "Database error: #{inspect(error)}"}
      end
    else
      {:error, field} ->
        {:error, 400, "Missing required field: #{field}"}
    end
  end

  def edit(_conn, %{"id" => id} = params) do
    with {:ok, album_id} <- parse_id(id),
         {:ok, artist} <- validate_required(params, "artist"),
         {:ok, title} <- validate_required(params, "title") do

      # Check if album exists
      check_sql = "SELECT id FROM album WHERE id = $1"

      case Database.query(check_sql, [album_id]) do
        {:ok, %{rows: []}} ->
          {:error, 404, "Album not found"}

        {:ok, %{rows: [[_]]}} ->
          # Update album
          update_sql = "UPDATE album SET artist = $1, title = $2 WHERE id = $3"

          case Database.query(update_sql, [artist, title, album_id]) do
            {:ok, %{num_rows: 1}} ->
              {:ok, %{success: true}}

            {:error, error} ->
              {:error, 500, "Database error: #{inspect(error)}"}
          end

        {:error, error} ->
          {:error, 500, "Database error: #{inspect(error)}"}
      end
    else
      {:error, :invalid_id} ->
        {:error, 400, "Invalid album ID"}

      {:error, field} ->
        {:error, 400, "Missing required field: #{field}"}
    end
  end

  def delete(_conn, %{"id" => id}) do
    with {:ok, album_id} <- parse_id(id) do
      # Check if album exists and delete in one query
      delete_sql = "DELETE FROM album WHERE id = $1"

      case Database.query(delete_sql, [album_id]) do
        {:ok, %{num_rows: 1}} ->
          {:ok, %{success: true}}

        {:ok, %{num_rows: 0}} ->
          {:error, 404, "Album not found"}

        {:error, error} ->
          {:error, 500, "Database error: #{inspect(error)}"}
      end
    else
      {:error, :invalid_id} ->
        {:error, 400, "Invalid album ID"}
    end
  end

  # Helper functions
  defp parse_id(id) when is_binary(id) do
    case Integer.parse(id) do
      {num, ""} when num > 0 -> {:ok, num}
      _ -> {:error, :invalid_id}
    end
  end

  defp parse_id(id) when is_integer(id) and id > 0, do: {:ok, id}
  defp parse_id(_), do: {:error, :invalid_id}

  defp validate_required(params, field) do
    case Map.get(params, field) do
      nil -> {:error, field}
      "" -> {:error, field}
      value when is_binary(value) -> {:ok, String.trim(value)}
      _ -> {:error, field}
    end
  end
end
