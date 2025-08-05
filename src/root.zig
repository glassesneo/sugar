const std = @import("std");
const testing = std.testing;

const StructField = std.builtin.Type.StructField;
const EnumField = std.builtin.Type.EnumField;

inline fn contains(comptime T: type, array: anytype, x: T) bool {
    for (array) |element| {
        if (element == x) return true;
    }
    return false;
}

inline fn containsString(array: anytype, x: []const u8) bool {
    for (array) |element| {
        if (std.mem.eql(u8, element, x)) return true;
    }
    return false;
}

pub fn Pick(comptime T: type, comptime keys: anytype) type {
    switch (@typeInfo(T)) {
        .@"struct" => |struct_info| {
            var fields: [struct_info.fields.len]StructField = undefined;
            var total: usize = 0;

            for (struct_info.fields) |field| {
                if (containsString(keys, field.name)) {
                    fields[total] = field;
                    total += 1;
                }
            }
            if (total == 0) @compileError("unexpect field name");

            return @Type(.{ .@"struct" = .{
                .layout = struct_info.layout,
                .backing_integer = struct_info.backing_integer,
                .fields = fields[0..total],
                .decls = struct_info.decls,
                .is_tuple = struct_info.is_tuple,
            } });
        },
        else => @compileError("Pick expects a struct type"),
    }
}

test "Pick" {
    const Book = struct {
        id: u32,
        title: []const u8,
        author: []const u8,
    };

    const BookInputData = Pick(Book, .{ "title", "author" });

    const data: BookInputData = .{
        .title = "Game Engine Architecture",
        .author = "Jason Gregory",
    };

    std.debug.print("{s}, {s}\n", .{ data.title, data.author });
}

pub fn Omit(comptime T: type, comptime keys: anytype) type {
    switch (@typeInfo(T)) {
        .@"struct" => |struct_info| {
            var fields: [struct_info.fields.len]StructField = undefined;
            var total: usize = 0;

            for (struct_info.fields) |field| {
                if (!containsString(keys, field.name)) {
                    fields[total] = field;
                    total += 1;
                }
            }
            if (total == 0) @compileError("unexpect field name");

            return @Type(.{ .@"struct" = .{
                .layout = struct_info.layout,
                .backing_integer = struct_info.backing_integer,
                .fields = fields[0..total],
                .decls = struct_info.decls,
                .is_tuple = struct_info.is_tuple,
            } });
        },
        else => @compileError("expects a struct type"),
    }
}

test "Omit" {
    const Book = struct {
        id: u32,
        title: []const u8,
        author: []const u8,
    };

    const BookInputData = Omit(Book, .{"id"});

    const data: BookInputData = .{
        .title = "Game Engine Architecture",
        .author = "Jason Gregory",
    };

    std.debug.print("{s}, {s}\n", .{ data.title, data.author });
}

pub fn Exclude(comptime T: type, keys: anytype) type {
    switch (@typeInfo(T)) {
        .@"enum" => |enum_info| {
            var fields: [enum_info.fields.len]EnumField = undefined;
            var total: usize = 0;

            for (enum_info.fields) |field| {
                if (!containsString(keys, field.name)) {
                    fields[total] = field;
                    total += 1;
                }
            }
            if (total == 0) @compileError("unexpect field name");

            return @Type(.{ .@"enum" = .{
                .tag_type = enum_info.tag_type,
                .fields = fields[0..total],
                .decls = enum_info.decls,
                .is_exhaustive = enum_info.is_exhaustive,
            } });
        },
        else => @compileError("expects a enum type"),
    }
}

test "Exclude" {
    const Grade = enum {
        A,
        B,
        C,
        D,
        F,
    };

    const SubGrade = Exclude(Grade, .{ "D", "F" });

    std.debug.print("{any}, {any}, {any}\n", .{ SubGrade.A, SubGrade.B, SubGrade.C });
}

pub fn Extract(comptime T: type, keys: anytype) type {
    switch (@typeInfo(T)) {
        .@"enum" => |enum_info| {
            var fields: [enum_info.fields.len]EnumField = undefined;
            var total: usize = 0;

            for (enum_info.fields) |field| {
                if (containsString(keys, field.name)) {
                    fields[total] = field;
                    total += 1;
                }
            }
            if (total == 0) @compileError("unexpect field name");

            return @Type(.{ .@"enum" = .{
                .tag_type = enum_info.tag_type,
                .fields = fields[0..total],
                .decls = enum_info.decls,
                .is_exhaustive = enum_info.is_exhaustive,
            } });
        },
        else => @compileError("expects a enum type"),
    }
}

test Extract {
    const Grade = enum {
        A,
        B,
        C,
        D,
        F,
    };

    const SubGrade = Extract(Grade, .{ "A", "B", "C" });

    std.debug.print("{any}, {any}, {any}\n", .{ SubGrade.A, SubGrade.B, SubGrade.C });
}
