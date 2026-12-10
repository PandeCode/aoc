function table.length(tbl)
	local count = 0
	for _, _ in pairs(tbl) do
		count = count + 1
	end
	return count
end

function table.contains(tbl, el)
	for _, v in pairs(tbl) do
		if v == el then
			return true
		end
	end
	return false
end

function range(a, b, s)
	local ret = {}
	for i = a, b, s do
		ret[i] = i
	end
	return ret
end

function fill(n, el)
	local ret = {}
	for i = 1, n, 1 do
		ret[i] = el
	end
	return ret
end

function filter(fn, tbl)
	local ret = {}
	for k, v in pairs(tbl) do
		if fn(k, v) then
			ret[k] = v
		end
	end
	return ret
end

function map(fn, tbl)
	local ret = {}
	for k, v in pairs(tbl) do
		ret[k] = fn(k, v)
	end
	return ret
end

function reduce(fn, tbl, acc)
	for k, v in pairs(tbl) do
		acc = fn(k, v, acc)
	end
	return acc
end

function table.insert_unique(tbl, val)
	if not table.contains(tbl, val) then
		table.insert(tbl, val)
	end
end

function list_tostring(list)
	local s = "{ "
	for _, v in ipairs(list) do
		s = s .. tostring(v) .. ", "
	end
	return s .. " }"
end

function table.tostring(tbl)
	local s = "{\n"
	for k, v in pairs(tbl) do
		s = s .. "    " .. tostring(k) .. " = " .. tostring(v) .. ", \n"
	end
	return s .. "}"
end

function prt(t)
	if type(t) == "table" then
		if t[1] ~= nil then
			print(list_tostring(t))
		else
			print(table.tostring(t))
		end
	else
		print(t)
	end
end

function build_graph(src)
	local t = {}
	for k, v in string.gmatch(src, "(%d+)-([%d,]+)") do
		t[tonumber( k )] = {}
		for n in string.gmatch(v, "(%d+)") do
			table.insert(t[tonumber(k)], tonumber( n ))
		end
	end

	-- add missing nodes
	for k, lst in pairs(t) do
		for _, el in ipairs(lst) do
			if t[tonumber( el )] == nil then
				t[tonumber( el )] = {}
			end
		end
	end

	-- add nodes to nodes
	for k1, v1 in pairs(t) do
		for k, v in pairs(t) do
			if k ~= k1 then
				if table.contains(v1, k) then
					table.insert_unique(v, k1)
				end
			end
		end
	end

	return t
end

function dijkstra(g, u, v)
	local dist = {}
	local prev = {}
	local q = {}

	for k in pairs(g) do
		dist[k] = math.huge
		q[k] = true
	end
	dist[u] = 0

	while next(q) do
		-- unvisited node with the smallest distance
		local cur
		for k in pairs(q) do
			if cur == nil or dist[k] < dist[cur] then
				cur = k
			end
		end

		-- reached the target, or everything left is unreachable
		if cur == v or dist[cur] == math.huge then
			break
		end
		q[cur] = nil

		for _, n in ipairs(g[cur]) do
			local alt = dist[cur] + 1
			if alt < dist[n] then
				dist[n] = alt
				prev[n] = cur
			end
		end
	end

	local path = {}
	if dist[v] == math.huge then
		return path
	end

	local node = v
	while node do
		table.insert(path, 1, node)
		node = prev[node]
	end
	return path
end

local input = [[7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3]]
input  = io.open("input.txt", "r"):read("*a")

local graph_adj_lst = build_graph(input)
local deg = filter(|k, v| -> #v == 2, graph_adj_lst)

local graph_to_string = |graph| ->
(reduce(|k, v, acc| -> (acc .. tostring(k) .. " = " .. list_tostring(v) .. ", \n"), graph, "{\n")  .. "}")


local function mid(path)
	return path[math.floor(#path / 2) + 1]
end

local corners = {}
for k in pairs(deg) do
	table.insert(corners, k)
end

-- sort by distance from the first corner: a, then b and c (adjacent), then d (opposite)
local first = corners[1]
local len = {}
for _, k in ipairs(corners) do
	len[k] = #dijkstra(graph_adj_lst, first, k)
end
table.sort(corners, |x, y| -> len[x] < len[y])
local a, b, c, d = unpack(corners)

local ac_mid = mid(dijkstra(graph_adj_lst, a, c))
local bd_mid = mid(dijkstra(graph_adj_lst, b, d))
local center = mid(dijkstra(graph_adj_lst, ac_mid, bd_mid))

print(center)
