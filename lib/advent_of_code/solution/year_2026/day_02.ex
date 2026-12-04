defmodule AdventOfCode.Solution.Year2026.Day02 do
  @colors ~c"oygbvr"
  @color_count length(@colors)
  @r_index Enum.find_index(@colors, &(&1 == ?r))

  @type color_index :: non_neg_integer

  def part1(input) do
    (for <<c <- input>>, n = to_index(c), reduce: %{prev: @r_index, dist: 0} do
       acc -> %{prev: n, dist: acc.dist + dist(acc.prev, n)}
     end).dist
  end

  def part2(input) do
    sorted_freqs =
      for <<c <- input>>, n = to_index(c), reduce: %{} do
        acc -> Map.update(acc, n, 1, &(&1 + 1))
      end
      |> Enum.sort_by(fn {n, _count} -> n end, :desc)

    {sorted_freqs, @r_index}
    |> Stream.unfold(&unfold_p2/1)
    |> Enum.sum()
  end

  @spec unfold_p2(acc) :: {dist :: pos_integer, next_acc :: acc} | nil
        when acc: {sorted_freqs :: [{color_index, pos_integer}], prev_n :: color_index}
  defp unfold_p2({[{n, count} | rest], n}), do: {@color_count * count, {rest, n}}
  defp unfold_p2({[{n, count} | rest], prev}), do: {dist(prev, n), {[{n, count - 1} | rest], n}}
  defp unfold_p2({[], _prev}), do: nil

  @spec dist(color_index, color_index) :: pos_integer
  defp dist(prev, n), do: if((d = n - prev) > 0, do: d, else: @color_count + d)

  @spec to_index(byte) :: color_index | nil
  for {color, n} <- Enum.with_index(@colors) do
    defp to_index(unquote(color)), do: unquote(n)
  end

  defp to_index(?\n), do: nil
end
