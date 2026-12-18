defmodule Dragon.Serve.Plug.Files do
  @moduledoc false

  use Plug.Builder

  plug(Dragon.Serve.Plug.RuntimeStatic,
    at: "/",
    cache_control_for_etags: "no-cache",
    cache_control_for_vsn_requests: "no-cache"
  )

  plug(:not_found)

  def not_found(conn, _) do
    Plug.Conn.send_resp(conn, 404, "Not found")
  end
end
