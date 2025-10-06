//! This file is for testing only.
const std = @import("std");
const Iterator = @import("args").Iterator;

pub fn main() !void {
    var with_values = [_][]const u8{"name"};
    var iterator = Iterator.init(&with_values);
    while (iterator.next()) |arg| {
        std.debug.print("next: {s}\n", .{arg});
    }

    iterator.reset();
    while (try iterator.nextArg()) |arg| {
        std.debug.print("nextArg: {s} = {any}\n", .{ arg[0], arg[1] });
    }

    iterator.reset();
    while (iterator.nextPositional()) |arg| {
        std.debug.print("nextPositional: {s}\n", .{arg});
    }
}
