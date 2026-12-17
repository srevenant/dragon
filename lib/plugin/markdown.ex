defmodule Dragon.Plugin.Markdown do
  @moduledoc """
  Dragon markdown plugin
  """
  @behaviour Dragon.Plugin
  alias Dragon.Tools.Markdown

  @impl Dragon.Plugin
  def run(_, _, path, _, content) do
    case Path.extname(path) do
      ".md" ->
        newname = Path.rootname(path) <> ".html"

        case Markdown.as_html(content) do
          {:ok, content} -> {:ok, newname, content}
          {:error, reason} -> {:error, inspect(reason)}
        end

      _ ->
        {:ok, path, content}
    end
  end
end
