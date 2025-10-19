import Config

# Load .env file as early as possible
if File.exists?(".env") do
  try do
    ".env"
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.each(fn line ->
      case String.split(line, "=", parts: 2) do
        [key, value] when key != "" and value != "" ->
          System.put_env(String.trim(key), String.trim(value))
        _ -> :ok
      end
    end)
  rescue
    _ -> :ok
  end
end

# General application configuration
config :album_example,
  ecto_repos: [AlbumExample.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing
config :jason, :json_library, Jason

# Import runtime configuration
import_config "runtime.exs"
