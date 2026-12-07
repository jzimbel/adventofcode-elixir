defmodule AdventOfCode.Solution.Year2026.Day03 do
  alias AdventOfCode.StringGrid, as: SG
  use AdventOfCode.Solution.SharedParse

  @impl true
  def parse(input), do: SG.new(input)

  def part1(grid), do: solve(grid, &check_flat/3)
  def part2(grid), do: solve(grid, &check_rotated/3)

  defp solve(grid, checker) do
    trees = SG.find_all_coords(grid, ?#)
    count_pairs_while(trees, &checker.(&1, &2, grid))
  end

  @spec count_pairs_while([a], (a, a -> {:cont, as_boolean(term)} | :halt)) :: non_neg_integer
        when a: term
  defp count_pairs_while(l, fun) do
    reduce_pairs_while(l, 0, fn el1, el2, count ->
      case fun.(el1, el2) do
        {:cont, inc?} -> {:cont, if(inc?, do: count + 1, else: count)}
        :halt -> {:halt, count}
      end
    end)
  end

  @spec reduce_pairs_while([a], acc, (a, a, acc -> acc)) :: acc when a: term, acc: term
  defp reduce_pairs_while([], acc, _reducer), do: acc

  defp reduce_pairs_while(l, acc, reducer) do
    Enum.reduce(l, {tl(l), acc}, fn
      el, {[_ | rest] = t, acc} -> {rest, Enum.reduce_while(t, acc, &reducer.(el, &1, &2))}
      _el, {[], acc} -> acc
    end)
  end

  @spec check_flat(SG.coords(), SG.coords(), SG.t()) :: {:cont, boolean} | :halt
  defp check_flat({x1, y}, {x2, y}, grid) when x2 - x1 < grid.height - y do
    y2 = y + x2 - x1

    case {SG.at(grid, {x1, y2}), SG.at(grid, {x2, y2})} do
      {?#, ?#} -> {:cont, true}
      _ -> {:cont, false}
    end
  end

  defp check_flat(_nw_tree, _ne_tree, _grid), do: :halt

  @spec check_rotated(SG.coords(), SG.coords(), SG.t()) :: {:cont, boolean} | :halt
  defp check_rotated({xt, yt}, {xr, yr}, grid) when xr > xt and yr >= yt do
    xl = xt + yt - yr
    yb = yr + xr - xt

    with {true, true} <- {xl >= 0, yb < grid.height},
         ?# <- SG.at(grid, {xl, yt + xr - xt}),
         ?# <- SG.at(grid, {xr + yt - yr, yb}) do
      {:cont, true}
    else
      {false, false} -> :halt
      _ -> {:cont, false}
    end
  end

  defp check_rotated(_top_tree, _right_tree, _grid), do: {:cont, false}
end
