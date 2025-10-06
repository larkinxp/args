const std = @import("std");

pub const Iterator = struct {
    position: usize = 1, // skip argv[0]
    argv: [][*:0]u8,
    with_values: [][]const u8, // args that have a value (--quality 75) rather an on/off arg (--ignore-warnings), just pass the "quality" name of the arg

    pub fn init(with_values: [][]const u8) @This() {
        const argv = std.os.argv;
        return .{
            .argv = argv,
            .with_values = with_values,
        };
    }

    pub fn peekDoubleLast(self: *@This()) ?[]const u8 {
        if (self.position == 1) return null;
        const peek_position = self.position - 2;
        if (peek_position < self.argv.len) {
            return std.mem.span(self.argv[peek_position]);
        }
        return null;
    }

    pub fn peekNext(self: *@This()) ?[]const u8 {
        const peek_position = self.position + 1;
        if (peek_position < self.argv.len) {
            return std.mem.span(self.argv[peek_position]);
        }
        return null;
    }

    pub fn next(self: *@This()) ?[]const u8 {
        defer self.position += 1;
        if (self.position < self.argv.len) {
            return std.mem.span(self.argv[self.position]);
        }
        return null;
    }

    fn withoutHyphens(text: []const u8) []const u8 {
        if (std.mem.startsWith(u8, text, "-")) {
            const pos: usize = if (text.len > 1 and text[1] == '-') 2 else 1;
            return text[pos..];
        }
        return text;
    }

    pub fn nextArg(self: *@This()) !?struct { []const u8, ?[]const u8 } {
        while (self.next()) |arg| {
            if (std.mem.startsWith(u8, arg, "-")) {
                const name = @This().withoutHyphens(arg);
                if (self.isNamedArg(name)) {
                    const next_value = self.next() orelse return error.ArgHasNoValue;
                    return .{ name, next_value };
                }
                return .{ name, null };
            }
        }
        return null;
    }

    fn isNamedArg(self: *@This(), name: []const u8) bool {
        for (self.with_values) |value| {
            if (std.mem.eql(u8, name, value)) {
                return true;
            }
        }
        return false;
    }

    pub fn nextPositional(self: *@This()) ?[]const u8 {
        while (self.next()) |arg| {
            if (std.mem.startsWith(u8, arg, "-")) {
                continue;
            }
            const last_arg = self.peekDoubleLast() orelse "";
            if (std.mem.startsWith(u8, last_arg, "-")) {
                const name = @This().withoutHyphens(last_arg);
                if (self.isNamedArg(name)) {
                    continue;
                }
            }
            return arg;
        }
        return null;
    }

    pub fn reset(self: *@This()) void {
        self.position = 1; // skip argv[0]
    }
};
