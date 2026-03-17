defmodule Flix.Catalog do
  @moduledoc """
  The Catalog context.
  """

  @movies [
    %{
      id: "spiderman",
      title: "Spider Man",
      subtitle: "No Way Home",
      imdb: "8.2",
      reviews: "12,827",
      year: "2021",
      duration: "1 hour 55 minutes",
      genre: "Sci-fi",
      description:
        "With Spider-Man's identity now revealed, Peter asks Doctor Strange for help. When a spell goes wrong, dangerous foes from other worlds start to appear, forcing Peter to discover what it truly means to be Spider-Man.",
      bg_image: "/images/my-background.png",
      poster_image: "/images/spidercard.jpg",
      trailer_id: "rt-2cxAiPJk",
      country: "USA"
    },
    %{
      id: "neon-chronicles",
      title: "Neon Chronicles",
      subtitle: "Eclipse of Steel",
      imdb: "7.8",
      reviews: "8,942",
      year: "2049",
      duration: "2 hours 10 minutes",
      genre: "Cyberpunk Action",
      description:
        "In a distant future ruled by megacorporations, a rogue team of mercenaries uncovers a conspiracy that threatens to plunge the neon-lit city into absolute darkness.",
      bg_image: "/images/poster1_jpg_1772788586558.png",
      poster_image: "/images/poster1_jpg_1772788586558.png",
      trailer_id: "d9MyW72ELq0",
      country: "South Korea"
    },
    %{
      id: "silent-embers",
      title: "Silent Embers",
      subtitle: "The Woods",
      imdb: "6.9",
      reviews: "4,112",
      year: "2024",
      duration: "1 hour 45 minutes",
      genre: "Thriller Mystery",
      description:
        "When a group of friends ventures deep into an isolated forest, they find an abandoned cabin that seems to hold dark secrets from a forgotten past.",
      bg_image: "/images/poster2_jpg_1772788605763.png",
      poster_image: "/images/poster2_jpg_1772788605763.png",
      trailer_id: "uypqb30qEhw",
      country: "Nigeria"
    },
    %{
      id: "sword-aether",
      title: "Sword of the Aether",
      subtitle: "A Legend Awakens",
      imdb: "8.5",
      reviews: "32,109",
      year: "2023",
      duration: "3 hours 5 minutes",
      genre: "High Fantasy",
      description:
        "A young farm boy discovers a legendary blade atop a secluded mountain, triggering an ancient prophecy and throwing his peaceful world into the brink of a massive war.",
      bg_image: "/images/poster3_jpg_1772788625161.png",
      poster_image: "/images/poster3_jpg_1772788625161.png",
      trailer_id: "u3V5KDHRQvk",
      country: "UK"
    },
    %{
      id: "neon-chrome",
      title: "Neon Chrome",
      subtitle: "City of Lights",
      imdb: "7.4",
      reviews: "15,550",
      year: "2025",
      duration: "2 hours",
      genre: "Sci-Fi Thriller",
      description:
        "A hardboiled detective navigates the seedy underbelly of a neon-drenched metropolis seeking answers to a high-profile assassination.",
      bg_image: "/images/poster4_jpg_1772788641528.png",
      poster_image: "/images/poster4_jpg_1772788641528.png",
      trailer_id: "8Qn_spdM5Zg",
      country: "USA"
    },
    %{
      id: "haunting-whispers",
      title: "The Haunting",
      subtitle: "at Whispers Creek",
      imdb: "6.5",
      reviews: "9,991",
      year: "2024",
      duration: "1 hour 30 minutes",
      genre: "Horror",
      description:
        "A family relocates to a picturesque, historic home in Whispers Creek, only to find that its former residents never truly left.",
      bg_image: "/images/poster5_jpg_1772788658796.png",
      poster_image: "/images/poster5_jpg_1772788658796.png",
      trailer_id: "EXeTwQWrcwY",
      country: "Australia"
    },
    %{
      id: "haunting-whispers-2",
      title: "Mtv Shuga",
      subtitle: "Mashariki",
      imdb: "6.5",
      reviews: "9,991",
      year: "2024",
      duration: "1 hour 30 minutes",
      genre: "Comedy",
      description:
        "A family relocates to a picturesque, historic home in Whispers Creek, only to find that its former residents never truly left.",
      bg_image: "/images/shugabg.jpg",
      poster_image: "/images/shugaposter.jpeg",
      trailer_id: "42wv63USOX0",
      country: "Kenya"
    },
    %{
      id: "haunting-whispers-3",
      title: "The Captain of Nakara",
      subtitle: "Hakuna Matata",
      imdb: "6.5",
      reviews: "9,991",
      year: "2023",
      duration: "1 hour 30 minutes",
      genre: "Comedy",
      description:
        "A family relocates to a picturesque, historic home in Whispers Creek, only to find that its former residents never truly left.",
      bg_image: "/images/kenyabg.jpg",
      poster_image: "/images/kenya.jpg",
      trailer_id: "pa3ACHB4js8",
      country: "Kenya"
    }
  ]

  @doc """
  Returns the list of movies.
  """
  def list_movies do
    @movies
  end

  @doc """
  Gets a single movie.

  Raises if the Movie does not exist.
  """
  def get_movie!(id) do
    Enum.find(@movies, fn m -> m.id == id end) || raise("Movie not found")
  end
end
