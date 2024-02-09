defmodule TD.MixProject do
  use Mix.Project

  @version "0.1.0"

  def project do
    [
      app: :td,
      version: @version,
      elixir: "~> 1.16",
      compilers: [:elixir_make | Mix.compilers()],
      make_targets: ["all"],
      make_clean: ["clean"],
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      package: package(),
      description: "A thin TDLib wrapper for Elixir",
      name: "TD",
      source_url: "https://github.com/ruslandoga/td",
      homepage_url: "https://github.com/ruslandoga/td",
      docs: docs()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:elixir_make, "~> 0.7.0", runtime: false},
      {:ex_doc, "~> 0.30", only: :docs, runtime: false}
    ]
  end

  defp package do
    [
      files: ~w(
        lib
        .formatter.exs
        mix.exs
        README.md
        c_src
        Makefile*
      ),
      name: "td",
      licenses: ["MIT"],
      links: %{
        "GitHub" => "https://github.com/ruslandoga/td"
      }
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md"],
      source_ref: "v#{@version}",
      source_url: "https://github.com/ruslandoga/td"
    ]
  end
end
