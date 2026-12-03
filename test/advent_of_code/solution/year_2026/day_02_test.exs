defmodule AdventOfCode.Solution.Year2026.Day02Test do
  use ExUnit.Case, async: true

  import AdventOfCode.Solution.Year2026.Day02

  setup do
    [
      input1: """
      obbvb
      """,
      input2: """
      roygbv
      """,
      input3: """
      vbgyor
      """,
      input4: """
      vvvvvv
      """,
      input5: """
      vrvbvg
      """,
      input6: """
      groovyyoyo
      """,
      input7: """
      roygbvroygbvroygbv
      """
    ]
  end

  test "part1", inputs do
    assert part1(inputs.input1) == 16
    assert part1(inputs.input2) == 11
    assert part1(inputs.input3) == 30
    assert part1(inputs.input4) == 35
  end

  test "part2", inputs do
    assert part2(inputs.input5) == 33
    assert part2(inputs.input6) == 55
    assert part2(inputs.input7) == 103
  end
end
