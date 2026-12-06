const std = @import("std");

pub const NodeSet = std.AutoHashMapUnmanaged(usize, void);

pub const Graph = struct {
    allocator: std.mem.Allocator,
    // id -> [ids]
    adjacent: std.AutoHashMap(usize, NodeSet),

    pub fn init(allocator: std.mem.Allocator) Graph {
        return .{
            .allocator = allocator,
            .adjacent = std.AutoHashMap(usize, NodeSet).init(allocator),
        };
    }

    pub fn removeNode(self: *Graph, u: usize) void {
        // Take u's set out first so we don't mutate it while iterating
        var s = (self.adjacent.fetchRemove(u) orelse return).value;
        defer s.deinit(self.allocator);

        // Remove edges
        var it = s.keyIterator();
        while (it.next()) |n| {
            self.removeDirected(n.*, u);
        }
    }

    pub fn addEdge(self: *Graph, u: usize, v: usize) !void {
        try self.addDirected(u, v);
        try self.addDirected(v, u);
    }

    fn addDirected(self: *Graph, from: usize, to: usize) !void {
        const fromNodeSet = try self.adjacent.getOrPut(from);

        if (!fromNodeSet.found_existing) {
            fromNodeSet.value_ptr.* = .{};
        }

        try fromNodeSet.value_ptr.put(self.allocator, to, {});
    }

    fn removeDirected(self: *Graph, from: usize, to: usize) void {
        if (self.adjacent.getPtr(from)) |from_set| {
            _ = from_set.remove(to);
            if (from_set.count() == 0) {
                from_set.deinit(self.allocator);
                _ = self.adjacent.remove(from);
            }
        }
    }

    pub fn hasEdge(self: *const Graph, u: usize, v: usize) bool {
        if (self.adjacent.getPtr(u)) |n| {
            return n.contains(v);
        }

        return false;
    }

    pub fn neighbors(self: *const Graph, u: usize) ?*const NodeSet {
        return self.adjacent.getPtr(u);
    }

    pub fn nodeIterator(self: *const Graph) std.AutoHashMap(usize, NodeSet).KeyIterator {
        return self.adjacent.keyIterator();
    }

    pub fn clone(self: *const Graph) !Graph {
        var new_graph = Graph.init(self.allocator);
        try new_graph.adjacent.ensureTotalCapacity(self.adjacent.count());

        var it = self.adjacent.iterator();
        while (it.next()) |entry| {
            const node = entry.key_ptr.*;
            const neighbor_set = entry.value_ptr.*;

            // Clone the inner unmanaged NodeSet using the allocator
            const cloned_set = try neighbor_set.clone(self.allocator);
            try new_graph.adjacent.put(node, cloned_set);
        }

        return new_graph;
    }
};

pub fn solution1(inputGraph: *const Graph) !usize {
    var graph = try inputGraph.clone();

    var set: NodeSet = .empty;
    try set.ensureTotalCapacity(inputGraph.allocator, graph.adjacent.count());

    var nodeIt = graph.nodeIterator();
    while (nodeIt.next()) |node_ptr| {
        try set.put(inputGraph.allocator, node_ptr.*, {});
    }

    var edgeSet: NodeSet = .empty;

    while (set.size > 1) {
        edgeSet.clearRetainingCapacity();

        // Find edges
        var it = set.keyIterator();
        while (it.next()) |node_ptr| {
            const node = node_ptr.*;
            const neighbourCount = graph.neighbors(node).?.size;
            if (neighbourCount <= 3) {
                try edgeSet.put(inputGraph.allocator, node, {});
            }
        }

        // Remove edges
        it = edgeSet.keyIterator();
        while (it.next()) |node_ptr| {
            const node = node_ptr.*;
            _ = set.remove(node);
            graph.removeNode(node);
        }
    }

    var it = set.keyIterator();
    const only_item = it.next().?.*;

    return only_item;
}

pub const Coord = [2]i64;
pub const CoordOrientation = struct {
    axisSwap: bool,
    axisSign: [2]i64,
    offset: [2]i64,
};

pub fn orientedCoord(coord: Coord, orientation: CoordOrientation) Coord {
    const baseX = if (orientation.axisSwap) coord[1] else coord[0];
    const baseY = if (orientation.axisSwap) coord[0] else coord[1];
    return .{
        orientation.axisSign[0] * baseX + orientation.offset[0],
        orientation.axisSign[1] * baseY + orientation.offset[1],
    };
}

pub const Grid = struct {
    // Node ids row after row, so (x, y) -> cells[y * size + x]
    cells: []usize,
    size: usize,
    // Node id -> (x, y), the reverse of cells
    coords: std.AutoHashMap(usize, Coord),

    pub fn init(allocator: std.mem.Allocator, size: usize) !Grid {
        var coords = std.AutoHashMap(usize, Coord).init(allocator);
        try coords.ensureTotalCapacity(@intCast(size * size));
        return .{
            .cells = try allocator.alloc(usize, size * size),
            .size = size,
            .coords = coords,
        };
    }

    pub fn get(self: *const Grid, x: usize, y: usize) usize {
        return self.cells[y * self.size + x];
    }

    pub fn getCoords(self: *const Grid, node: usize) ?Coord {
        return self.coords.get(node);
    }

    pub fn put(self: *Grid, x: usize, y: usize, node: usize) !void {
        try self.coords.put(node, .{ @intCast(x), @intCast(y) });
        self.cells[y * self.size + x] = node;
    }
};

