defmodule AdventOfCode.StringGrid do
  @moduledoc """
  Structure to facilitate accessing chars from a grid-shaped string by `{x,y}` index.

  `{0,0}` is the first character in the string, i.e., the top left corner of the grid.
  """
  # (width does not include newlines)
  @enforce_keys [:s, :width, :height]
  defstruct @enforce_keys

  def new(s) do
    {width, _} = :binary.match(s, "\n")
    height = div(byte_size(s), width + 1)
    %__MODULE__{s: s, width: width, height: height}
  end

  def at(%__MODULE__{} = sg, {x, y}) do
    :binary.at(sg.s, x + y * (sg.width + 1))
  end
end
