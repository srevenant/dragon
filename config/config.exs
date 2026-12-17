import Config

config :logger, level: :error

config :phoenix, :json_library, Jason
config :elixir, ansi_enabled: true

config :dragon, from: "."

config :dart_sass,
  version: "1.97.3",
  dragon: [
    args: ~w(--no-source-map --no-error-css)
    # --style=compressed
  ]