/// Maps every node of a square grid graph to (x, y), starting from a corner at (0, 0).
pub fn getGrid(graph: *const Graph) !Grid {
    // Find a corner
    var nodeIt = graph.nodeIterator();
    const corner = while (nodeIt.next()) |n| {
        if (graph.neighbors(n.*).?.count() == 2) break n.*;
    } else return error.NotAGrid;

    const gridCells = graph.adjacent.count();
    const size = std.math.sqrt(gridCells);
    std.debug.assert(size * size == gridCells);

    var grid = try Grid.init(graph.allocator, size);

    // Row 0: pick an edge, and follow it to the next corner
    var cornerIt = graph.neighbors(corner).?.keyIterator();
    const first = cornerIt.next().?.*;

    try grid.put(0, 0, corner);
    try grid.put(1, 0, first);

    var prev = corner;
    var cur = first;
    var edgeX: usize = 2;
    while (graph.neighbors(cur).?.count() != 2) : (edgeX += 1) {
        // In the set of neighbours, pick the next one that has 3 neighbours
        var it = graph.neighbors(cur).?.keyIterator();
        const next = while (it.next()) |n| {
            if (n.* != prev and graph.neighbors(n.*).?.count() <= 3) break n.*;
        } else return error.NotAGrid;

        prev = cur;
        cur = next;
        try grid.put(edgeX, 0, cur);
    }

    // Next rows: start below (0, y-1), then each node is the one touching both its left and upper neighbour
    for (1..size) |y| {
        const cornerUp = grid.get(0, y - 1);
        const start = unplacedNeighbour(graph, &grid, cornerUp, null, 4) orelse return error.NotAGrid;
        try grid.put(0, y, start);

        for (1..size) |x| {
            const left = grid.get(x - 1, y);
            const up = grid.get(x, y - 1);
            cur = unplacedNeighbour(graph, &grid, left, up, 4) orelse return error.NotAGrid;
            try grid.put(x, y, cur);
        }
    }

    return grid;
}

/// First neighbour of `node` without coordinates, with at most `max_count` neighbours, and adjacent to `also` if given.
fn unplacedNeighbour(graph: *const Graph, grid: *const Grid, node: usize, also: ?usize, max_count: usize) ?usize {
    var it = graph.neighbors(node).?.keyIterator();
    while (it.next()) |n| {
        if (grid.coords.contains(n.*)) continue;
        if (graph.neighbors(n.*).?.count() > max_count) continue;
        if (also) |a| if (!graph.hasEdge(n.*, a)) continue;
        return n.*;
    }
    return null;
}

pub const Ref = struct { node: usize, at: Coord };

pub fn orient(grid: *const Grid, refs: []const Ref) !CoordOrientation {
    // Note: assumes the first two refs are sufficiently and unevenly spaced
    const ref1 = grid.getCoords(refs[0].node) orelse return error.NotEnoughRefs;
    const ref2 = grid.getCoords(refs[1].node) orelse return error.NotEnoughRefs;

    const refXDiff = ref1[0] - ref2[0];
    const xDiff = refs[0].at[0] - refs[1].at[0];

    const refYDiff = ref1[1] - ref2[1];
    const yDiff = refs[0].at[1] - refs[1].at[1];

    // There is no scaling, so regardless of sign, x should match |x|, or its y
    const axisSwapped = @abs(refXDiff) != @abs(xDiff);

    // Signs are based on if they are strictly equal, otherwise they are inverted
    var axisSign: [2]i64 = undefined;
    if (axisSwapped) {
        axisSign[0] = if (refYDiff == xDiff) 1 else -1;
        axisSign[1] = if (refXDiff == yDiff) 1 else -1;
    } else {
        axisSign[0] = if (refXDiff == xDiff) 1 else -1;
        axisSign[1] = if (refYDiff == yDiff) 1 else -1;
    }

    // Calc position of ref1 with right sign and axis, to get offset
    const nonOffsetRef = orientedCoord(ref1, .{
        .axisSign = axisSign,
        .axisSwap = axisSwapped,
        .offset = .{ 0, 0 },
    });

    return .{
        .axisSign = axisSign,
        .axisSwap = axisSwapped,
        .offset = .{
            refs[0].at[0] - nonOffsetRef[0],
            refs[0].at[1] - nonOffsetRef[1],
        },
    };
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const path = if (args.len > 1) args[1] else "input.txt";

    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var buf: [4096]u8 = undefined;
    var reader = file.reader(io, &buf);

    // Note: some pieces of code should do deferred deallocation, but given this is a run-once script, the deallocation is done in one go c:
    const allocator = std.heap.smp_allocator;

    var graph = Graph.init(allocator);

    while (try reader.interface.takeDelimiter('\n')) |line| {
        const lineIdx = std.mem.indexOfScalar(u8, line, '-').?;
        const idStr = line[0..lineIdx];
        const id = try std.fmt.parseInt(usize, idStr, 10);

        const connections = line[lineIdx + 1 ..];
        var it = std.mem.splitScalar(u8, connections, ',');
        while (it.next()) |chunk| {
            const id2 = try std.fmt.parseInt(usize, chunk, 10);
            try graph.addEdge(id, id2);
        }
    }

    const s1 = try solution1(&graph);
    std.debug.print("Solution 1: {d}\n", .{s1});

    const grid = try getGrid(&graph);

    const refs = [_]Ref{
        .{ .node = 1, .at = .{ 47, 30 } },
        .{ .node = 2, .at = .{ 29, 59 } },
        // Note: the first two are sufficient
        // .{ .node = 3, .at = .{ 56, 35 } },
    };
    const orientation = try orient(&grid, &refs);

    const target: usize = 2026;
    const baseCoord = grid.coords.get(target) orelse return error.UnknownNode;
    const s2 = orientedCoord(baseCoord, orientation);
    std.debug.print("Solution 2: {d},{d}\n", .{ s2[0], s2[1] });
}
