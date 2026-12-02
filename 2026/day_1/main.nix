with builtins;
let
  jtrace = a: trace (toJSON a) a;
  lib =
    (import (fetchTarball "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst") { }).pkgs.lib;

  imax = foldl' lib.max 0;
  imin = foldl' lib.min 1000; # ids seem to be under this

  # impl

  parseInput = a: map lib.toInt (filter (a: a != "") (lib.flatten (split "\n" a)));
  getCounts =
    ids:
    foldl' (
      acc: cur:
      let
        c = toString cur;
      in
      acc // { ${c} = if acc ? ${c} then acc.${c} + 1 else 1; }
    ) { } ids;
  extractElementWithCount =
    max_count: counts: elemAt (attrNames (lib.filterAttrs (_: v: v == max_count) counts)) 0;
  removeElementWithCount = filtered: counts: lib.filterAttrs (k: _: k != filtered) counts;

  solve =
    ids: relation:
    let
      counts = getCounts ids;

      # i dont like what i did here too
      count_1 = relation (attrValues counts);
      filtered_1 = extractElementWithCount count_1 counts;
      counts_1 = removeElementWithCount filtered_1 counts;

      count_2 = relation (attrValues counts_1);
      filtered_2 = extractElementWithCount count_2 counts_1;
      counts_2 = removeElementWithCount filtered_2 counts_1;

      count_3 = relation (attrValues counts_2);
      filtered_3 = extractElementWithCount count_3 counts_2;

      most_common = (
        map lib.toInt [
          filtered_1
          filtered_2
          filtered_3
        ]
      );
      solution = foldl' (a: b: a * b) 1 most_common;
    in
    solution;
in
# solve_1 (readFile ./input.txt)
[
  (solve (parseInput (readFile ./input.txt)) imax)
  (solve (parseInput (readFile ./input.txt)) imin)
]
