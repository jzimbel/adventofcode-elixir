defmodule AdventOfCode.Solution.Year2025.Day08 do
  use AdventOfCode.Solution.SharedParse

  @impl true
  def parse(input) do
    input
    |> String.split()
    |> Enum.map(fn line ->
      ~r/(\d+),(\d+),(\d+)/
      |> Regex.run(line, capture: :all_but_first)
      |> Enum.map(&String.to_integer/1)
      |> List.to_tuple()
    end)
  end

  def part1(jboxes, max_connections \\ 1000) do
    %{clusters: clusters} = jboxes |> cluster(max_connections: max_connections) |> Enum.at(-1)

    clusters
    |> Map.values()
    |> Enum.map(&MapSet.size/1)
    |> top_n(3)
    |> Enum.product()
  end

  defp top_n(enum, n) do
    (for el <- enum, reduce: %{tops: [], count: 0} do
       acc when acc.count < n -> %{tops: insert(acc.tops, el), count: acc.count + 1}
       acc -> update_in(acc.tops, &maybe_evict(&1, el))
     end).tops
  end

  defp insert([], el), do: [el]
  defp insert(tops, el) when el > hd(tops), do: [el | tops]
  defp insert([top | tops], el), do: [top | insert(tops, el)]

  defp maybe_evict([], _el), do: []
  defp maybe_evict(tops, el) when el > hd(tops), do: [el | Enum.drop(tops, -1)]
  defp maybe_evict([top | tops], el), do: [top | maybe_evict(tops, el)]

  def part2(jboxes) do
    %{edge: {{x1, _, _}, {x2, _, _}}} = jboxes |> cluster() |> Enum.at(-1)
    x1 * x2
  end

  defp cluster(jboxes, opts \\ []) do
    jbox_count = length(jboxes)
    edges = sorted_edges(jboxes)

    edges =
      case Keyword.fetch(opts, :max_connections) do
        {:ok, n} -> Enum.take(edges, n)
        :error -> edges
      end

    Stream.transform(edges, %{clusters: %{}, jbox_to_i: %{}, cur_i: 0}, fn
      {j1, j2} = edge, acc ->
        %{clusters: clusters, jbox_to_i: jbox_to_i, cur_i: cur_i} = acc

        if map_size(clusters) == 1 and MapSet.size(hd(Map.values(clusters))) == jbox_count do
          {:halt, nil}
        else
          acc =
            case {jbox_to_i[j1], jbox_to_i[j2]} do
              {nil, nil} ->
                %{
                  clusters: put_in(clusters[cur_i], MapSet.new([j1, j2])),
                  jbox_to_i: Map.merge(jbox_to_i, %{j1 => cur_i, j2 => cur_i}),
                  cur_i: cur_i + 1
                }

              {i, nil} ->
                %{
                  acc
                  | clusters: update_in(clusters[i], &MapSet.put(&1, j2)),
                    jbox_to_i: put_in(jbox_to_i[j2], i)
                }

              {nil, i} ->
                %{
                  acc
                  | clusters: update_in(clusters[i], &MapSet.put(&1, j1)),
                    jbox_to_i: put_in(jbox_to_i[j1], i)
                }

              {i, i} ->
                acc

              {i, j} ->
                {cluster_j, clusters} = Map.pop!(clusters, j)
                clusters = Map.update!(clusters, i, &MapSet.union(&1, cluster_j))
                jbox_to_i = Map.merge(jbox_to_i, Map.new(cluster_j, &{&1, i}))

                %{clusters: clusters, jbox_to_i: jbox_to_i, cur_i: cur_i}
            end

          {[%{edge: edge, clusters: acc.clusters}], acc}
        end
    end)
  end

  defp sorted_edges(jboxes, acc \\ [])

  defp sorted_edges([], acc), do: Enum.sort_by(acc, fn {j1, j2} -> dist(j1, j2) end)

  defp sorted_edges([j1 | jboxes], acc) do
    sorted_edges(jboxes, for(j2 <- jboxes, do: {j1, j2}) ++ acc)
  end

  defp dist({x1, y1, z1}, {x2, y2, z2}) do
    :math.sqrt((x1 - x2) ** 2 + (y1 - y2) ** 2 + (z1 - z2) ** 2)
  end
end
