defmodule AlbumExample.Routes.AlbumRoutes do
  use Plug.Router

  alias AlbumExample.Controllers.AlbumController
  import AlbumExample.Routes.Helpers

  plug :match
  plug :dispatch

  get "/index" do
    handle_request(conn, AlbumController, :index, %{})
  end

  post "/add" do
    handle_request(conn, AlbumController, :add, conn.body_params)
  end

  post "/edit" do
    handle_request(conn, AlbumController, :edit, conn.body_params)
  end

  post "/delete" do
    handle_request(conn, AlbumController, :delete, conn.body_params)
  end

end
