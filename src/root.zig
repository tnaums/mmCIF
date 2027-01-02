//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
const Io = std.Io;

const mmCIFError = error{
    ParseATOMError,
};

/// Defines elements. X is used for orelse value.
pub const Element = enum { C, H, N, O, S, X };

/// Defines element types.
pub const Label_Atom_Id = enum {
    CE2,
    OG,
    OE2,
    CE3,
    NH1,
    CZ,
    CA,
    OG1,
    OD1,
    CE1,
    NE,
    CD1,
    CG2,
    SD,
    OE1,
    CG,
    CG1,
    O,
    CH2,
    NH2,
    ND1,
    CE,
    OXT,
    NZ,
    OH,
    CB,
    OD2,
    CZ2,
    NE1,
    ND2,
    NE2,
    C,
    CD2,
    N,
    CZ3,
    CD,
    SG,
};

/// Defines the 20 amino acids as u5 values, alphabetical by 1 letter code.
/// 'XXX' is mapped to 20 and used to indicate STOP.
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
    XXX, //0b1_01_00, 20 STOP
};

/// Chain identifiers
pub const Label_Asym_Id = enum(u2) { A, B, C, D };
pub const Auth_Asym_Id = enum(u2) { A, B, C, D };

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
    label_atom_id: Label_Atom_Id,
    label_comp_id: AminoAcids,
    label_asym_id: Label_Asym_Id, // Chain identifier
    label_seq_id: u16, // Amino Acid number
    coordinates: Cartn,
    occupancy: f32,
    B_iso_or_equiv: f32,
    auth_seq_id: u16, // Author Amino Acid number
    auth_asym_id: Auth_Asym_Id, // Author Chain identifier

    // pub fn deinit(self: Atom, allocator: std.mem.Allocator) void {
    //     allocator.free(self.label_atom_id);
    // }
};


pub fn parseATOM(allocator: std.mem.Allocator, entry: []const u8) !Atom {
    var field_slice = std.ArrayList([]const u8).empty;
    defer field_slice.deinit(allocator);
    
    var fields = std.mem.tokenizeAny(u8, entry, &std.ascii.whitespace);
    while (fields.next()) |value| {
        try field_slice.append(allocator, value);
    }

    if (field_slice.items.len != 18) return mmCIFError.ParseATOMError;

    return Atom{
        .id = try std.fmt.parseInt(u32, field_slice.items[1], 10),
        .type_symbol = std.meta.stringToEnum(Element, field_slice.items[2]).?,
        //      .label_atom_id = try allocator.dupe(u8, field_slice.items[3]),
        .label_atom_id = std.meta.stringToEnum(Label_Atom_Id, field_slice.items[3]).?,
        .label_comp_id = std.meta.stringToEnum(AminoAcids, field_slice.items[5]).?,
        .label_asym_id = std.meta.stringToEnum(Label_Asym_Id, field_slice.items[6]).?,
        .label_seq_id = try std.fmt.parseInt(u16, field_slice.items[8], 10),
        .coordinates = Cartn{
            .x = try std.fmt.parseFloat(f32, field_slice.items[10]),
            .y = try std.fmt.parseFloat(f32, field_slice.items[11]),
            .z = try std.fmt.parseFloat(f32, field_slice.items[12]),
        },
        .occupancy = try std.fmt.parseFloat(f32, field_slice.items[13]),
        .B_iso_or_equiv = try std.fmt.parseFloat(f32, field_slice.items[14]),
        .auth_seq_id = try std.fmt.parseInt(u16, field_slice.items[15], 10),
        .auth_asym_id = std.meta.stringToEnum(Auth_Asym_Id, field_slice.items[16]).?,
    };
}
