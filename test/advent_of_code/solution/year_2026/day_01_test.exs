defmodule AdventOfCode.Solution.Year2026.Day01Test do
  use ExUnit.Case, async: true

  import AdventOfCode.Solution.Year2026.Day01

  setup do
    [
      input: """
      57
      57
      55
      57
      76
      78
      57
      45
      43
      78
      43
      76
      43
      78
      57
      45
      57
      76
      43
      43
      76
      """
    ]
  end

  test "part1", %{input: input} do
    result = input |> parse() |> part1()

    assert result == 186_276
  end

  @tag :skip
  test "part2", %{input: input} do
    result = input |> parse() |> part2()

    assert result == 193_050
  end
end
