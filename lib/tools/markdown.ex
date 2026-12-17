defmodule Dragon.Tools.Markdown do
  @moduledoc """
  Wrapper for Markdown processing.
  """

  def as_html(content) do
    MDEx.to_html(content,
      render: [unsafe: true],
      extension: [table: true, strikethrough: true, autolink: true]
    )
  end
end
