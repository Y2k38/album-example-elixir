defmodule AlbumExample.Schemas.Album do
  @moduledoc """
  Album schema
  """

  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder, only: [:id, :artist, :title]}
  schema "album" do
    field :artist, :string
    field :title, :string
  end

  @doc false
  def changeset(album, attrs) do
    album
    |> cast(attrs, [:artist, :title])
    |> validate_required([:artist, :title])
    |> validate_length(:artist, min: 1, max: 100)
    |> validate_length(:title, min: 1, max: 100)
  end
end
