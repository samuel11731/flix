defmodule FlixWeb.HomeLive.Index do
  use FlixWeb, :live_view
  import FlixWeb.MovieComponents

  @impl true
  def mount(_params, _session, socket) do
    movies = Flix.Catalog.list_movies()
    genres = Enum.map(movies, & &1.genre) |> Enum.uniq() |> Enum.sort()
    countries = Enum.map(movies, & &1.country) |> Enum.uniq() |> Enum.sort()

    {:ok,
     socket
     |> assign(:movies, movies)
     |> assign(:filtered_movies, movies)
     |> assign(:selected_movie, List.first(movies))
     |> assign(:playing_trailer, false)
     |> assign(:active_tab, "New Movie")
     |> assign(:selected_genre, nil)
     |> assign(:selected_country, nil)
     |> assign(:genres, genres)
     |> assign(:countries, countries)
     |> assign(:search_query, "")
     |> assign(:form, to_form(validate_movie(%{}), as: :movie))}
  end

  defp validate_movie(attrs) do
    types = %{title: :string, genre: :string}

    Ecto.Changeset.cast({%{}, types}, attrs, [:title, :genre])
    |> Ecto.Changeset.validate_required([:title, :genre])
    |> Ecto.Changeset.validate_length(:title, min: 3, message: "Title must be at least 3 characters")
  end

  @impl true
  def handle_event("validate", %{"movie" => movie_params}, socket) do
    changeset =
      validate_movie(movie_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :form, to_form(changeset, as: :movie))}
  end

  @impl true
  def handle_event("save", %{"movie" => movie_params}, socket) do
    changeset = validate_movie(movie_params)

    if changeset.valid? do
      new_movie = %{
        id: "suggested-#{:rand.uniform(10000)}",
        title: Ecto.Changeset.get_field(changeset, :title),
        subtitle: "Community Suggestion",
        imdb: "N/A",
        reviews: "0",
        year: "2026",
        duration: "Unknown",
        genre: Ecto.Changeset.get_field(changeset, :genre),
        description: "A movie suggested by a user in real-time.",
        bg_image: "/images/my-background.png",
        poster_image: "/images/spidercard.jpg",
        trailer_id: "rt-2cxAiPJk",
        country: "Unknown"
      }

      # Add movie to the beginning of the list
      movies = [new_movie | socket.assigns.movies]

      {:noreply,
       socket
       |> assign(:movies, movies)
       |> assign(:filtered_movies, movies)
       |> assign(:selected_movie, new_movie) # Auto-select the newly added movie
       |> assign(:active_tab, "New Movie")
       |> assign(:search_query, "")
       |> assign(:form, to_form(validate_movie(%{}), as: :movie))}
    else
      changeset = Map.put(changeset, :action, :validate)
      {:noreply, assign(socket, :form, to_form(changeset, as: :movie))}
    end
  end

  @impl true
  def handle_event("set_tab", %{"tab" => "Genre"}, socket) do
    {:noreply, assign(socket, :active_tab, "Genre")}
  end

  @impl true
  def handle_event("set_tab", %{"tab" => "Country"}, socket) do
    {:noreply, assign(socket, :active_tab, "Country")}
  end

  @impl true
  def handle_event("set_tab", %{"tab" => tab}, socket) do
    {:noreply,
     socket
     |> assign(:selected_genre, nil)
     |> assign(:selected_country, nil)
     |> assign(:filtered_movies, socket.assigns.movies)
     |> assign(:active_tab, tab)}
  end

  @impl true
  def handle_event("set_genre", %{"genre" => genre}, socket) do
    filtered = Enum.filter(socket.assigns.movies, &(&1.genre == genre))

    {:noreply,
     socket
     |> assign(:active_tab, "Genre")
     |> assign(:selected_genre, genre)
     |> assign(:selected_country, nil)
     |> assign(:filtered_movies, filtered)
     |> assign(:selected_movie, List.first(filtered) || socket.assigns.selected_movie)}
  end

  @impl true
  def handle_event("set_country", %{"country" => country}, socket) do
    filtered = Enum.filter(socket.assigns.movies, &(&1.country == country))

    {:noreply,
     socket
     |> assign(:active_tab, "Country")
     |> assign(:selected_country, country)
     |> assign(:selected_genre, nil)
     |> assign(:filtered_movies, filtered)
     |> assign(:selected_movie, List.first(filtered) || socket.assigns.selected_movie)}
  end

  @impl true
  def handle_event("select_movie", %{"id" => id}, socket) do
    selected = Enum.find(socket.assigns.movies, fn movie -> movie.id == id end)

    socket =
      if socket.assigns.search_query != "" || socket.assigns.active_tab == "Movie" do
        socket
        |> assign(:active_tab, "New Movie")
        |> assign(:search_query, "")
        |> assign(:selected_genre, nil)
        |> assign(:selected_country, nil)
        |> assign(:filtered_movies, socket.assigns.movies)
      else
        socket
      end

    {:noreply,
     socket
     |> assign(:selected_movie, selected)
     |> assign(:playing_trailer, false)}
  end

  @impl true
  def handle_event("play_trailer", _, socket) do
    {:noreply, assign(socket, :playing_trailer, true)}
  end

  @impl true
  def handle_event("stop_trailer", _, socket) do
    {:noreply, assign(socket, :playing_trailer, false)}
  end

  @impl true
  def handle_event("toggle-play", _, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle-mute", _, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("search", %{"query" => ""}, socket) do
    {:noreply,
     socket
     |> assign(:search_query, "")
     |> assign(:active_tab, "New Movie")
     |> assign(:selected_genre, nil)
     |> assign(:selected_country, nil)
     |> assign(:filtered_movies, socket.assigns.movies)}
  end

  @impl true
  def handle_event("search", %{"query" => query}, socket) do
    q = String.downcase(query)

    filtered =
      Enum.filter(socket.assigns.movies, fn m ->
        String.contains?(String.downcase(m.title), q) ||
          String.contains?(String.downcase(m.genre), q) ||
          String.contains?(String.downcase(m.country), q)
      end)

    {:noreply,
     socket
     |> assign(:search_query, query)
     |> assign(:filtered_movies, filtered)
     |> assign(:selected_movie, List.first(filtered) || socket.assigns.selected_movie)}
  end


end
