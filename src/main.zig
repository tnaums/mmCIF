const std = @import("std");
const Io = std.Io;

const mmCIF = @import("root.zig");


pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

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
            const a = try mmCIF.parseATOM(gpa, line);
//            defer a.deinit(gpa);
            std.debug.print("{any}\n", .{a});
        }
    }
}

    //     if (std.mem.startsWith(u8, line, "ATOM")) {
    //         var fields = std.mem.tokenizeAny(u8, line, &std.ascii.whitespace);
    //         _ = fields.next(); //ATOM            
    //         const id_string = fields.next().?;
    //         const id: u32 = try std.fmt.parseInt(u32, id_string, 10);

    //         if (fields.next()) |field| { // Element of ATOM
    //             const type_symbol:  mmCIF.Element = std.meta.stringToEnum(mmCIF.Element, field) orelse mmCIF.Element.X;
    //             std.debug.print("{d:>5} {any} ", .{ id, type_symbol });
    //         }

    //         const label_atom_id = fields.next().?; // element specific
    //         std.debug.print("{s:<3} ", .{label_atom_id});
    //         _ = fields.next(); // empty .
    //         if (fields.next()) |field| { // AminoAcids
    //             const label_comp_id:  mmCIF.AminoAcids = std.meta.stringToEnum(mmCIF.AminoAcids, field) orelse mmCIF.AminoAcids.XXX;
    //             std.debug.print("{any} ", .{label_comp_id});
    //         }
    //         if (fields.next()) |field| {
    //             const label_asym_id = field;
    //             std.debug.print("{s} ", .{label_asym_id});
    //         }
    //         _ = fields.next();
    //         if (fields.next()) |field| {
    //             const label_seq_id_string = field;
    //             const label_seq_id = try std.fmt.parseInt(u16, label_seq_id_string, 10);
    //             std.debug.print("{d:<3} ", .{label_seq_id});
    //         }
    //         _ = fields.next(); //pdbx_PDB_ins_code '?'
    //         var coordinates: mmCIF.Cartn = undefined;
    //         if (fields.next()) |field| {
    //             coordinates.x = try std.fmt.parseFloat(f32, field);
    //         }
    //         if (fields.next()) |field| {
    //             coordinates.y = try std.fmt.parseFloat(f32, field);
    //     }
    //         if (fields.next()) |field| {
    //             coordinates.z = try std.fmt.parseFloat(f32, field);
    //         }
    //         std.debug.print("{d:<.3} {d:<.3} {d:<.3} ", .{ coordinates.x, coordinates.y, coordinates.z });


    //         var occupancy: f32 = undefined;
    //         if (fields.next()) |field| {
    //             occupancy = try std.fmt.parseFloat(f32, field);
    //         }
    //         std.debug.print("{d} ", .{occupancy});            


    //         var B_iso_or_equiv: f32 = undefined;
    //             if (fields.next()) |field| {
    //                 B_iso_or_equiv = try std.fmt.parseFloat(f32, field);
    //         }
    //         std.debug.print("{d} ", .{B_iso_or_equiv});
    //         std.debug.print("\n", .{});
    //     }
    // }
