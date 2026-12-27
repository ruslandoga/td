defmodule TD.MixProject do
  use Mix.Project

  @version "0.1.0"
  @repo_url "https://github.com/ruslandoga/td"

  def project do
    [
      app: :td,
      version: @version,
      elixir: "~> 1.16",
      compilers: [:elixir_make | Mix.compilers()],
      make_clean: ["clean"],
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      package: package(),
      description: "A thin TDLib wrapper for Elixir",
      name: "TD",
      source_url: @repo_url,
      homepage_url: @repo_url,
      docs: docs()
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp deps do
    [
      {:elixir_make, "~> 0.10.1", runtime: false},
      {:ex_doc, "~> 0.40", only: :docs, runtime: false}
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
      links: %{"GitHub" => @repo_url}
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md"],
      source_ref: "v#{@version}",
      source_url: @repo_url
    ]
  end
end
