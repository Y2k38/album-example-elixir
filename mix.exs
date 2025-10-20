defmodule AlbumExample.MixProject do
  use Mix.Project

  def project do
    [
      app: :album_example,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      releases: releases()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger],
      mod: {AlbumExample.Application, []}
    ]
  end

  # Run "mix help deps" to get examples of how to specify dependencies.
  defp deps do
    [
      # Web server
      {:plug_cowboy, "~> 2.7"},
      {:plug, "~> 1.18"},
      {:jason, "~> 1.4"},

      # Database - lightweight SQL only (no ORM)
      {:postgrex, "~> 0.21"},

      # Telemetry for VM monitoring
      {:telemetry, "~> 1.3"},
      {:telemetry_poller, "~> 1.3"},
      {:telemetry_metrics, "~> 1.1"},

      # Development and test
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false}
    ]
  end

  defp releases do
    [
      album_example: [
        include_executables_for: [:unix],
        applications: [runtime_tools: :permanent],
        steps: [:assemble, :tar]
      ]
    ]
  end
end
