defmodule AdventOfCode.StringGrid do
  @moduledoc """
  Structure to facilitate accessing chars from a grid-shaped string by `{x,y}` index.

  `{0,0}` is the first character in the string, i.e., the top left corner of the grid.
  """
  alias __MODULE__, as: T

  @behaviour Access

  use TypedStruct

  defguardp is_in_bounds(sg, x, y)
            when x in 0..(sg.width - 1)//1 and y in 0..(sg.height - 1)//1

  typedstruct enforce: true do
    field :s, String.t()
    field :width, non_neg_integer
    field :height, non_neg_integer
  end

  @type coords :: {non_neg_integer, non_neg_integer}

  @spec new(String.t()) :: t()
  def new(s) do
    {width, _} = :binary.match(s, "\n")
    height = div(byte_size(s), width + 1)
    %T{s: s, width: width, height: height}
  end

  @doc """
  Returns character at the given coordinates in the grid,
  or raises if coordinates are out of bounds.

      iex> sg = new(~S'''
      ...> abcdef
      ...> 123456
      ...> ''')
      iex> at(sg, {0,0})
      ?a
      iex> at(sg, {3,1})
      ?4
      iex> at(sg, {6, 0})
      ** (ArgumentError) not in bounds: {6, 0}
  """
  @spec at(t(), coords) :: byte
  def at(%T{} = sg, {x, y}) when is_in_bounds(sg, x, y) do
    :binary.at(sg.s, xy_to_i(sg, x, y))
  end

  def at(%T{}, xy), do: raise(ArgumentError, "not in bounds: #{inspect(xy)}")

  @doc """
  Returns a list of coordinates of cells containing `char`.

  Coordinates are returned in "reading order".

      iex> sg = new(~S'''
      ...> _#__#___#
      ...> #_____#__
      ...> ''')
      iex> find_all_coords(sg, ?#)
      [{1,0}, {4,0}, {8,0}, {0,1}, {6,1}]
  """
  @spec find_all_coords(t(), byte) :: [coords]
  def find_all_coords(%__MODULE__{} = sg, char) when char in 0..255 and char != ?\n do
    sg.s
    |> :binary.matches(<<char>>)
    |> Enum.map(fn {i, _} -> i_to_xy(sg, i) end)
  end

  defp i_to_xy(sg, i) when i in 0..(byte_size(sg.s) - 1)//1 do
    if rem(i, sg.width) == 0 do
      raise ArgumentError, "char at index #{i} is a newline, not part of the grid"
    else
      {rem(i, sg.width + 1), div(i, sg.width + 1)}
    end
  end

  defp xy_to_i(sg, x, y) when is_in_bounds(sg, x, y) do
    x + y * (sg.width + 1)
  end

  ################################
  # `Access` behaviour callbacks #
  ################################

  @impl Access
  @doc """
      iex> sg = new(~S'''
      ...> abcdef
      ...> 123456
      ...> ''')
      iex> sg[{1,1}]
      ?2
      iex> sg[{100,100}]
      nil
      iex> sg["not coordinates"]
      ** (ArgumentError) StringGrid can be accessed only with {x,y} coordinates, got: "not coordinates"
  """
  def fetch(%T{} = sg, {x, y}) when is_in_bounds(sg, x, y) do
    {:ok, :binary.at(sg.s, xy_to_i(sg, x, y))}
  end

  def fetch(%T{}, {x, y}) when is_integer(x) and is_integer(y), do: :error

  def fetch(%T{}, other) do
    raise ArgumentError,
          "StringGrid can be accessed only with {x,y} coordinates, got: #{inspect(other)}"
  end

  @impl Access
  @doc """
      iex> sg = new(~S'''
      ...> abcdef
      ...> 123456
      ...> ''')
      iex> expected = new(~S'''
      ...> a_cdef
      ...> 123456
      ...> ''')
      iex> Kernel.get_and_update_in(sg[{1,0}], &{<<&1>>, ?_})
      {"b", expected}
  """
  @spec get_and_update(t(), coords, (byte -> {a, byte})) :: {a, t()} when a: term
  def get_and_update(%T{} = sg, {x, y}, updater) when is_in_bounds(sg, x, y) do
    i = xy_to_i(sg, x, y)

    case updater.(:binary.at(sg.s, i)) do
      {value, new_char} when new_char in 0..255 ->
        <<l::bytes-size(^i), _old_char, r::bytes>> = sg.s
        {value, put_in(sg.s, <<l::bytes, new_char, r::bytes>>)}

      :pop ->
        raise ArgumentError, ":pop not supported"
    end
  end

  def get_and_update(%T{}, _, _),
    do: raise(ArgumentError, "cannot insert a new character outside the original grid")

  @impl Access
  def pop(%T{}, _key), do: raise(ArgumentError, "pop not supported")
end
