defmodule AdventOfCode.Solution.Year2025.Day09Test do
  use ExUnit.Case, async: true

  import AdventOfCode.Solution.Year2025.Day09

  setup do
    [
      input: """
      7,1
      11,1
      11,7
      9,7
      9,5
      2,5
      2,3
      7,3
      """
    ]
  end

  test "part1", %{input: input} do
    result = input |> parse() |> part1()

    assert result == 50
  end

  test "part2", %{input: input} do
    result = input |> parse() |> part2()

    assert result == 24
  end
end
