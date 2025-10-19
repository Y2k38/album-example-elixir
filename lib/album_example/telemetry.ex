defmodule AlbumExample.Telemetry do
  use Supervisor
  import Telemetry.Metrics

  def start_link(arg) do
    Supervisor.start_link(__MODULE__, arg, name: __MODULE__)
  end

  @impl true
  def init(_arg) do
    # Check if telemetry is enabled
    if telemetry_enabled?() do
      children = [
        # Telemetry poller will execute the given period measurements
        # every 10_000ms. Learn more here: https://hexdocs.pm/telemetry_metrics
        {:telemetry_poller, measurements: periodic_measurements(), period: 10_000}
      ]

      Supervisor.init(children, strategy: :one_for_one)
    else
      # If telemetry is disabled, don't start any child processes
      Supervisor.init([], strategy: :one_for_one)
    end
  end

  def metrics do
    if telemetry_enabled?() do
      [
        # Database Metrics
        summary("album_example.repo.query.total_time",
          unit: {:native, :millisecond}
        ),
        summary("album_example.repo.query.decode_time",
          unit: {:native, :millisecond}
        ),
        summary("album_example.repo.query.query_time",
          unit: {:native, :millisecond}
        ),
        summary("album_example.repo.query.queue_time",
          unit: {:native, :millisecond}
        ),

        # VM Metrics
        summary("vm.memory.total", unit: {:byte, :kilobyte}),
        summary("vm.total_run_queue_lengths.total"),
        summary("vm.total_run_queue_lengths.cpu"),
        summary("vm.total_run_queue_lengths.io")
      ]
    else
      []
    end
  end

  defp periodic_measurements do
    if telemetry_enabled?() do
      [
        # A module, function and arguments to be invoked periodically.
        # This function must call :telemetry.execute/3 and a metric must be added above.
      ]
    else
      []
    end
  end

  # Check if telemetry is enabled
  defp telemetry_enabled?() do
    case System.get_env("ENABLE_TELEMETRY") do
      nil -> true                    # Enabled by default
      "true" -> true
      "1" -> true
      "yes" -> true
      _ -> false                     # "false", "0", "no" etc. are considered disabled
    end
  end
end
