defmodule FlixWeb.ErrorJSONTest do
  use FlixWeb.ConnCase, async: true

  test "renders 404" do
    assert FlixWeb.ErrorJSON.render("404.json", %{}) == %{errors: %{detail: "Not Found"}}
  end

  test "renders 500" do
    assert FlixWeb.ErrorJSON.render("500.json", %{}) ==
             %{errors: %{detail: "Internal Server Error"}}
  end
end
