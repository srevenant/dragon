defmodule Dragon.Data.Loader do
  @moduledoc """
  Load data from an Elixir source file or compiled module.
  """

  use Dragon.Context
  import Dragon.Tools.Dict
  import Dragon.Tools.File, only: [find_file: 2]
  import Dragon.Data, only: [data_path: 2]

  @callback load(Dragon.t()) :: {:ok, term()} | {:error, term()}

  def load(%Dragon{} = dragon, %{into: into} = args) do
    module = resolve(dragon, args)
    into = data_path(dragon.root, into)

    stdout([:green, "Loader ", :reset, :bright, "#{inspect(module)}.load/1"])

    if not function_exported?(module, :load, 1) do
      abort("Loader #{inspect(module)} does not export load/1")
    end

    case module.load(dragon) do
      {:ok, data} -> put_into(dragon, [:data] ++ into, data)
      {:error, reason} -> abort("Loader #{inspect(module)} failed: #{inspect(reason)}")
      other -> abort("Invalid result from #{inspect(module)}: #{inspect(other)}")
    end
  end

  def load(%Dragon{}, args), do: abort("Invalid loader args: #{inspect(args)}")

  ##############################################################################
  ##
  ## load from modules `module:` or data files with `path:`
  ##
  defp resolve(_, %{module: _, path: _}), do: abort("Loader cannot specify both module and path")

  defp resolve(_, %{module: name}) when is_binary(name) do
    String.to_existing_atom("Elixir.#{name}")
  rescue
    ArgumentError -> abort("Unknown loader module: #{name}")
  end

  defp resolve(dragon, %{path: path}) do
    with {:ok, path} <- find_file(dragon.root, path),
         {{:module, module, _, _}, _} <- Code.eval_file(path) do
      module
    else
      {:error, reason} -> abort(reason)
      _ -> abort("Invalid loader file: #{path}")
    end
  end

  defp resolve(_, args), do: abort("Invalid loader source: #{inspect(args)}")
end
