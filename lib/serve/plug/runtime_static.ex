defmodule Dragon.Serve.Plug.RuntimeStatic do
  @moduledoc false

  @behaviour Plug

  @impl Plug
  def init(opts) do
    opts
    |> Keyword.put(:from, {Dragon, :get!, [:build]})
    |> Plug.Static.init()
  end

  @impl Plug
  def call(conn, opts) do
    case Plug.Static.call(conn, opts) do
      %{halted: true} = conn ->
        conn

      %{method: method, path_info: parts} = conn
      when method in ["GET", "HEAD"] ->
        # Try serving a directory index.
        conn =
          Plug.Static.call(
            %{conn | path_info: parts ++ ["index.html"]},
            opts
          )

        %{conn | path_info: parts}

      conn ->
        conn
    end
  end
end
