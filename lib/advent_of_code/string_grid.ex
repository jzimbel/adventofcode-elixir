defmodule AdventOfCode.StringGrid do
  @moduledoc """
  Structure to facilitate accessing chars from a grid-shaped string by `{x,y}` index.

  `{0,0}` is the first character in the string, i.e., the top left corner of the grid.
  """
  # (width does not include newlines)
  @behaviour Access

  use TypedStruct

  defguardp is_in_bounds(sg, x, y) when x < sg.width and y < sg.height

  typedstruct enforce: true do
    field :s, String.t()
    field :width, non_neg_integer
    field :height, non_neg_integer
  end

  def new(s) do
    {width, _} = :binary.match(s, "\n")
    height = div(byte_size(s), width + 1)
    %__MODULE__{s: s, width: width, height: height}
  end

  def at(%__MODULE__{} = sg, {x, y}) when is_in_bounds(sg, x, y) do
    :binary.at(sg.s, x + y * (sg.width + 1))
  end

  def at(%__MODULE__{}, xy), do: raise("not in bounds: #{inspect(xy)}")

  @impl true
  def fetch(%__MODULE__{} = sg, {x, y}) when is_in_bounds(sg, x, y) do
    {:ok, :binary.at(sg.s, x + y * (sg.width + 1))}
  end

  def fetch(%__MODULE__{}, _), do: :error

  @impl true
  def get_and_update(%__MODULE__{} = sg, {x, y}, updater) when is_in_bounds(sg, x, y) do
    i = x + y * (sg.width + 1)

    case updater.(:binary.at(sg.s, i)) do
      {current_value, new_char} when is_integer(new_char) ->
        <<l::bytes-size(i), _old_char, r::bytes>> = sg.s
        {current_value, put_in(sg.s, <<l::bytes, new_char, r::bytes>>)}

      :pop ->
        raise ":pop not supported"
    end
  end

  def get_and_update(%__MODULE__{}, _, _),
    do: raise("cannot insert a new character outside the original grid")

  @impl true
  def pop(%__MODULE__{}, _key), do: raise("pop not supported")
end
