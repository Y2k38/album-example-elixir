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

# Configures Elixir's Logger
config :logger, :console,
  format: "$time [$level] $message\n"

# Import runtime configuration
import_config "runtime.exs"
