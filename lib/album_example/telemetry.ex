defmodule AlbumExample.Telemetry do
  @moduledoc """
  Telemetry supervisor for VM and application monitoring
  """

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
        # every 10_000ms for system metrics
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
        # Database Connection Pool Metrics (Postgrex)
        last_value("postgrex.connections.checked_out",
          description: "Number of checked out database connections"
        ),
        last_value("postgrex.connections.checked_in",
          description: "Number of checked in database connections"
        ),

        # VM Memory Metrics
        summary("vm.memory.total",
          unit: {:byte, :kilobyte},
          description: "Total memory used by the VM"
        ),
        summary("vm.memory.processes",
          unit: {:byte, :kilobyte},
          description: "Memory used by Erlang processes"
        ),
        summary("vm.memory.atom",
          unit: {:byte, :kilobyte},
          description: "Memory used by atoms"
        ),
        summary("vm.memory.binary",
          unit: {:byte, :kilobyte},
          description: "Memory used by binaries"
        ),

        # VM Process Metrics
        summary("vm.total_run_queue_lengths.total",
          description: "Total run queue length"
        ),
        summary("vm.total_run_queue_lengths.cpu",
          description: "CPU run queue length"
        ),
        summary("vm.total_run_queue_lengths.io",
          description: "IO run queue length"
        ),

        # System Info
        last_value("vm.system_counts.process_count",
          description: "Number of processes"
        ),
        last_value("vm.system_counts.atom_count",
          description: "Number of atoms"
        ),
        last_value("vm.system_counts.port_count",
          description: "Number of ports"
        )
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
        # Example: {__MODULE__, :dispatch_system_metrics, []}
      ]
    else
      []
    end
  end

  # Check if telemetry is enabled
  defp telemetry_enabled?() do
    case String.downcase(System.get_env("ENABLE_TELEMETRY", "true")) do
      s when s in ["true", "1", "yes"] -> true
      _ -> false
    end
  end

  # Example function to dispatch custom metrics
  def dispatch_system_metrics do
    :telemetry.execute([:vm, :system_counts], %{
      process_count: :erlang.system_info(:process_count),
      atom_count: :erlang.system_info(:atom_count),
      port_count: :erlang.system_info(:port_count)
    })
  end
end
