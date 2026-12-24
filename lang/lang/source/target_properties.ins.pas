{ lang/lang/source/target_properties.ins.pas - part of the compilers' common prelude
  (lang/lang/source/globals.ins.pas includes it).

  The interface of lang/lang/source/target_properties.pas.

  No Apollo copy survives; reconstructed from the DOMAIN C 6.9 binaries
  (docs/core-plan.md).
}

{ TARGET_PROPERTIES - the description of the machine the code is for: one
  record (target_properties.pas's data), copied at the start of each
  compilation from one of four read-only entries and then adjusted for
  kernel-mode code and the CPU revision.  The layout is the same in
  cc.m68k and cc.a88k (their tables differ).

  Field names: what the image says of a field is only its offset and
  width, so the fields are named by offset until the units that use them
  are translated (the users of each are in docs/globals-cc.*.md).

  Not known from the original: every name here. }

{ TODO(pascal) target_properties_$t's fields are named by offset

  The record is 326 bytes (begin_compilation copies 27 x 12 + 2; the
  read-only entries are 328 apart).  A char array of two or more is word
  aligned, so odd single bytes are declared as chars on their own.  The fields declared are those some
  routine reads or writes with their widths; the spans between are typed
  by what the four entries hold.  Name and type them as their users are translated. }

type
  { A target's number. }
  target_properties$target_t = 0..3;

  { 42 bytes, copied whole by kernel_mode_code (+0x100 to +0xD0):
    the routine options a routine takes when neither it nor an
    enclosing routine gives them (attributes.pas's
    attr_compute_routine_options: the three 8-byte sets at +0, +8,
    +0x10 and the three longword sets at +0x18..+0x20, laid out as
    attributes.ins.pas's attr_rtn_opts_t). }
  target_properties_$mode_t = record
    m_0: set of 0..63;                  { +0 }
    m_8: set of 0..63;                  { +8 }
    m_10: set of 0..63;                 { +0x10 }
    m_18: set of 0..31;                 { +0x18 }
    m_1c: set of 0..31;                 { +0x1C }
    m_20: set of 0..31;                 { +0x20 }
    m_24: set of 0..31;                 { +0x24 }
    m_28: [byte] 0..255;                { +0x28 }
    m_29: [byte] 0..255;                { +0x29 }
  end;

  target_properties_$t = [aligned(2)] record
    p_0: array [0..3] of integer32;     { +0 }
    p_10: integer32;                    { +0x10: 6 units (debug_sym_dmp
                                          reads the word at +0x12) }
    { The integer registers and, from +0x38, the floating ones: the
      register that is always 0 (-1: none), another, the first, the
      last and how many, and four more; +0x34 looks like a set. }
    p_14: array [0..7] of [long] -1..255;    { +0x14 (cc.a88k's back end reads
                                          words and longwords here) }
    p_34: integer32;                    { +0x34 }
    p_38: array [0..7] of [long] -1..255;    { +0x38 }
    p_58: integer32;                    { +0x58 }
    p_5c: integer32;                    { +0x5C: cpu_rev_specific: 32767 }
    p_60: integer32;                    { +0x60: -32768 }
    p_64: array [0..1] of integer32;    { +0x64 }
    p_6c: integer32;                    { +0x6C: 32767 }
    p_70: integer32;                    { +0x70: -32768 }
    p_74: array [0..1] of integer32;    { +0x74 }
    p_7c: boolean;                      { +0x7C }
    p_7d: boolean;                      { +0x7D }
    p_7e: boolean;                      { +0x7E }
    p_7f: boolean;                      { +0x7F: a boolean (tst.b, bmi), 7
                                          units }
    p_80: array [0..3] of boolean;      { +0x80 }
    p_84: boolean;                      { +0x84: a boolean (tst.b, bmi:
                                          opt_assign's ok_node; delay) }
    p_85: boolean;                      { +0x85 }
    p_86: array [0..1] of boolean;      { +0x86 }
    p_88: integer32;                    { +0x88 }
    p_8c: integer32;                    { +0x8C }
    p_90: integer32;                    { +0x90 }
    p_94: array [0..1] of integer32;    { +0x94 }
    p_9c: integer32;                    { +0x9C: added to an argument
                                          block location's offset (the
                                          ISC's rule 20: -1, 16, 16, 16
                                          in the four entries) }
    p_a0: array [0..2] of integer32;    { +0xA0 }
    p_ac: univ_ptr;                     { +0xAC: into at_lib_dsc }
    p_b0: array [0..1] of integer32;    { +0xB0 }
    p_b8: array [0..1] of integer;      { +0xB8 }
    p_bc: array [0..1] of boolean;      { +0xBC }
    p_be: boolean;                      { +0xBE: a boolean (tst.b, bpl:
                                          cc.a88k's lst and asm print a
                                          literal pool displacement as a
                                          number when set, as an address
                                          otherwise) }
    p_bf: boolean;                      { +0xBF }
    p_c0: boolean;                      { +0xC0 }
    p_c1: boolean;                      { +0xC1: lir, lir_main }
    p_c2: boolean;                      { +0xC2 }
    p_c3: boolean;                      { +0xC3 }
    p_c4: array [0..2] of integer32;    { +0xC4: three limits }
    user_mode: target_properties_$mode_t;    { +0xD0 }
    p_fa: packed array [0..5] of 0..255; { +0xFA }
    kernel_mode: target_properties_$mode_t;  { +0x100 }
    { Register numbers, 255 for none, to +0x139. }
    p_12a: packed array [0..5] of 0..255;    { +0x12A }
    p_130: [byte] 0..255;               { +0x130 }
    p_131: [byte] 0..255;               { +0x131 }
    p_132: packed array [0..7] of 0..255;    { +0x132 }
    p_13a: [byte] 0..255;               { +0x13A: the default of a
                                          routine options' +0x28
                                          (attributes) }
    p_13b: [byte] 0..255;               { +0x13B }
    p_13c: array [0..1] of integer32;   { +0x13C }
    p_144: integer;                     { +0x144 }
  end;

var
  { target_properties.pas's data, +0. }
  target_properties: extern target_properties_$t;

{ TARGET_PROPERTIES$BEGIN_COMPILATION - take the description of target
  (0..3).  0x0B6328: target a word by value. }
procedure target_properties$begin_compilation(
    target: target_properties$target_t); options(val_param); extern;

{ TARGET_PROPERTIES$KERNEL_MODE_CODE - describe kernel-mode code.
  0x0B637E. }
procedure target_properties$kernel_mode_code; extern;

{ TARGET_PROPERTIES$CPU_REV_SPECIFIC - adjust for the CPU revision flags.
  0x0B63B2: flags a word by value. }
procedure target_properties$cpu_rev_specific(
    flags: integer); options(val_param); extern;
