{ target_properties - TARGET_PROPERTIES, the description of the machine
  the code is for.  Each compilation starts from one of four read-only
  descriptions (the section target_properties_read_only); kernel-mode
  code takes the kernel's register conventions in place of the user's;
  some CPU revisions limit three values to 16 bits.

  Image addresses (DOMAIN C 6.9; the unit is the same in both binaries):
    cc.m68k   cc.a88k
    0x0B6328  0x0B9DF0  target_properties$begin_compilation
    0x0B637E  0x0B9E46  target_properties$kernel_mode_code
    0x0B63B2  0x0B9E7A  target_properties$cpu_rev_specific
    A5 0x2CE528 (cc.m68k), 0x44E6AC (cc.a88k): the module's data, the
    current description (+0, 326 bytes) and 58 bytes no routine here uses
    (0x180 to emit's data).
    Section target_properties_read_only: cc.m68k 0x354A24, 0x520 bytes,
    four entries 328 bytes apart.

  Every routine is global and loads A5.
}
module target_properties;

%include 'us/us/ins/ubase.ins.pas';
%include 'us/us/ins/coff.ins.pas';
%include 'lang/lang/source/globals.ins.pas';
%include 'lang/lang/source/at_lib_dsc.ins.pas';

define
  target_properties;                    { +0 (declared extern in
                                          target_properties.ins.pas) }

var (target_properties_read_only)
  { The four entries, the same in both binaries. }
  target_table: array [0..3] of target_properties_$t := [
    { 0: the m68k }
    [
      p_0 := [0, 0, 0, 0], p_10 := 0, p_14 := [-1, -1, 0, 15, 16, 15, 0, 0],
      p_34 := 0, p_38 := [-1, 0, 7, 8, 7, 0, 0, 0], p_58 := 3,
      p_5c := 16#7FFFFFFF, p_60 := 16#80000000, p_64 := [127, -128],
      p_6c := 16#7FFFFFFF, p_70 := 16#80000000, p_74 := [0, 0], p_7c := true,
      p_7d := false, p_7e := true, p_7f := false,
      p_80 := [false, true, true, false], p_84 := true, p_85 := false,
      p_86 := [false, false], p_88 := 60000, p_8c := 4, p_90 := 4,
      p_94 := [4, 0], p_9c := -1, p_a0 := [12, 18, -4], p_ac := nil,
      p_b0 := [0, 0], p_b8 := [6, 6], p_bc := [true, true], p_be := false,
      p_bf := false, p_c0 := true, p_c1 := false, p_c2 := false,
      p_c3 := false, p_c4 := [16#5FFFFFFF, 16#77FFFFFF, 16#7FFFFFFF],
      user_mode := [m_0 := [2..7], m_8 := [0, 1], m_10 := [],
      m_18 := [2..7, 10..13], m_1c := [0, 1, 8, 9, 14, 15], m_20 := [],
      m_24 := [3, 13..16], m_28 := 0, m_29 := 14], p_fa := [0, 0, 0, 0, 0, 0],
      kernel_mode := [m_0 := [2..7], m_8 := [0, 1], m_10 := [],
      m_18 := [2..7, 10..13], m_1c := [0, 1, 8, 9, 14, 15], m_20 := [],
      m_24 := [3, 13..16], m_28 := 0, m_29 := 14],
      p_12a := [255, 255, 255, 255, 0, 0], p_130 := 255, p_131 := 255,
      p_132 := [255, 255, 255, 13, 255, 255, 8, 9], p_13a := 14, p_13b := 255,
      p_13c := [16#8000, 16#8000], p_144 := 1],
    { 1 }
    [
      p_0 := [0, 0, 0, 0], p_10 := 1, p_14 := [0, -1, 1, 31, 31, 31, 0, 0],
      p_34 := 1, p_38 := [0, 2, 31, 30, 31, 0, 0, 3], p_58 := 0,
      p_5c := 32767, p_60 := -32768, p_64 := [0, 0], p_6c := 16#7FFFFFF,
      p_70 := -134217728, p_74 := [16#1FFFF, -131072], p_7c := false,
      p_7d := true, p_7e := false, p_7f := true,
      p_80 := [true, false, false, false], p_84 := false, p_85 := true,
      p_86 := [false, false], p_88 := 60000, p_8c := 8, p_90 := 8,
      p_94 := [32, 24], p_9c := 16, p_a0 := [-1, -1, 4], p_ac := nil,
      p_b0 := [16, 16], p_b8 := [7, 7], p_bc := [false, false], p_be := true,
      p_bf := false, p_c0 := false, p_c1 := false, p_c2 := false,
      p_c3 := false, p_c4 := [16#5FFF, 16#77FF, 32767],
      user_mode := [m_0 := [4..15], m_8 := [2, 3, 16..31], m_10 := [0, 1],
      m_18 := [5..21], m_1c := [1, 2, 22..31], m_20 := [0, 3, 4],
      m_24 := [3, 13..16], m_28 := 0, m_29 := 2], p_fa := [0, 0, 0, 0, 0, 0],
      kernel_mode := [m_0 := [4..15], m_8 := [2, 3, 16..31], m_10 := [0, 1],
      m_18 := [5..21], m_1c := [1, 2, 22..31], m_20 := [0, 3, 4],
      m_24 := [3, 13..16], m_28 := 0, m_29 := 2],
      p_12a := [255, 255, 16, 22, 28, 28], p_130 := 255, p_131 := 27,
      p_132 := [27, 1, 31, 21, 4, 3, 30, 29], p_13a := 2, p_13b := 255,
      p_13c := [16#80000, -1], p_144 := 1],
    { 2 }
    [
      p_0 := [0, 0, 0, 0], p_10 := 2, p_14 := [0, -1, 1, 31, 31, 31, 0, 0],
      p_34 := 1, p_38 := [0, 8, 63, 56, 63, 0, 0, 255], p_58 := 3,
      p_5c := 16#1FFF, p_60 := -8192, p_64 := [15, -16], p_6c := 16#3FFFF,
      p_70 := -262144, p_74 := [16#1FFF, -8192], p_7c := false, p_7d := true,
      p_7e := true, p_7f := true, p_80 := [true, false, false, false],
      p_84 := false, p_85 := true, p_86 := [false, false], p_88 := 16000,
      p_8c := 32, p_90 := 32, p_94 := [32, 24], p_9c := 16,
      p_a0 := [24, 32, 4], p_ac := nil, p_b0 := [16, 16], p_b8 := [7, 7],
      p_bc := [false, true], p_be := true, p_bf := false, p_c0 := false,
      p_c1 := false, p_c2 := false, p_c3 := false,
      p_c4 := [16#17FF, 16#1DFF, 16#1FFF], user_mode := [m_0 := [24..39],
      m_8 := [8..23, 40..63], m_10 := [0..7], m_18 := [3..18],
      m_1c := [1, 19..26, 28..31], m_20 := [0, 2, 27], m_24 := [3, 13..16],
      m_28 := 0, m_29 := 30], p_fa := [0, 0, 0, 0, 0, 0],
      kernel_mode := [m_0 := [24..39], m_8 := [8..23, 40..63], m_10 := [0..7],
      m_18 := [3..18], m_1c := [1, 19..26, 28..31], m_20 := [0, 2, 27],
      m_24 := [3, 13..16], m_28 := 0, m_29 := 30],
      p_12a := [25, 28, 8, 19, 8, 28], p_130 := 7, p_131 := 15,
      p_132 := [24, 31, 29, 18, 27, 2, 29, 26], p_13a := 30, p_13b := 4,
      p_13c := [16#80000, -1], p_144 := 1],
    { 3: PRISM (cc.a88k's) }
    [
      p_0 := [0, 0, 0, 0], p_10 := 3, p_14 := [31, 30, 0, 29, 24, 31, 0, 0],
      p_34 := 16#C0000000, p_38 := [-1, 0, 63, 64, 63, 0, 0, 0], p_58 := 3,
      p_5c := 32767, p_60 := -32768, p_64 := [127, -128], p_6c := 16#7FFFF,
      p_70 := -524288, p_74 := [0, 0], p_7c := false, p_7d := true,
      p_7e := false, p_7f := true, p_80 := [true, false, false, true],
      p_84 := false, p_85 := true, p_86 := [false, false], p_88 := 60000,
      p_8c := 8, p_90 := 8, p_94 := [8, 24], p_9c := 16, p_a0 := [24, 28, 4],
      p_ac := nil, p_b0 := [16, 0], p_b8 := [7, 7], p_bc := [false, true],
      p_be := false, p_bf := true, p_c0 := false, p_c1 := false,
      p_c2 := false, p_c3 := false, p_c4 := [16#5FFF, 16#77FF, 32767],
      user_mode := [m_0 := [4..7, 52..63], m_8 := [0..3, 8..51], m_10 := [],
      m_18 := [10..21], m_1c := [0..9, 22, 23], m_20 := [24..31],
      m_24 := [3, 13..16], m_28 := 0, m_29 := 23], p_fa := [0, 0, 0, 0, 0, 0],
      kernel_mode := [m_0 := [], m_8 := [0..3], m_10 := [4..63],
      m_18 := [10..21], m_1c := [0..9, 22, 26], m_20 := [23..25, 27..31],
      m_24 := [3, 13..16], m_28 := 0, m_29 := 26],
      p_12a := [0, 1, 8, 4, 0, 0], p_130 := 255, p_131 := 19,
      p_132 := [9, 22, 1, 21, 24, 27, 2, 3], p_13a := 23, p_13b := 255,
      p_13c := [16#80000, 16#80000], p_144 := 1]];

{ target_properties$begin_compilation - take the description of target.

  0x0B6328, 0x56 bytes: target (a word) times 328 (`lsl.w #3' twice,
  `lsl.w #2', the sums) indexes the table at 0x354A24 (`movea.l #');
  326 bytes are copied to +0 (27 passes of 12 bytes and a word); then
  +0xAC := the address 0x35470C (at_lib_dsc + 0x1284). }

procedure target_properties$begin_compilation(
    target: integer);
begin
  target_properties := target_table[target];
  target_properties.p_ac := addr(at_lib_dsc_bytes[16#1284]);
end;

{ target_properties$kernel_mode_code - describe kernel-mode code.

  0x0B637E, 0x34 bytes: the 42 bytes at +0x100 copied to +0xD0 (5 passes
  of 8 and a word); +0x129 to +0x13A, +0x130 to +0x13B. }

procedure target_properties$kernel_mode_code;
begin
  target_properties.user_mode := target_properties.kernel_mode;
  target_properties.p_13a := target_properties.kernel_mode.m_29;
  target_properties.p_13b := target_properties.p_130;
end;

{ target_properties$cpu_rev_specific - adjust for the CPU revision flags.

  0x0B63B2, 0x9C bytes.  Only when +0x10 is 0: with flag bit 0, +0x5C and
  +0x6C := 32767, +0x60 and +0x70 := -32768, +0xC4 := 16#5FFF, 16#77FF,
  16#7FFF (12 bytes copied from the constant at 0x0B644E), +0x58 := 0 and
  +0x84 := 0; else +0x58 := 0 unless bit 3, and with bit 9 or 10
  (16#600) the same 16-bit limits as for bit 0.

  Not known from the original:
  - how the three limits were written (the image copies a 12-byte
    constant; written here as three assignments). }

procedure target_properties$cpu_rev_specific(
    flags: integer);
begin
  if target_properties.p_10 = 0 then begin
    if (flags & 1) <> 0 then begin
      target_properties.p_5c := 32767;
      target_properties.p_60 := -32768;
      target_properties.p_6c := 32767;
      target_properties.p_70 := -32768;
      target_properties.p_c4[0] := 16#5FFF;
      target_properties.p_c4[1] := 16#77FF;
      target_properties.p_c4[2] := 16#7FFF;
      target_properties.p_58 := 0;
      target_properties.p_84 := false;
    end
    else begin
      if (flags & 8) = 0 then
        target_properties.p_58 := 0;
      if (flags & 16#600) <> 0 then begin
        target_properties.p_5c := 32767;
        target_properties.p_60 := -32768;
        target_properties.p_6c := 32767;
        target_properties.p_70 := -32768;
        target_properties.p_c4[0] := 16#5FFF;
        target_properties.p_c4[1] := 16#77FF;
        target_properties.p_c4[2] := 16#7FFF;
      end;
    end;
  end;
end;
