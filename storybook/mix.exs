defmodule ExoUI.Storybook.MixProject do
  use Mix.Project

  def project do
    [
      app: :exo_ui_storybook,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      listeners: [Phoenix.CodeReloader],
      deps: deps(),
      aliases: aliases()
    ]
  end

  def application do
    [
      mod: {ExoUI.Storybook.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  defp deps do
    [
      {:exo_ui, path: ".."},
      {:phoenix, "~> 1.8.5"},
      {:phoenix_html, "~> 4.3"},
      {:phoenix_live_view, "~> 1.2"},
      {:phoenix_live_reload, "~> 1.6"},
      # phoenix_storybook renders its guides while it compiles, and mdex 0.16 takes its parser
      # from a package phoenix_storybook does not list, so Mix hides it at that moment. Drop
      # the line once phoenix_storybook lists a parser (KRF-1542).
      {:mdex, "~> 0.15.0"},
      {:phoenix_storybook, "~> 1.5"},
      # phoenix_storybook 1.5.0 (its latest) pins `~> 0.2.0`; it only calls the Makeup lexer
      # behaviour (`HTMLLexer.lex/1`, `Makeup.Registry.register_lexer/2`), which 1.0 keeps, and
      # makeup_eex 2.0.2 already accepts `~> 1.0` (EXO-5). Drop the override once
      # phoenix_storybook allows 1.0.
      {:makeup_html, "~> 1.0", override: true},
      {:esbuild, "~> 0.10", runtime: false},
      {:jason, "~> 1.4"},
      {:bandit, "~> 1.10"}
    ]
  end

  defp aliases do
    [
      setup: ["deps.get", "assets.setup", "assets.build"],
      "assets.setup": ["esbuild.install --if-missing"],
      "assets.build": ["esbuild storybook"]
    ]
  end
end
