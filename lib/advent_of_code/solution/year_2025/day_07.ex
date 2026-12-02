defmodule AdventOfCode.Solution.Year2025.Day07 do
  alias AdventOfCode.StringGrid, as: SG

  use AdventOfCode.Solution.SharedParse

  @impl true
  def parse(input), do: {SG.new(input), input |> :binary.match("S") |> elem(0)}

  def part1({grid, start_x}),
    do: grid |> reduce_grid({[start_x], 0}, &sum_splits/3) |> then(fn {_xs, sum} -> sum end)

  def part2({grid, start_x}),
    do: grid |> reduce_grid(%{start_x => 1}, &count_paths/3) |> Map.values() |> Enum.sum()

  defp reduce_grid(grid, init_acc, reducer),
    do: for(y <- 0..(grid.height - 3)//1, reduce: init_acc, do: (acc -> reducer.(y, acc, grid)))

  defp sum_splits(y, {xs, sum}, grid) do
    xs
    |> Stream.map(&{&1, grid[{&1, y + 1}]})
    |> Enum.flat_map_reduce(0, fn
      {x, ?.}, n -> {[x], n}
      {x, ?^}, n -> {[x - 1, x + 1], n + 1}
    end)
    |> then(fn {xs, num_splits} -> {Enum.uniq(xs), sum + num_splits} end)
  end

  defp count_paths(y, counts_by_x, grid) do
    counts_by_x
    |> Stream.map(fn {x, n} -> {x, n, grid[{x, y + 1}]} end)
    |> Enum.reduce(%{}, fn
      {x, n, ?.}, acc -> Map.update(acc, x, n, &(&1 + n))
      {x, n, ?^}, acc -> acc |> Map.update(x - 1, n, &(&1 + n)) |> Map.update(x + 1, n, &(&1 + n))
    end)
  end
end
