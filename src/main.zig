const std = @import("std");
const Io = std.Io;

const Element = enum { C, H, N, O, S, X };

pub fn main(init: std.process.Init) !void {
    const io = init.io;
//    const gpa = init.gpa;

    const argv = try init.minimal.args.toSlice(init.arena.allocator());
    if (argv.len != 2) {
        std.debug.print("Usage: {s} <filename.cif>\n", .{argv[0]});
        return;
    }

    const filename = argv[1];

    const file = try std.Io.Dir.cwd().openFile(io, filename, .{});
    defer file.close(io);

    var buf: [1024]u8 = undefined;
    var reader = file.reader(io, &buf);

    while (try reader.interface.takeDelimiter('\n')) |line| {
        if (std.mem.startsWith(u8, line, "ATOM")) {
            var fields = std.mem.tokenizeAny(u8, line, &std.ascii.whitespace);            
            _ = fields.next();
            _ = fields.next();

            if (fields.next()) |field| {
                const e:  Element = std.meta.stringToEnum(Element, field) orelse Element.X;
                std.debug.print("{any} ", .{e});
            }
            std.debug.print("\n", .{});

        }
    }

}
