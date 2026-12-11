# use a list rn, use bits later
from pprint import pprint
from functools import reduce

Coord = tuple[int, int]  # In y x
ACoord = tuple[int, int]  # Not really, A bad recursive type
Grid = list[str]


def split_subgrids(subgrid: Grid) -> list[Grid]:
    barriers = []
    for i in range(len(subgrid[0])):
        if reduce(lambda acc, line: acc and line[i] == "#", subgrid, True):
            barriers.append(i)

    grids = [
        list(map(lambda v: v[barriers[i] : barriers[i + 1] + 1], subgrid))
        for i in range(len(barriers) - 1)
    ]

    return grids


def parse(input: str) -> list[list[Grid]]:
    megagrids = []  # list of grids to be prod
    subgrids = []  # sub list of grids to be sub
    for line in input.split("\n"):
        if line == "":
            megagrids.append(split_subgrids(subgrids))
            subgrids = []
            continue
        subgrids.append(line)
    print(subgrids)
    # megagrids.append(split_subgrids(subgrids)) # needed for the example ?

    return megagrids


def noneidx(lst, id):
    if id < 0 or id > len(lst) - 1:
        return None
    return lst[id]


up = lambda cur, grid: (
    (e[cur[1]], (cur[0] + 1, cur[1])) if (e := noneidx(grid, cur[0] + 1)) else None
)
down = lambda cur, grid: (
    (e[cur[1]], (cur[0] - 1, cur[1])) if (e := noneidx(grid, cur[0] - 1)) else None
)
left = lambda cur, grid: (
    (e, (cur[0], cur[1] - 1)) if (e := noneidx(grid[cur[0]], cur[1] - 1)) else None
)
right = lambda cur, grid: (
    (e, (cur[0], cur[1] + 1)) if (e := noneidx(grid[cur[0]], cur[1] + 1)) else None
)

# Source - https://stackoverflow.com/a/47179851
# Posted by sagacity, modified by community. See post 'Timeline' for change history
# Retrieved 2026-12-10, License - CC BY-SA 4.0


# Only because I was lazy
def flatten(data):
    if isinstance(data, tuple):
        if len(data) == 0:
            return ()
        else:
            return flatten(data[0]) + flatten(data[1:])
    else:
        return (data,)


def path_find(grid: Grid, src: Coord, dest: Coord):
    """
    Looking at the input I don't think I will be hurt too much if I implement the dumbest thing
    DFS it is (If my Algorithms professor saw this I wouldn't blame him for failing me)
    """

    found: list[Coord] = []
    queue: list[tuple[Coord, ACoord]] = [(src, ())]

    while len(queue) > 0:
        mcur = queue.pop()
        cur = mcur[0]
        if cur in found:
            continue
        found.append(cur)

        if grid[cur[0]][cur[1]] == "S":
            return len(flatten(mcur)) / 2

        if e := up(cur, grid):
            if e and e[0] == "." or e[0] == "S":
                queue.append((e[1], mcur))
        if e := down(cur, grid):
            if e and e[0] == "." or e[0] == "S":
                queue.append((e[1], mcur))
        if e := left(cur, grid):
            if e and e[0] == "." or e[0] == "S":
                queue.append((e[1], mcur))
        if e := right(cur, grid):
            if e and e[0] == "." or e[0] == "S":
                queue.append((e[1], mcur))

    return []


def find_robot_and_dest(grid: Grid) -> tuple[Coord, Coord]:

    dest: Coord = None
    src: Coord = None

    for j, line in enumerate(grid):
        if dest != None and src != None:
            break
        for i, c in enumerate(line):
            if dest != None and src != None:
                break
            if c == "@":
                src = (j, i)
            elif c == "S":
                dest = (j, i)

    if src == None:
        raise RuntimeError("No src")
    if dest == None:
        raise RuntimeError("No dest")

    return src, dest


def solve(data: str):
    megagrids = parse(data)

    prod = 1
    for subgrids in megagrids:
        s = 0
        for grid in subgrids:
            src, dest = find_robot_and_dest(
                grid
            )  # NOTE I think I might have got these in the wrong order, but the solution does not care
            path = path_find(grid, src, dest)
            print(src, dest, path)
            s += path - 1

        prod *= s

    return prod


data = """###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################"""

with open("input.txt") as file:
    data = file.read()

print(solve(data))
