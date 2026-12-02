defmodule AdventOfCode.Solution.Year2026.Day01 do
  use AdventOfCode.Solution.SharedParse

  @impl true
  def parse(input), do: String.split(input)

  def part1(ids), do: solve(ids, :desc)
  def part2(ids), do: solve(ids, :asc)

  defp solve(ids, dir) do
    ids
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_id, count} -> count end, dir)
    |> Enum.take(3)
    |> Enum.product_by(fn {id, _count} -> String.to_integer(id) end)
  end
end
