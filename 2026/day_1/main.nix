with builtins;
let
  jtrace = a: trace (toJSON a) a;
  lib =
    (import (fetchTarball "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst") { }).pkgs.lib;

  isort = sort (p: q: p < q);
  imax = foldl' lib.max 0;

  # impl

  parseInput = a: isort (map lib.toInt (filter (a: a != "") (lib.flatten (split "\n" a))));

  solve_1 =
    ids:
    let
      counts = foldl' (
        acc: cur:
        let
          c = toString cur;
        in
        acc // { ${c} = if acc ? ${c} then acc.${c} + 1 else 1; }
      ) { } ids;

      getAt = max_count: counts: elemAt (attrNames (lib.filterAttrs (_: v: v == max_count) counts)) 0;
      removeCount = filtered_max: counts: lib.filterAttrs (k: _: k != filtered_max) counts;

      # i dont like what i did here too
      max_count_1 = imax (attrValues counts);
      filtered_max_1 = getAt max_count_1 counts;
      counts_1 = removeCount filtered_max_1 counts;

      max_count_2 = imax (attrValues counts_1);
      filtered_max_2 = getAt max_count_2 counts_1;
      counts_2 = removeCount filtered_max_2 counts_1;

      max_count_3 = imax (attrValues counts_2);
      filtered_max_3 = getAt max_count_3 counts_2;

      most_common = jtrace (
        map lib.toInt [
          filtered_max_1
          filtered_max_2
          filtered_max_3
        ]
      );
      solution = foldl' (a: b: a * b) 1 most_common;
    in
    solution;
in
# solve_1 (readFile ./input.txt)
solve_1 (parseInput (readFile ./input.txt))
