const std = @import("std");
const Io = std.Io;

/// Defines elements. X is used for orelse value.
const Element = enum { C, H, N, O, S, X };

/// Defines the 20 amino acids as u5 values.
/// Letter 'X' is mapped to 20 and used to indicate STOP.
pub const AminoAcids = enum(u5) {
    ALA, //0b0_00_00,  0
    CYS, //0b0_00_01,  1
    ASP, //0b0_00_10,  2
    GLU, //0b0_00_11,  3
    PHE, //0b0_01_00,  4
    GLY, //0b0_01_01,  5
    HIS, //0b0_01_10,  6
    ILE, //0b0_01_11,  7
    LYS, //0b0_10_00,  8
    LEU, //0b0_10_01,  9
    MET, //0b0_10_10, 10
    ASN, //0b0_10_11, 11
    PRO, //0b0_11_00, 12
    GLN, //0b0_11_01, 13
    ARG, //0b0_11_10, 14
    SER, //0b0_11_11, 15
    THR, //0b1_00_00, 16
    VAL, //0b1_00_01, 17
    TRP, //0b1_00_10, 18
    TYR, //0b1_00_11, 19
    X, //0b1_01_00, 20 STOP
};

/// Cartesian coordinates for an atom.
const Cartn = struct {
    x: f32,
    y: f32,
    z: f32,
};

/// Describes a single ATOM
const Atom = struct {
    id: u32,
    type_symbol: Element,
    label_atom_id: []u8,
    label_comp_id: AminoAcids,
    label_asym_id: u8, // Chain identifier
    label_seq_id: u16, // Amino Acid number
    coordinates: Cartn,
};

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
            _ = fields.next(); //ATOM            
            const id_string = fields.next().?;
            const id: u32 = try std.fmt.parseInt(u32, id_string, 10);

            if (fields.next()) |field| { // Element of ATOM
                const type_symbol:  Element = std.meta.stringToEnum(Element, field) orelse Element.X;
                std.debug.print("{d:>5} {any} ", .{ id, type_symbol });
            }

            const label_atom_id = fields.next().?; // element specific
            std.debug.print("{s:<3} ", .{label_atom_id});
            _ = fields.next(); // empty .
            if (fields.next()) |field| { // AminoAcids
                const label_comp_id:  AminoAcids = std.meta.stringToEnum(AminoAcids, field) orelse AminoAcids.X;
                std.debug.print("{any} ", .{label_comp_id});
            }
            if (fields.next()) |field| {
                const label_asym_id = field;
                std.debug.print("{s} ", .{label_asym_id});
            }
            _ = fields.next();
            if (fields.next()) |field| {
                const label_seq_id_string = field;
                const label_seq_id = try std.fmt.parseInt(u16, label_seq_id_string, 10);
                std.debug.print("{d:<3} ", .{label_seq_id});
            }
            _ = fields.next(); //pdbx_PDB_ins_code '?'
            var coordinates: Cartn = undefined;
            if (fields.next()) |field| {
                coordinates.x = try std.fmt.parseFloat(f32, field);
            }
            if (fields.next()) |field| {
                coordinates.y = try std.fmt.parseFloat(f32, field);
        }
            if (fields.next()) |field| {
                coordinates.z = try std.fmt.parseFloat(f32, field);
            }
            std.debug.print("{d:<.3} {d:<.3} {d:<.3} ", .{ coordinates.x, coordinates.y, coordinates.z });
            std.debug.print("\n", .{});            
            

        }
    }

}
