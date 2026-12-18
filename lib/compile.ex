defmodule Dragon.Compile do
  @moduledoc """
  Compile site-specific Elixir source files.
  """

  use Dragon.Context

  ##############################################################################
  def all(%Dragon{compile: patterns, root: root} = dragon) when is_list(patterns) do
    paths =
      patterns
      |> Enum.flat_map(&expand(root, &1))
      |> Enum.uniq()

    Enum.each(paths, &compile_file/1)

    %Dragon{dragon | compiled_files: MapSet.new(paths)}
  end

  def all(_), do: abort("compile must be a list of paths or globs")

  ##############################################################################
  defp expand(root, pattern) when is_binary(pattern) do
    unless Path.type(pattern) == :relative and
             ".." not in Path.split(pattern) and
             String.ends_with?(pattern, [".ex", ".exs"]) do
      abort("Invalid compile path: #{inspect(pattern)}")
    end

    case matches(root, pattern) do
      [] -> abort("No files matched compile entry: #{pattern}")
      paths -> Enum.sort(paths)
    end
  end

  defp expand(_, pattern), do: abort("Invalid compile entry: #{inspect(pattern)}")

  ##############################################################################
  defp matches(root, pattern) do
    Path.join(root, pattern)
    |> Path.wildcard()
    |> Enum.filter(&File.regular?/1)
    |> Enum.map(&Path.expand/1)
  end

  ##############################################################################
  defp compile_file(path) do
    stdout([:green, "Compiling ", :reset, :bright, path])
    Code.compile_file(path)
  rescue
    e -> abort("Failed to compile #{path}: #{Exception.message(e)}")
  end

  def affected?(dragon, path) do
    path = Path.expand(path)

    MapSet.member?(dragon.compiled_files, path) or
      Enum.any?(dragon.compile, fn pattern ->
        path in matches(dragon.root, pattern)
      end)
  end
end
