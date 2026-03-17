defmodule FlixWeb.MovieLive.Show do
  use FlixWeb, :live_view

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    movie = Flix.Catalog.get_movie!(id)

    if connected?(socket) do
      Phoenix.PubSub.subscribe(Flix.PubSub, "movie:#{id}")
    end

    {:ok,
     socket
     |> assign(:movie, movie)
     |> assign(:playing_trailer, false)}
  end

  @impl true
  def handle_event("play_trailer", _, socket) do
    movie_id = socket.assigns.movie.id
    Phoenix.PubSub.broadcast(Flix.PubSub, "movie:#{movie_id}", :play_trailer)
    {:noreply, socket}
  end

  @impl true
  def handle_event("stop_trailer", _, socket) do
    movie_id = socket.assigns.movie.id
    Phoenix.PubSub.broadcast(Flix.PubSub, "movie:#{movie_id}", :stop_trailer)
    {:noreply, socket}
  end

  @impl true
  def handle_info(:play_trailer, socket) do
    {:noreply, assign(socket, :playing_trailer, true)}
  end

  @impl true
  def handle_info(:stop_trailer, socket) do
    {:noreply, assign(socket, :playing_trailer, false)}
  end
end
