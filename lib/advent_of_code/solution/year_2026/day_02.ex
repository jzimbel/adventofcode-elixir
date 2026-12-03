defmodule AdventOfCode.Solution.Year2026.Day02 do
  def part1(input) do
    (for <<c <- input>>, n = normalize(c), reduce: %{prev: 0, dist: 0} do
       acc -> %{prev: n, dist: acc.dist + dist(acc.prev, n)}
     end).dist
  end

  def part2(input) do
    freqs =
      for <<c <- input>>, n = normalize(c), reduce: %{} do
        acc -> Map.update(acc, n, 1, &(&1 + 1))
      end

    sorted_freqs = for n <- [0, 5, 4, 3, 2, 1], freq = freqs[n], do: {n, freq}

    {sorted_freqs, 0}
    |> Stream.unfold(&unfold_p2/1)
    |> Enum.sum()
  end

  defp unfold_p2({[], _prev}), do: nil
  defp unfold_p2({[{n, count} | rest], n}), do: {dist(n, n) * count, {rest, n}}
  defp unfold_p2({[{n, count} | rest], prev}), do: {dist(prev, n), {[{n, count - 1} | rest], n}}

  defp dist(prev, c), do: if((n = c - prev) > 0, do: n, else: 6 + n)

  for {color, n} <- Enum.with_index(~c"roygbv") do
    defp normalize(unquote(color)), do: unquote(n)
  end

  defp normalize(?\n), do: nil
end
