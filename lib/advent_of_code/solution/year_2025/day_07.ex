defmodule AdventOfCode.Solution.Year2025.Day07 do
  alias AdventOfCode.StringGrid, as: SG

  use AdventOfCode.Solution.SharedParse

  @impl true
  def parse(input) do
    grid = SG.new(input)
    {start_x, _} = :binary.match(input, "S")
    {grid, start_x}
  end

  def part1({grid, start_x}) do
    MapSet.new([{start_x, 0}])
    |> Stream.unfold(&step_tachyons(&1, grid))
    |> Enum.sum_by(&length/1)
  end

  defp step_tachyons([{_x, y} | _], grid) when y == grid.height - 2, do: nil

  defp step_tachyons(tachyons, grid) do
    {tachyons, splits} =
      Enum.flat_map_reduce(tachyons, [], fn {x, y}, splits ->
        below = {x, y + 1}

        case grid[below] do
          ?. -> {[below], splits}
          ?^ -> {[{x - 1, y + 1}, {x + 1, y + 1}], [below | splits]}
        end
      end)

    {splits, Enum.uniq(tachyons)}
  end

  def part2({grid, start_x}) do
    count_paths(%{start_x => 1}, grid)
  end

  defp count_paths(ts, grid, y \\ 0)

  defp count_paths(ts, grid, y) when y == grid.height - 2 do
    ts |> Map.values() |> Enum.sum()
  end

  defp count_paths(ts, grid, y) do
    ts =
      Enum.reduce(ts, %{}, fn {x, n}, acc ->
        below = {x, y + 1}

        case grid[below] do
          ?. -> Map.update(acc, x, n, &(&1 + n))
          ?^ -> acc |> Map.update(x - 1, n, &(&1 + n)) |> Map.update(x + 1, n, &(&1 + n))
        end
      end)

    count_paths(ts, grid, y + 1)
  end
end
