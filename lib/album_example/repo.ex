defmodule AlbumExample.Repo do
  use Ecto.Repo,
    otp_app: :album_example,
    adapter: Ecto.Adapters.Postgres
end
