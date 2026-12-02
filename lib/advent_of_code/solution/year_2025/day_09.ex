defmodule AdventOfCode.Solution.Year2025.Day09 do
  @moduledoc """
  Suffering
  """

  use AdventOfCode.Solution.SharedParse

  # Facts: (for the example input and my full puzzle input)
  # - perimeter does not cross itself
  # - every red tile is a corner of the shape--no 3 consecutive red tiles are collinear
  # - input walks the perimeter in clockwise direction
  # - perimeter never touches itself--every perimeter tile is adjacent to exactly 2 other perimeter tiles

  @impl true
  def parse(input) do
    input
    |> String.split()
    |> Enum.map(fn line ->
      [x, y] = String.split(line, ",")
      {String.to_integer(x), String.to_integer(y)}
    end)
  end

  def part1(reds) do
    reds
    |> combinations()
    |> Stream.map(&area/1)
    |> Enum.max()
  end

  def part2(reds) do
    # Overall approach:
    # 1. Build a map of %{y => [x1..x2//1, x3..x4//1, ...]} where each range is a horizontal slice of the inside of the shape
    #    -> in_bounds_ranges_by_y
    # 2. For each pair of red tiles, create a similar structure that maps {y, x1..x2//1} where the range is a horizontal slice of the box
    #    -> to_ranges_by_y/1
    # 3. Filter out pairs of red tiles where any of its horizontal slices are not wholly contained by a horizontal slice of the shape
    # 4. The remaining box with the largest area is the winner

    # Runs pretty slowly.
    # A better approach, given the characteristics of the shape, would have been
    # to check if any given box is intersected by a perimeter line.

    turns = get_turns(reds)

    perimeter_by_y =
      reds
      |> Stream.chunk_every(2, 1, reds)
      |> Enum.reduce(%{}, fn
        [{x1, y}, {x2, y}], acc ->
          xs = [{:corner, x1} | exclusive_range(x1, x2) |> Enum.drop(1)]
          Map.update(acc, y, xs, &(xs ++ &1))

        [{x, y1}, {x, y2}], acc ->
          new =
            %{y1 => [{:corner, x}]}
            |> Map.merge(Map.new(exclusive_range(y1, y2) |> Enum.drop(1), &{&1, [x]}))

          Map.merge(acc, new, fn _k, l1, l2 -> l2 ++ l1 end)
      end)
      |> Map.new(fn {y, xs} ->
        {y,
         Enum.sort_by(xs, fn
           {:corner, x} -> x
           x -> x
         end)}
      end)

    in_bounds_ranges_by_y =
      Map.new(perimeter_by_y, fn {y, [first_x | xs]} ->
        init_acc =
          case first_x do
            {:corner, x} -> {:side, %{first: x, turned: Map.fetch!(turns, {x, y}), was: :out}}
            x -> {:in, %{first: x}}
          end

        in_bounds_ranges =
          Enum.chunk_while(xs, init_acc, &chunker(&1, &2, turns, y), fn :out -> {:cont, nil} end)

        {y, in_bounds_ranges}
      end)

    reds
    |> combinations()
    |> Stream.filter(fn corner_pair ->
      corner_pair
      |> to_ranges_by_y()
      |> Enum.all?(fn {y, box_range} ->
        case Map.fetch(in_bounds_ranges_by_y, y) do
          {:ok, in_bounds_ranges} -> Enum.any?(in_bounds_ranges, &range_subset?(&1, box_range))
          :error -> false
        end
      end)
    end)
    |> Stream.map(&area/1)
    |> Enum.max()
  end

  @spec chunker(maybe_tagged_coords, acc, %{coords => :l | :r}, coords) :: Enumerable.t(Range.t())
        when maybe_tagged_coords: coords | {:corner, coords},
             coords: {integer, integer},
             acc:
               :out
               | {:in, %{first: coords}}
               | {:side, %{first: coords, turned: :l | :r, was: :in | :out}}
  defp chunker(coords, acc, turns, y)

  # leaving a horizontal side and we were inside the shape beforehand
  defp chunker({:corner, x2}, {:side, %{first: x1, turned: dir, was: :in}}, turns, y) do
    case Map.fetch!(turns, {x2, y}) do
      ^dir -> {:cont, {:in, %{first: x1}}}
      _opposite_dir -> {:cont, x1..x2//1, :out}
    end
  end

  # leaving a horizontal side and we were outside the shape beforehand
  defp chunker({:corner, x2}, {:side, %{first: x1, turned: dir, was: :out}}, turns, y) do
    case Map.fetch!(turns, {x2, y}) do
      ^dir -> {:cont, x1..x2//1, :out}
      _opposite_dir -> {:cont, {:in, %{first: x1}}}
    end
  end

  # encountered a horizontal side while travelling through the shape
  defp chunker({:corner, x2}, {:in, %{first: x1}}, turns, y) do
    {:cont, {:side, %{first: x1, turned: Map.fetch!(turns, {x2, y}), was: :in}}}
  end

  # entering a horizontal side of the shape from outside
  defp chunker({:corner, x}, :out, turns, y) do
    {:cont, {:side, %{first: x, turned: Map.fetch!(turns, {x, y}), was: :out}}}
  end

  # in the middle of a horizontal side
  defp chunker(_x2, {:side, _} = acc, _turns, _y), do: {:cont, acc}

  # leaving filled area between two vertical sides
  defp chunker(x2, {:in, %{first: x1}}, _turns, _y), do: {:cont, x1..x2//1, :out}

  # entering the shape through a vertical side
  defp chunker(x, :out, _turns, _y), do: {:cont, {:in, %{first: x}}}

  defp to_ranges_by_y({{x1, y1}, {x2, y2}}) do
    x_range = forward_range(x1, x2)
    Stream.map(forward_range(y1, y2), &{&1, x_range})
  end

  defp combinations(reds, acc \\ [])

  defp combinations([], acc), do: acc
  defp combinations([r1 | rs], acc), do: combinations(rs, for(r2 <- rs, do: {r1, r2}) ++ acc)

  defp area({{x1, y1}, {x2, y2}}), do: (abs(x1 - x2) + 1) * (abs(y1 - y2) + 1)

  @spec get_turns([tuple]) :: %{tuple => :r | :l}
  defp get_turns(reds) do
    edge_headings =
      reds
      |> Stream.chunk_every(2, 1, reds)
      |> Stream.map(fn [{x1, y1}, {x2, y2} = tile] -> {tile, {sign(x2 - x1), sign(y2 - y1)}} end)

    edge_headings
    |> Stream.chunk_every(2, 1, edge_headings)
    |> Map.new(fn
      # right: {x,y} -> {-y,x}
      [{t, {x1, y1}}, {_, {x2, y2}}] when x1 == y2 and y1 == -x2 -> {t, :r}
      # left: {x,y} -> {y,-x}
      [{t, {x1, y1}}, {_, {x2, y2}}] when x1 == -y2 and y1 == x2 -> {t, :l}
    end)
  end

  ## Returns positions visited by the perimeter more than once (there are none)
  # defp crossings(reds) do
  #   reds
  #   |> Stream.chunk_every(2, 1, reds)
  #   |> Enum.reduce(%{}, fn [r1, r2], visited ->
  #     new =
  #       case {r1, r2} do
  #         {{x, y1}, {x, y2}} -> exclusive_range(y1, y2) |> Map.new(&{{x, &1}, 1})
  #         {{x1, y}, {x2, y}} -> exclusive_range(x1, x2) |> Map.new(&{{&1, y}, 1})
  #       end

  #     Map.merge(visited, new, fn _k, n1, n2 -> n1 + n2 end)
  #   end)
  #   |> Map.filter(fn {_coords, visit_count} -> visit_count > 1 end)
  # end

  ## Checks whether any side of the perimeter touches another side (they do not)
  # defp clean_edge?(reds) do
  #   perimeter =
  #     reds
  #     |> Stream.chunk_every(2, 1, reds)
  #     |> Stream.flat_map(fn
  #       [{x1, y}, {x2, y}] ->
  #         exclusive_range(x1, x2) |> Enum.map(&{&1, y})

  #       [{x, y1}, {x, y2}] ->
  #         exclusive_range(y1, y2) |> Enum.map(&{x, &1})
  #     end)
  #     |> MapSet.new()

  #   Enum.all?(perimeter, fn {x, y} ->
  #     neighbors =
  #       for hx <- -1..1, hy <- -1..1, (hx != 0 and hy == 0) or (hx == 0 and hy != 0) do
  #         {x + hx, y + hy}
  #       end

  #     Enum.count(neighbors, &(&1 in perimeter)) == 2
  #   end)
  # end

  # Returns a range that ends just before n2 and respects direction
  defp exclusive_range(n1, n2) when n1 <= n2, do: n1..(n2 - 1)//1
  defp exclusive_range(n1, n2), do: n1..(n2 + 1)//-1

  # Returns an inclusive range with step 1
  defp forward_range(n1, n2) when n1 <= n2, do: n1..n2//1
  defp forward_range(n2, n1), do: n1..n2//1

  # True if first range contains all elements of second range
  defp range_subset?(a1..b1//1, a2..b2//1), do: a1 <= a2 and b1 >= b2

  defp sign(0), do: 0
  defp sign(n) when n > 0, do: 1
  defp sign(_), do: -1
end
