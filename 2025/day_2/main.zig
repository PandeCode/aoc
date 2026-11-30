const std = @import("std");

const print = std.debug.print;

const examaple =
    "11-22,95-115,998-1012,1188511880-1188511890,222220-222224,1698522-1698528,446443-446449,38593856-38593862,565653-565659,824824821-824824827,2121212118-2121212124";

fn isInvalidSimple(n: usize) bool {
    var buf: [1024]u8 = undefined;
    const str = std.fmt.bufPrint(&buf, "{}", .{n}) catch @panic("is 1024 not enough");

    if (str.len % 2 == 0) {
        const n2 = str.len / 2;

        const first = str[0..n2];
        const last = str[n2..];

        if (std.mem.eql(u8, first, last))
            return true;
    }

    return false;
}

fn isInvalidComplex(n: usize) bool {
    var buf: [1024]u8 = undefined;
    const str = std.fmt.bufPrint(&buf, "{}", .{n}) catch @panic("is 1024 not enough");

    var status = false;

    for (str, 0..) |c, i| {
        _ = c; // autofix
        _ = i; // autofix
    }

    return status;
}

fn addition(input: []const u8, invalidIdFunc: @TypeOf(isInvalidSimple)) usize {
    var sum: usize = 0;

    var iter = std.mem.splitAny(u8, input, ",");
    while (iter.next()) |line| {
        if (line.len < 3) continue;

        const splitter = std.mem.find(u8, line, "-").?;
        const start_str = line[0..splitter];
        const end_str = line[splitter + 1 ..];

        const start = std.fmt.parseInt(usize, start_str, 10) catch @panic("parse fail");
        const end = (std.fmt.parseInt(usize, end_str, 10) catch @panic("parse fail")) + 1;

        for (start..end) |i| {
            if (invalidIdFunc(i)) {
                sum += i;
            }
        }
    }

    return sum;
}

test "example" {
    try std.testing.expectEqual(
        1227775554,
        addition(examaple, isInvalidSimple),
    );
    try std.testing.expectEqual(
        4174379265,
        addition(examaple, isInvalidComplex),
    );
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.arena.allocator();
    const io = init.io;

    const raw = try std.Io.Dir.cwd().readFileAlloc(io, "./input.txt", gpa, .unlimited);
    const input = std.mem.trim(u8, raw, "\n");

    print("Simple:  {}\n", .{addition(input, isInvalidSimple)});
    print("Complex: {}\n", .{addition(input, isInvalidComplex)});
}
