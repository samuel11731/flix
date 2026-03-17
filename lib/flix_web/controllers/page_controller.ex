defmodule FlixWeb.PageController do
  use FlixWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
