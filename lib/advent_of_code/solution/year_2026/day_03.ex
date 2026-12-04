defmodule AdventOfCode.Solution.Year2026.Day03 do
  alias AdventOfCode.StringGrid, as: SG

  use AdventOfCode.Solution.SharedParse

  @impl true
  def parse(input), do: SG.new(input)

  def part1(grid) do
    grid
    |> SG.find_all_coords(?#)
    |> count_squares(grid)
  end

  def part2(grid) do
    grid
    |> SG.find_all_coords(?#)
    |> count_rot(grid)
  end

  ######
  # P1 #
  ######

  defp count_squares(trees, grid, n \\ 0)

  defp count_squares([], _grid, n), do: n

  defp count_squares([tree | trees], grid, n) do
    count_squares(trees, grid, n + do_count(tree, trees, grid))
  end

  defp do_count(nw_tree, trees, grid, n \\ 0)

  defp do_count({x1, y} = nw_tree, [{x2, y} | trees], grid, n) when x2 - x1 < grid.height - y do
    y2 = y + x2 - x1

    do_count(
      nw_tree,
      trees,
      grid,
      n + if(match?({?#, ?#}, {SG.at(grid, {x1, y2}), SG.at(grid, {x2, y2})}), do: 1, else: 0)
    )
  end

  defp do_count(_nw_tree, _trees, _grid, n), do: n

  ######
  # P2 #
  ######

  defp count_rot(trees, grid, n \\ 0)

  defp count_rot([], _grid, n), do: n

  defp count_rot([tree | trees], grid, n) do
    count_rot(trees, grid, n + do_rot(tree, trees, grid))
  end

  defp do_rot(top_tree, trees, grid, n \\ 0)

  defp do_rot(_top_tree, [], _grid, n), do: n

  defp do_rot({x1, y1} = top_tree, [{x2, y2} | trees], grid, n)
       when x2 > x1 and y2 >= y1 and x1 - (y2 - y1) >= 0 and y2 + (x2 - x1) < grid.height do
    do_rot(
      top_tree,
      trees,
      grid,
      n +
        if(
          match?(
            {?#, ?#},
            {SG.at(grid, {x1 - (y2 - y1), y1 + (x2 - x1)}),
             SG.at(grid, {x2 - (y2 - y1), y2 + (x2 - x1)})}
          ), do: 1, else: 0)
    )
  end

  defp do_rot(top_tree, [_tree | trees], grid, n) do
    do_rot(top_tree, trees, grid, n)
  end
end
