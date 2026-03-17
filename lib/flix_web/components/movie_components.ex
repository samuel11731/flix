defmodule FlixWeb.MovieComponents do
  use FlixWeb, :html

  attr :movie, :map, required: true

  def movie_card(assigns) do
    ~H"""
    <.link

      navigate={"/movies/#{@movie.id}"}
      class="relative group cursor-pointer aspect-square rounded-xl overflow-hidden shadow-lg border border-white/10 hover:border-yellow-400 transition-all duration-300 hover:scale-[1.02]"
    >
      <div class="absolute inset-0 bg-yellow-400 opacity-0 group-hover:opacity-100 blur transition-opacity duration-300 pointer-events-none">
      </div>
      <img
        src={@movie.poster_image}
        class="absolute inset-0 w-full h-full object-cover z-10 grayscale-[20%] group-hover:grayscale-0 transition-all pointer-events-none"
      />
      <div class="absolute inset-0 bg-gradient-to-t from-black/90 via-black/20 to-transparent z-20 pointer-events-none">
      </div>
      <div class="absolute bottom-4 left-4 right-4 z-30 pointer-events-none">
        <h3 class="font-bold text-white truncate">{@movie.title}</h3>
        <p class="text-yellow-400 text-xs font-bold">{@movie.year} • {@movie.genre}</p>
      </div>
    </.link>
    """
  end
end
