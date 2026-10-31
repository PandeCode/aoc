const std = @import("std");

const print = std.debug.print;

const examaple =
    \\L68
    \\L30
    \\R48
    \\L5
    \\R60
    \\L55
    \\L1
    \\L99
    \\R14
    \\L82
;

fn password(input: []const u8) isize {
    var zero_count: isize = 0;

    var pointer: isize = 50;

    var iter = std.mem.splitAny(u8, input, "\n");
    while (iter.next()) |line| {
        if (line.len < 2) continue;

        const num = std.fmt.parseInt(isize, line[1..], 10) catch @panic("parse fail");
        if (line[0] == 'L') {
            const diff = pointer -% num;
            pointer = @mod(diff, 100);
        } else {
            const sum = pointer + num;
            pointer = @mod(sum, 100);
        }
        if (pointer == 0) zero_count += 1;
    }

    return zero_count;
}

fn betterPassword(input: []const u8) isize {
    var zero_count: isize = 0;

    var pointer: isize = 50;

    var iter = std.mem.splitAny(u8, input, "\n");
    while (iter.next()) |line| {
        if (line.len < 2) continue;

        const num = std.fmt.parseInt(isize, line[1..], 10) catch @panic("parse fail");
        if (line[0] == 'L') {
            for (0..@intCast(num)) |_| {
                pointer = @mod(pointer - 1, 100);
                if (pointer == 0) zero_count += 1;
            }
        } else {
            for (0..@intCast(num)) |_| {
                pointer = @mod(pointer + 1, 100);
                if (pointer == 0) zero_count += 1;
            }
        }
    }

    return zero_count;
}

test "example" {
    try std.testing.expectEqual(
        3,
        password(examaple),
    );
    try std.testing.expectEqual(
        6,
        betterPassword(examaple),
    );
}

pub fn main(init: std.process.Init) !void {
    const gpa = init.arena.allocator();
    const io = init.io;

    const input = try std.Io.Dir.cwd().readFileAlloc(io, "./input.txt", gpa, .unlimited);

    print("Password: {}\n", .{password(input)});
    print("Better Password: {}", .{betterPassword(input)});
}
