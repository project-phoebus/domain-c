# Pascal Rev 8.89 code generation (cc.m68k / cc.a88k) vs dpc

The DOMAIN C 6.9 binaries were built with Pascal compiler Rev 8.89 (68K and
PRISM=>68K builds).  dpc models SR10.2's Rev 7.x (the kernel image).  This
translation runs dpc in best-effort mode; this file collects the Rev 8.89
forms met, with evidence, for a later dpc "Rev 8.89" profile.  Addresses are
cc.m68k unless marked.

## Prologue and epilogue

1. **A5 in every global routine of a module with data.**  A routine not
   declared `internal` loads its module's A5 (`lea abs.l,A5`) whether or
   not it uses it; `internal` and nested routines do not (they run on the
   caller's A5).  Over cc.m68k's module-level routines: referenced from
   another unit and loading A5 644, not loading 8; not referenced from
   another unit and not loading 877, loading 248 (taken to be global
   routines nobody outside calls).  `get_rlen` 0x0532D8 (uses no data),
   every `std_$` routine (std's data are 4 bytes no routine reads).
   SR10.2/dpc: A5 only when the routine uses the module's data.
   Consequence for the translation: a module-level routine with no A5 load
   was declared `internal`.
2. **Saves: one push each up to three registers, `movem` from four.**
   `pea (A5)` / `pea (An)` / `move.l Dn,-(SP)`, in the order A5, A4..A2,
   D7..D2 (`def_incomplete_su` 0x45650 `pea (A5); pea (A2); move.l
   D2,-(SP)`; `std_$round_up_to_multiple_of` 0x07333C `pea (A5); move.l
   D3,-(SP); move.l D2,-(SP)`); four or more `movem.l` (`std_$in_range_*`
   `movem.l D2-D4/A5,-(SP)`, `std_$append_integer` `movem.l
   D2-D5/A2/A5,-(SP)`).  The restores mirror it: one `move.l (d,A6),Rn` /
   `movea.l (d,A6),An` each, or `movem.l (d,A6),...`.  The `lea abs.l,A5`
   follows the saves.  SR10.2/dpc: `pea (A5)` only when A5 is the only
   register; otherwise `movem`.
3. **The result slot.**  A function's `link` reserves 4 bytes for the
   result (`link #-4`) though the result stays in D0
   (`std_$in_range_*`, `get_rlen`); a procedure with no locals has `link
   #0`.

## Code

4. **Loop heads aligned to 4 with 0x2048** (`movea.l A0,A0`, Apollo's fill
   word): `std_$append_string` 0x073466, `std_$append_integer` 0x0734C2,
   `def_incomplete_su` 0x04566E.  Not a difference: SR10.2 does the same
   and dpc emits `.balignw 4,0x2048` before a loop head.
5. **Loop-invariant addresses hoisted.**  `std_$append_integer` computes
   `s.body[start]`'s address once (`lea (1,A1,D2.l),A2`, 0x0734B2) before
   the repeat loop and stores each digit through A2.
6. **Value parameters loaded up front.**  Every by-value parameter the
   routine reads is loaded into a register at entry, last parameter first
   (`std_$in_range_*`: (16,A6), (12,A6), (8,A6) to D2, D0, D1;
   `diag_$write` 0x06845A loads all eleven); dpc reads them where used.
7. **Compare operands.**  `lower <= value` is `cmp.l value,lower; sle`
   with both in registers (std); dpc compares against the frame slot.
8. **Argument areas padded to a multiple of 4.**  A call whose arguments
   take 6, 10 or 14 bytes first does `subq.l #2,SP` and pops the rounded
   size: `gspace` 0x07D4F2 calling gspace32... (`subq.l #2,SP; move.w
   #4,-(SP)`, `addq.w #4,SP`), gspace32's `cgerr_no_source(28, 0)`
   0x07D530 (`subq.l #2,SP; clr.l -(SP); move.w #28,-(SP)`, `addq.w
   #8,SP`), compare_bytes 0x0988B4.  SR10.2/dpc push only the arguments.

## Data layout

9. **Module-level byte variables packed.**  il.pas's data has four
   booleans at +0xC0..+0xC3 (each read as a byte by other units), then a
   word at +0xC4; dpc gives each boolean its own word, so every later
   global of the module lies 4 bytes higher in dpc's layout than in the
   image.  The layout is internal to the program, so best effort keeps
   separate variables; a dpc profile would pack them.  (The image also
   leaves +0x142..+0x143 unused, where dpc puts the next word.)
10. **Consecutive stores of one constant to packed fields merged.**
    Statements that store the same constant to fields of one byte, word
    or longword become one `andi` (false, 0) or `ori` (true), the mask
    the union of the fields, adjacent or not:
    cargs_$init_option_defaults (cc.m68k 0x0B4AA8 `andi.w #0xFFE0`
    clears +0x27B bits 4..0, five booleans; cc.a88k, whose default sets
    bit 3, has `bclr #4; bset #3; andi.w #0xFFF8`), 0x0B4ABE `andi.w
    #0xF17F` (+0x27C bits 3..1 and +0x27D bit 7, +0x27C bit 0 not
    stored), 0x0B4A94 `andi.l #0x7FF` (a 6-bit field and 15 booleans);
    parse_options -IMAP `ori.w #0x180` (map and imap), -ANSI `or.w`
    0x34, -NANSI `andi.w #0xFFEB` after a separate `bclr` and `bset` of
    the same word (the run breaks at a store of the other value).  The
    language reference (3.15.3 p. 3-57) documents the merging for whole
    objects (dpc `--merge-constant-stores`), not for packed fields.  dpc
    stores each field.
11. **Calls that pop 2 bytes fewer than they push** (observed, not
    explained): iosub_$init_all 0x0B58F8 pushes 44 bytes for
    cargs_$parse_command_line_options and pops 42 (`lea (42,SP),SP`);
    prtobj_$prtobj_full 0x0AFA04 pushes 20 for lib_$cv_dfp_out and pops
    18; outbin's call of add_proc_reloc pops 14 for a 16-byte frame.
    The frame's `unlk` restores SP, so the drift is harmless.
12. **Trampolines for nested routines passed as parameters.**  Where a
    nested routine is passed as a procedure parameter, the code builds
    `lea abs.l,A0; lea abs.l,A1; jmp abs.l` in the frame (move.w #0x41F9,
    #0x43F9, #0x4EF9 and the addresses) and calls cache_$clear through
    the transfer vector (debug_sym_dmp, reg_color_68k); no source-level
    call, so no unit declares cache_$clear.
## Prologue and epilogue (continued)

13. **An empty global procedure is a lone `rts`**: no `link`, no saves
    and no A5 load, though the module has data and other routines are
    called from outside (fe_cc_hooks_to_backend's dump_namelist 0x067378,
    which unix_objmod calls, and coproc_$suppress_warnings 0x06737A).
    The exception to 1; dpc emits the same `rts`.
14. **No frame for an internal routine without locals or calls.**
    c_macro_utl's end_of_text_chain 0x059C84 reads its parameter at
    (4,SP) and returns in A0 with no `link`; c_cond_read's
    push_current_state 0x0409C0 and pop_current_state 0x0409D2 (no
    parameters) are three instructions and `rts'.  An internal routine
    that calls (c_macro_utl's hash_value) or has locals gets a frame.
    The condition is exact: a routine that calls nothing, saves no
    register (A5 counts), has no local in memory and reads no variable
    of its parent has no `link'.  All 162 such routines of cc.a88k go
    without, and all 448 other leaves have one; cc.m68k has the same
    split (76 and 221 where its sections were read).  dpc gap 73.

## Data layout (records)

15. **A character array after a byte field is not word-aligned.**
    c_macro_utl's macro record (4110 bytes from PAS_$NEW) has a byte
    at +12 and the 4096-character name at +13 (mu_$lookup_name 0x058F76
    `pea (13,A3)'); dpc aligns the array to +14.

16. **Leaf routines without a frame.**  mem.pas's internal
    pool_name_len (0x0690D4, 0x20 bytes) has no `link`/`unlk`: it reads
    its parameter as `movea.l (4,SP),A0`, keeps the count in D0 and
    ends in `rts`; it calls nothing and has no locals in memory.  The
    other routines met so far all `link` (a function with `link #-4`
    for its result slot, item 3).  dpc always links.
17. **A for loop of 32-bit count as `dbf` plus a borrow from the high
    word** (`dbf Dn,top; clr.w Dn; subq.l #1,Dn; bcc top`):
    htm_$create_table 0x06894C, mrh allocate_new_chunk 0x087874.
    Not a difference: dpc emits the same form.
18. **Unsigned compares of lengths and sizes.**  A longword parameter
    compared `bls`/`bcs`/`bcc` (token_$char_string 0x07379A `cmpi.l
    #4096; bls`, ass_$initialise 0x0674AA, htm_$increment_table_entries
    0x0689EE) is a non-negative subrange (base's linteger,
    0..2147483647); a word zero-extended before use (`clr.l; move.w`)
    is 0..65535.  dpc compiles such types the same way, so the
    translation declares them so (not a code-generation difference).

## Real arithmetic

19. **The FPP emulator inline.**  Real arithmetic and conversions are a
    `jsr fpp_$' (through the transfer vector) after the operands'
    addresses are pushed, followed by inline 16-bit operation words
    (and immediate constants) that fpp_$ interprets and skips; it pops
    its operands itself.  token.pas get_reciprocal 0x098E48 (`r := 1.0
    / t^.real_value'): `pea r; pea (12,A2); jsr fpp_$', then 0x0078,
    the double 1.0 (0x3FF00000 00000000), 0x00A4, 0x0080;
    token_$make_real_lit_pair 0x098F2E (a double to a single): `pea
    temp; pea a; jsr fpp_$', then 0x0074, 0x00D4, 0xFF3E.  Comparisons
    leave the condition codes for a following Bcc (0x0074 0x00B4 then
    `bne', `beq', ...; 0x00B8 compares with an immediate double).  The
    most frequent sequences in cc.m68k: 0x0074 0x00B8 <double> (5),
    0x0078 <double> 0x00A4 (3).  The operation words are not decoded
    further here.  Write the arithmetic (`/', assignment); dpc has no
    real arithmetic yet (docs/dpc-gaps.md 2).

## Data layout (large module variables)

20. **A module variable whose extent passes 32K addressed absolutely.**
    spos.pas's regions' database (108044 bytes from A5+0x2F04, cc.m68k
    0x14E778) is reached by its absolute address everywhere, even its
    first words (`move.w 0x14E778,D2', `cmp.l 0x14E77A,D2', `movea.l
    #0x14E778,A0' as the base of the indexed regions; spos_$start_
    include_file 0x071F0E `move.l (12020,A5),0x14E794'), while the
    module's smaller cells around it stay A5-relative.  dpc refuses a
    static variable beyond 32K into the data area; spos.pas declares the
    database after the module's other cells so that dpc can address it
    from A5.
21. **An array of records after a word and a longword starts at +8.**
    In the same database the regions (36-byte records holding
    longwords) follow a word (+0) and a longword (+2) at +8 (+6..+7 not
    used); dpc puts them at +6.  Taken as a record of three fields; the
    image's alignment rule for the array is not known.

## Code (continued)

22. **Unsigned division and remainder for non-negative types.**  `div`,
    `mod` and the multiplication after them call the unsigned helpers
    when the operands' types are non-negative subranges: objio.pas
    obj_$put 0x088CF6 and obj_$get (`(offset div page_size) *
    page_size' of linteger offsets: M$DIU$LLL, M$MIU$LLL), obj_$open_r
    and obj_$open_r_tag 0x089C30 (`(n - 1) mod 100' of a pinteger:
    M$OIU$WLW, then `andi.l #0xFFFF').  SR10.2 (and dpc) call the signed
    ones (M$DIS$LLL, M$OIS$WLW).
23. **Identical tails shared.**  Two branches that end in the same
    statements jump to one copy: objio.pas obj_$open_t 0x089974 (`bmi'
    and `bra' into the other branch's ios_$change_path_name and
    obj_$open, 0x089A3C), obj_$put 0x088D98 (the refs and
    obj_$remove_free of two cases).  dpc compiles each branch's own.
24. **A register known to hold a constant passed for it.**  obj_$put
    0x088D74 pushes `move.b D2' (searching, set true at entry and not
    changed on that path) for map_portion's constant `true'.
## Nested routines

25. **The parent's frame through the dynamic link.**  A nested routine
    that only its parent calls takes the parent's frame from its own
    saved A6 (`movea.l (A6),A2' after the `link') and its caller loads
    no static link: c_sym_map's print_block (0x05FB4A; sym_map's call
    0x0605C0 is `pea (A2); bsr.w') and print_addr_cons (0x0601BE),
    c_macro_read's just_get_the_next_line_please (0x0574CC) and the
    four routines nested in mr_$get_expanded_line (0x058034..0x0581E4).
    A nested routine its siblings call too gets the static link in A1
    (`movea.l A6,A1' or `movea.l A2,A1' before each `bsr'; c_sym_map's
    print_10, print_type).  tools/cc_params.py marks the first kind
    `nested'.  dpc passes the static link in A1 to every nested
    routine.
## Nested routines and literals (translator F, cargs.pas)

26. **The static link.**  A nested routine called only from its parent
    takes the parent's frame from its dynamic link (`movea.l (A6),A2':
    cargs.pas match 0x0B2788, arg_option_parameter_numeric 0x0B2854,
    parse_opt_on_or_off 0x0B29B6); one called from several depths gets
    it in A1 (`movea.l A6,A1; bsr' at each parent call,
    arg_option_parameter 0x0B27AC, called from parse_options and three
    of its nested routines; fill_array_with_args passes the parent's
    frame on).  dpc passes the static link its own way.
27. **String literals sharing a tail.**  cargs.pas build_my_version_string
    passes 'C compiler' (no terminator: its length is passed) at
    0x0B49DE and '(%JUWD)%$' at 0x0B49E8, laid out end to end; 'Illegal
    or missing parameter to "%UA" option.%$' (0x0B2824) is one copy for
    the whole unit, and option patterns are reused across routines.
28. **A by-address constant in a frame word.**  build_my_version_string
    stores 10 in a frame word (`move.w #10,(-10,A6)') to pass it by
    address, while 6 and 9 come from the literal pool as longwords
    (0x0B4A10, 0x0B4A14); gspace_$close's nil is likewise a frame
    temporary.  Which constants go where is not known.
29. **`a or b or c` of calls evaluated whole.**  parse_options
    (0x0B3BDC: match('-NPEB.') or match('-CPUANY.') or ...) or-s the
    results in a frame byte (`move.b D0,(-54,A6); ... or.b (-54,A6),D0')
    and branches once; cc.a88k's -VENDOR/-PRASM (0x0B794A) branches
    after the first (`bmi').
## Constants (translator I, iosub.pas)

30. **By-address constants pooled across a unit's routines.**  A
    constant passed by address is one word or longword after some
    routine, and other routines of the unit point at the same copy
    whatever its type: iosub.pas's word 0 after open_src_file
    (0x0B515C) is the empty open options of ios_$open, the empty
    put/get options of ios_$put and ios_$get and ios_$current of
    ios_$inq_short_key in seven routines; the word 2 at 0x0B55C4 is
    [ios_$write_opt] for ios_$create, `false' (its first byte) for
    ios_$set_obj_flag and stream 2 for typeln's vfmt_$ws2; the word 4
    at 0x0B61E8 is open_include_file's severity and
    iosub_$get_full_path_name's ios_$root_name.  An enumerated or set
    constant is a word.  dpc puts a copy after each routine.
31. **The empty string passed by the next routine's address.**  ''
    with length 0 (stream_error's error_exit(status, '', 0), 0x0B50C4;
    open_binary_file's build_name) is `pea' of the address just after
    the routine's code, the next routine's entry: the literal has no
    bytes.
32. **A function's result left in A0 from a call.**  When the result
    variable holds a callee's A0 and A0 is not reused, the function
    ends without moving it to A0 again: celpkg.pas getlabcell (0x0B648E:
    getcodecell's cell kept in A0 through the stores, no `movea.l' at
    the end; its callers read A0), gen_exception.pas allocate (0x079FC6:
    putobj's address stored in a frame slot and A0 left as it is) and
    gen_exception_$new_exception (mrh_$alloc's).  dpc reloads the
    result.

## Function results and constants

33. **A univ_ptr result in D0, a typed pointer's in A0** (taken so;
    not proven).  pds.pas's public record makers return what they
    allocate in D0 (`move.l A0,D0' before the epilogue: pds_$make_name
    0x069CB4, pds_$make_src_loc 0x069D3A, pds_$make_arg 0x06A630) and
    their callers in debug_sym_dmp read D0 (`movea.l D0,A0'), while
    pds_$make_var_attr and pds_$make_arg_attr (0x06A082, 0x06A524: a
    pointer to a set) and the internal alloc_rec (0x069B40) leave it in
    A0.  pds.ins.pas declares the former univ_ptr; dpc returns every
    pointer in A0.
34. **Identical string constants shared across routines.**
    make_type_ref_from_aux (pds.pas 0x06F86A) passes make_type_ref's
    copy of '\\PDS_\MAKE_TYPE_REF -- Unknown dst_rel_offset tag.%$'
    (`pea 0x06F152', in make_type_ref's constants) instead of a copy of
    its own; every other literal of the unit follows its routine.
    dpc keeps one copy per routine.
## Non-local gotos and module data (translator H, c_lex_pp.pas)

35. **A routine whose nested routines leave it by goto keeps A5 in its
    frame.**  c_lex_pp's get (0x0557EA) saves all of D2-D7/A2-A5, then
    `move.l A5,(-16,A6)' after its `lea abs.l,A5', and at the label the
    nested routines' `jsr pas_$nlg2' (label address, get's frame) reach
    (0x055F20) reloads it (`movea.l (-16,A6),A5').  get_character takes
    get's frame in A1 and keeps it at (-4,A6) for the goto.  dpc refuses
    the goto (docs/dpc-gaps.md 12).
36. **An address constant in the literal pool passed by address.**
    c_lex_pp line_sem's lib_$data_move (0x053962) passes `pea
    (0x053C44,PC)', a longword holding iosub_$source_pathname's
    address (0x2CDC0C), for an `in' univ_ptr parameter given
    addr(iosub_$source_pathname); the other pointer arguments are frame
    temporaries.  Which addresses go to the pool is not known.
37. **A 16K module array addressed absolutely though inside 32K.**
    c_lex_pp's wide characters (4096 longwords at +0x2B54, the end of
    the module's 0x6B54 bytes: `move.l #0x14507C,-(SP)', `movea.l
    #0x14507C,A0') are never reached from A5, while every other cell
    of the module is; item 20's variable passed 32K.  The rule (by
    size?) is not known.
38. **objdump prints index displacements in hexadecimal.**  Not a code
    difference, a reading trap: `move.b (11,A2,D0.w),D3' at 0x0551AC
    is displacement 0x11 (the extension word 0x0011), a string node's
    characters at +18 indexed from 1; `(fffffffffffffffc,A0,D2.l)' is
    -4.  Plain displacements `(9439,A0)' are decimal.  The units
    translated before cc_dis.py's hexindex() were audited for this:
    docs/audit-hexindex.md (seven slips in htm, c_macro_read,
    il_utils and gen_exception, two copied into runbackend and
    commit_top_node).
39. **Varying string constants laid out as varying strings.**  c_main's
    preprocess assigns string constants to a varying [1024] (`arg :=
    '-Dunix''): the pool holds the length word and the characters
    (0x05AD1E: `00 06 -Dunix'), copied whole with `move.l (A0)+,(A1)+'
    (and a final `move.w' or `move.b'), not the 1026 bytes of the
    variable (docs/dpc-gaps.md 16).
40. **A program's routine passed as a parameter loads A5.**  c_main is
    the program cc; its routines run on cc's A5 and do not load it,
    except do_lex_for_listings (0x05A380), whose address cc passes to
    run_backend (`move.l #0x05A380,-(SP)') and which runbackend calls
    with `jsr (A0)'.  The others are written `internal'.
## Sets (translator J, runbackend.pas)

41. **No range check for a set test that spans the node kinds.**  A
    test of a node's kind (+2) against a constant set of 0..207 or
    0..223 checks the range first (`move.w #207,D0; sub.w kind,D0; bcs
    ...; lsr.w #3,D0; btst kind,(set,D0.w)': runbackend
    build_call_graph_walk_il 0x0B0F5E, unconditionally_add_call_graph_
    edge 0x0B0B5E), but normalize_il's set of 0..239 (0x0B17D4) has
    no `bcs': the kinds' type may be 0..239 (a set as large as the
    type needs no check).  Not decided; noted for the node types.

## Data layout (translator K, unix_objmod.pas)

42. **Arrays beyond 32K reached from one anchor address.**  unix_objmod's
    data (1.18 MB) has a 1000000-byte buffer at +0x5E24 (cc.m68k
    0x1A6138, `movea.l #0x1A6138,A0; move.b D2,(-1,A0,D0.l)' for
    element [count], emit_8 0x099B92), then two tables reached from one
    anchor, 0x29F198: the 12-byte names at 0x29A378 (`movea.l
    #0x29F198,A3' then (-20012,A3+12i): get_reloc_symndx 0x0995F0) and
    the string table at 0x29AF78 (`lea (0,A0,D0.l),A1; move.b
    D2,(-16928,A1)': write_byte_to_temp_string_table 0x0993BE;
    unix_obj_gen 0x09F6B8).  Other units reach the names absolutely
    (coff_syms 0x0A68F8: `movea.l #0x29A378,A0').  The anchor is the
    names' start + 20000; why that value is not known.  dpc addresses
    such an array from A5 with an added 32-bit offset (`adda.l
    #off,A0') and refuses a scalar placed after it.
43. **A module variable as a `for' loop's index.**  get_reloc_symndx
    (0x0995EC, 0x099692) and unix_obj_gen (0x09F6B0, from 0) count with
    the A5 longword +0x5CE8 (`move.l D2,(23784,A5)' before the loop,
    `addq.l #1,(23784,A5)' at its end, the trip count in D3/D2 by
    `dbf').  dpc accepts a global index.
44. **A parameter only a nested routine reads.**  unix_objmod's
    dump_data_init_thread (0x09CC02) never reads its parameter; its
    nested sort_data_init_thread takes the parent's frame from its
    dynamic link and reads (8,A2) (0x09C964).  Likewise gen_proc_relocs
    (0x09BED0) is passed a fourth longword (0 or +0x5D78, output_data_info
    0x09EF32, 0x09EF64) it never reads.
## Sets and records (translator L, c_expr_syn.pas)

45. **Set difference with a constant as `and' with its complement.**
    c_expr_syn's unary_expr `&' (0x05187E): `follow + [61, 76..89, 92,
    93, 101] - [77..89, 101]' is formed with `or.l'/`or.w' of the first
    constant, then `and.l'/`and.w' of a 14-byte constant holding the
    complement of the second (0x052230); the default case's `follow +
    [19, 20] + [...]' or-s the two constants in turn (0x052068).
46. **Small constant `in' tests as compare chains in source order.**
    The binary levels' loops (`token_kind in' their operators: multip
    0x05231E `cmpi.w #21; beq; cmpi.w #66; beq; cmpi.w #65; beq') and
    primary_expr's postfix loop compare in turn; sets whose elements
    pass 111 (token or node kinds up to 207) are `btst' on a 26-byte
    constant (docs/dpc-gaps.md 8).
    The order is not the source's: a constant set of up to four
    elements is compared ascending with the last two exchanged (21, 65,
    66 as 21, 66, 65), so these are sets, and written so.  A value
    whose type lies within 0..31 is tested in a longword instead, so a
    chain also shows that the value's type is wider; a named set
    constant is tested by its bits (docs/dpc-gaps.md 96).  Chains in
    another order are `or else' in the source.
47. **A function of a record returns through a hidden address.**
    c_expr_syn's alloc_builtins (0x04FCF0) stores its 10-byte result
    through (8,A6) and the caller passes a frame temporary (`pea
    (-252,A6)' pushed last) and copies it to the table entry; dpc does
    the same.
48. **A record of 62 bytes in a 64-byte array element.**  swap_top
    (0x05047C) copies c_expr_sem's expression stack entries with five
    12-byte `move.l' triples and a `move.w' (62 bytes), while the stack
    is indexed `lsl.w #6' (64 bytes apart): the entry record is 62
    bytes and the array pads its elements to a multiple of 4.
    Not only the array: in the switch record the field after the entry
    is at +108 = 44 + 64.  So the type is 64 bytes, aligned on 4, and
    an assignment leaves out its last two, which no field has.
    c_objtype.ins.pas declares it `[aligned(2)] record' with 62 bytes
    of fields; dpc copies all 64 (gap 77).

## Packed fields (translator M, attributes.pas)

49. **A bit of a byte set or cleared with the word's bit number.**
    attr_check_align (cc.m68k 0x0A4F22) sets a type_exp_t's align_ok
    flag, bit 1 of the byte at +24 (+52 of the expression stack entry,
    tested `btst #1,(-0xc,A0,D3.l)' just before), with `bset
    #9,(-0xc,A0,D3.l)': 9 is the flag's bit in the word at +24, and
    the 68000 takes a memory operand's bit number modulo 8, so the
    byte's bit 1 is set.  Elsewhere the unit uses the byte's own bit
    numbers (`bset #1,(24,A0)' in attr_set_align_dsc 0x0A51E0).  dpc
    emits `bset #1'.

## Data layout (translator M, alias.pas)

50. **Large module arrays start on a multiple of 8.**  alias.pas's
    data (A5 0x168D8C, all initialized): a 340-byte array of names at
    +0, then three 578-byte tables (17 x 17 words) at +0x158, +0x3A0
    and +0x5E8 and a 34-byte one at +0x830: each starts on the next
    multiple of 8, leaving 4 or 6 bytes of zeros between.  (Elsewhere
    module variables follow each other at word alignment: item 9,
    il.pas +0x142.)  dpc lays them out end to end.
## Calls and nested routines (translator N, debug_sym_dmp.pas)

51. **An argument area's pad left on the stack for the next call.**
    After a call of 8 bytes of arguments that another call of 6 bytes
    follows, the first pops only 6 (`addq.l #6,SP') and the 2 bytes
    left stand for the second call's pad (item 8: no `subq.l #2'):
    debug_sym_dmp get_memory_loc 0x0A8B4E (force_add_string, then
    pds_$add_var_attr's word and longword), write_files 0x0ABE5A
    (`addq.l #2' after a 4-byte call, then three arguments of 10
    bytes), debug_sym_dmp_$block_dmp 0x0AC2EA (`lea (10,SP)' between
    two dump_string_table calls of 10 bytes each), get_type_rep
    0x0AA78C.  dpc pops each call's arguments and pads each call.
52. **A nested routine passed as a routine parameter loads A5.**  The
    routines nested in write_files (0x0ABB62, 0x0ABC00, 0x0ABC52) and
    debug_sym_dmp_$init (0x0AC3BC), which spos calls through their
    trampolines (item 12), save A5 and `lea abs.l,A5' after taking the
    parent's frame from A1 (`movea.l A1,A3'); the trampoline also loads
    A0 with the parent's A5, which they do not use.  Nested routines
    called directly run on their parent's A5 (item 1).
53. **A loop-invariant address loaded and not used.**
    get_var_location_rep 0x0A902C loads target_properties' address
    (`move.l #0x2CE528,D7') before its loop, whose tests of the target
    (+0x12) are absolute (`move.w 0x2CE53A,D0').
## Calls (translator P, c_expr_sem.pas)

54. **Two word arguments pushed as one longword.**  Consecutive
    constant word arguments are pushed by one `pea' or `move.l #':
    mult_div_mod_prep (cc.m68k 0x04C624) calls adjust_length(base, 0, 2)
    as `subq.l #2,SP; pea 0x2; move.w (-288,A0),-(SP)' (0 and 2 in one
    longword), and expr_op's adjust_length(k, 1, 4) are `move.l
    #0x10004,-(SP)' (0x04C678, 0x04D8C0, ...).  dpc pushes each word.
55. **A procedure's non-local goto target keeps A5 in the frame.**  As
    item 35: expr_op (0x04CDBA) stores A5 at -488 after loading it and
    reloads it at the label (0x04F856) that its nested do_coerce,
    coerce_as_usual and value_preserve reach through pas_$nlg2
    (0x04BF36, 0x04C0EA, 0x04C3FE).
56. **A bit set or cleared of a merged longword.**  expr_op's address
    of a function (0x04F046) sets two flags of a block, +374 bit 3 and
    +376 bit 4, with one `ori.l #0x08001000,(374,A2)' (item 10 for a
    longword spanning two packed fields).
## Records and statics (translator Q, outbin.pas)

57. **Stores of zero to adjacent record fields merged across field
    boundaries.**  ln_begin (cc.m68k 0x0BCCE8) clears a line entry's
    line (a word at +12) and next (a longword at +14) with `clr.l
    (12,A2); clr.w (16,A2)'; dump_proc_reloc (0x0BF260) stores a
    node's kind (193, +2) and link (nil, +4) with `move.l
    #0x00C10000,(2,A0); clr.w (6,A0)'.  The merged stores do not follow
    the fields' widths (item 10's merging, for unpacked fields).  dpc
    stores each field.

58. **Routines' static tables in the module's data.**  Four identical
    16-entry tables of register names lie in outbin's data (A5 +
    0xCD0, 0xCF0, 0xD10, 0xD40), each read by one routine only
    (prt_int_regs, prtads, dbcod, wr_instr): static variables with
    initializers, laid out in the order of the routines.


## Sets, frames and data (translator R, c_syntax.pas)

59. **A set constant with an element past the follow sets' bound
    widens the test.**  c_syntax's stat (0x065492) and stat_list
    (0x065378) test `token_kind in cases + [... 200]': the 14-byte
    cases is copied into the low end of a 30-byte temporary (16 bytes
    cleared, `move.w #239' for the bound) and the constant (the
    statement starters with 200, a constant node kind) or-ed in.
60. **Initialized data holding addresses.**  c_syntax's table at
    +0x208 of its data (declaration_specifiers 0x0623C4: `lea
    (0x208,A5,D6.w); movea.l (A4),A3; move.l (A3),(A2)') is
    initialized with the addresses of c_expr_sem's basic type cells
    (char_type, uchar_type, short_type, ... double_type twice):
    `array [0..4, 0..1] of ^c_type_ptr_t := [[addr(char_type), ...]]',
    which dpc compiles.
61. **Locals laid out downward in declaration order.**  The first
    local declared is nearest the frame pointer: pp_constant (0x066E54)
    has its constant record at -16 and its follow set at -32; dpc does
    the same, so the declarations follow the image's frame offsets.
62. **A boolean constant passed by address.**  declaration_stmts
    passes avoid_void's `in report: boolean' as `pea' of a byte after
    another routine's constant (0x061E7A, 0xFF true; 0x061E7C, 0x00
    false): constants by address are pooled across routines (item 30).
## Calls (translator T, cg_call.pas)

63. **One pushed longword shared by two calls' arguments.**  gen_call
    (cc.m68k 0x0F81A4) builds address(make_new_addr_con(10, s, v,
    sect, false), 0, op1) as `subq.l #2,SP; pea op1; clr.l -(SP);
    move.l sect; move.l v; move.l s; move.w #10; jsr; lea (16,SP)':
    the `clr.l' is make_new_addr_con's boolean (its high word) and
    address's size 0 (its low word, left on the stack by the 16-byte
    pop).  Item 51 for an argument of the outer call pushed inside the
    inner call's arguments.  dpc pushes each argument.
64. **A record value parameter copied by the callee, its fields put
    back.**  cg_misc's agg_len_loop_start (0x0F9DB8) copies its 20-byte
    descriptor parameter to a local (five `move.l'), changes its mode
    and displacement for one emit and stores the saved ones back after
    it, though the copy is not used again.  (A record value parameter
    without val_param is passed by address and copied, which dpc does
    too; the restore is the source's.)
## Write and data (translator S, add_node.pas)

65. **An enumeration's name table once per unit.**  `write' of an
    enumerated value is PAS_$WRITE code 3877 with the value by address,
    the width (0) and the type's name table: a word (the count, 237)
    and the names as length-prefixed strings in upper case, laid out
    after the first routine that writes the type
    (add_node_$dispose_top_level, cc.m68k 0x0A06A6, 0xAEA bytes with
    the messages' strings) and pointed at by later ones
    (add_node_$new_top_level `pea (0x0A06A6,PC)').  This is how the IL
    node kinds' names survive (END_OB 0 .. UNION_OB 236; cc.a88k has
    the table in several isc units too).  A value parameter written
    this way is first stored back into its frame slot (`move.w
    D2,(8,A6)') to pass it by address.
66. **A module's initialized data not read.**  add_node's data (56
    bytes) holds swap_cc (16 words at +0, read indexed) and four
    longwords 127, 32767, 255, 65535 at +0x28 that no instruction of
    the unit addresses; kept as a module array.

## Loops and nested routines (translator U, cg_top.pas)

67. **A jump to a loop's `until' threaded to the loop's head.**  codegen
    (cc.m68k 0x0FEDF2) leaves its statement loop at a routine's end; when
    the pass does not emit (at_backend_506 false) the `until
    at_backend_506' after the loop is known to fail, and the code jumps
    straight to the pass loop's head (`tst.b (328,A5); bpl.w 0x0FE6EA'),
    leaving the `until''s own test (0x0FEED0) to the emitting path.  dpc
    branches to the `until'.
68. **A nested routine counting with its parent's local.**  initialize
    (0x0FBDDA, nested in codegen) loops `for r := 18 to 23' with r
    codegen's word at -12 (`movew #18,(-12,A2)', A2 the parent's frame
    from the dynamic link; `addq.w #1,(-12,A2)' and `dbf' of the trip
    count); dpc accepts the non-local index.
69. **One argument value pushed twice with `move.l (SP),-(SP)'.**
    emit_a_line_eop (0x0FE61A) and emit_terminating_line_no pass
    cg_null_ads for both of emit_line_eop's descriptors as `move.l
    #0x356600,-(SP); move.l (SP),-(SP)'.  dpc pushes each.
## Data (translator V, the optimizer)

70. **Another unit's cells reached as fields of a record.**  opt_select
    (resetserial 0x0E56E8, select_block_list 0x0E582E, select_loop
    0x0E593A), opt_cse (cse_$cleanup_phase 0x0D4EAA) and kfold
    (node_number 0x0AD156) load the address of il.pas's +0xC0
    (`movea.l #0x169D30,A3') and reach il_11c, il_120 and il_124 as
    (92,A3), (96,A3), (100,A3), as a `with' over a record variable
    compiles; other units reach the same cells absolutely
    (`movea.l 0x169D8C,A0').  il.ins.pas declares separate variables
    (docs/questions.md 79); dpc addresses each absolutely.
71. **A table indexed by two booleans.**  opt_cse's rel_tab (its data
    +0, initialized -1, 1, 2, 0) is read as `seq; lsr.b #7' of each
    test, the first index shifted by 2 and the second doubled
    (cse_$is_cseable 0x0D52DC): `array [boolean, boolean] of integer'
    with false the first element.
## Calls and data (translator W, list_tree.pas)

72. **A register variable passed to a `var' parameter through a frame
    temporary.**  list_tree_$print_whole_il keeps the listing's line
    in D2 and calls advance_and_print(t, line) as `move.l D2,(-16,A6);
    pea (-16,A6); pea (A2); bsr', reloading D2 from the temporary after
    the call (cc.m68k 0x085B96..0x085BAA, three call sites); D2 also
    stands for nil in the same routine (`cmpa.l D2,A2' while it is 0).
    dpc keeps such a variable in memory.
73. **A varying string's initial blanks.**  list_tree's module line
    (+0x18, varying [256] of char) is initialized with length 0 and 256
    blanks in .data, and 24 blanks precede it (the names' padding, +0);
    the module's other initialized cells (+0x11C = 3, +0x120..+0x12B =
    0, the size letters at +0x130) are as declared.  dpc refuses '' as
    a varying string's initializer, so the line is declared without
    one.
## Tails and constants (translator Y, cg_addr.pas)

74. **A shared tail entered with a different constant.**  load_operand
    (cc.m68k 0x0F0F96) tests its register against [0..7] for class 4
    by `move.l #0xFF,D0; bra' into class 5's `btst D1,D0' (whose own
    path loads 0xFF00): item 23's identical tails, the differing set
    constant loaded before the jump.  dpc compiles each branch's test.
75. **A constant reused from a register holding another value.**
    load_result tests -CPU element 8 (0x2C3670 bit 2) with `btst
    D5,0x2C3670' where D5 holds 0x2002, the set [1, 13] it tested
    just before (0x0F25DE): bit numbers of a memory `btst' are taken
    modulo 8 (item 49), so 0x2002 tests bit 2.  dpc loads the bit.
## Packed fields (translator Z, gen_unwind.pas)

76. **A packed field stored from a shifted mask without a mask of its
    own.**  write_unwind_info_rec (cc.m68k 0x07AFF6: `lsr.l #8; lsr.l
    #2; lsl.w #2; or.w' into a 14-bit field after `andi.w #3'; 0x07B280
    `lsr.l #10', the low word into a 12-bit field after `andi.l
    #0xFF000FFF'; 0x07B052 `lsr.l #4; or.b' into a nibble): the bits of
    the value beyond the field are not cleared, as if the value's type
    already fit (a set of 10..21 copied from a set of 0..31?); other
    stores of the same routine mask (`andi.b #15').  The 12-bit field
    then gets registers added as a set: `subi.w #10', a range check
    (`moveq #15; sub.w; bcs'), `bset' in a word temporary and `or.w'
    with the field's old value (0x07B2FC).  dpc masks every store and
    refuses sets not based at 0 in packed records.
77. **A word field read as its low byte.**  The a88k scope's word at
    +34 (the return register, cc.a88k bin.pas `move.w D7,(-22,A6)') and
    +38, +40 are read as the bytes +35, +39, +41 (`move.b (59,A3),D3;
    add.b D3,D3; andi.b #0x3E' for a 5-bit field, 0x07B094) where only
    their low bits are stored.  dpc reads the word.
78. **case arms sharing their code.**  write_unwind_info_rec's SR10.0
    kinds 2 and 3 do their own stores and branch into the code of kinds
    0 and 1 after the allocation (0x07AFE0 `bra' to 0x07AFF6, 0x07B1B4
    to 0x07B1CA); scope_rec_dump's sizes keep 7, 8 and 9 on one arm
    (`moveq #4') but 11, 15 and 16 on arms of their own with the same
    constant (0x07BD62..0x07BD76).  (Item 23 for case arms.)  Written
    here as one arm for 0 and 2 (and 1 and 3) with an `if'.
## Real arithmetic and registers (translator AA, cg_assign.pas)

79. **Integer operands of a real comparison pushed by value.**
    cg_asn_$inline_move_is_best (cc.m68k 0x0F30AE) compares count * 2
    with (body * 2 + 8) * 1.5: the two integers are pushed (`move.l
    D6,-(SP); move.l D7,-(SP)') before `jsr fpp_$', whose operation
    words are 0x002C, the single 1.5 (0x3FC00000) and 0x0048, and the
    condition codes it leaves are tested (`bmi').  Item 19's operands
    are addresses.
80. **A variable set only on a loop's early exit shares the count's
    register.**  gen_clr_set (0x0F4166) looks for a mask's lowest bit
    with a `for' of 32 counted by `dbf D3' and stores the bit's index
    in D3 when it leaves: the result is not set on the other path, so
    the allocator gives it the trip count's register.
## Loops (translator BB, reg_cost_68k.pas, reg_action.pas)

81. **A loop entered past its first statement when that statement's
    test is known.**  compute_costs (cc.m68k 0x0C5D4A) walks a range's
    blocks with `if b = nil then <whole range> ; repeat if b <> nil
    then <the block's bounds> ... until b = nil': when the range has no
    blocks the code jumps from the first `if' straight into the loop
    after the block part (0x0C5F2E `bra 0x0C6018'), and the loop's end
    jumps to the block part's head (0x0C67FE `bne 0x0C5F60'), skipping
    the `if b <> nil' it knows to hold; do_register_actions (0x0C2D30,
    0x0C3644) likewise.  (Item 67's threading, for a test at a loop's
    head.)  dpc tests b each time round.

## Stores of zero (translator CC, opt_reachdef.pas)

82. **Zero stored by `move #0' into an indexed element.**  A nil or 0
    stored into an array element reached by an index register, or into
    a field of a record whose pointer was just read from such an
    element, is `move.l #0' / `move.w #0' / `move.b #0' (opt_reachdef:
    value^[v] := nil 0x0E3964 `move.l #0,(0,A0,D6.w)', 19 such stores;
    last_def^[v].stmt := 0 0x0E2928 `move.w #0,(0,A2,D0.w)';
    defs^[v]^.stmt := 0 0x0E46D6 `move.w #0,(A1)'), while the same
    stores through a pointer variable are `clr' (p^.stmt := 0 0x0E4BE6
    `clr.w (A0)', e^.ud^.next := nil 0x0E27F4 `clr.l (A0)').  dpc emits
    `clr' for both.

## Conditions (translator DD, cg_tree.pas generate)

83. **A dead compare before moves that set the condition codes.**
    generate's scales (cc.m68k 0x105AAC, 0x105D46): `cmpi.w #88,(2,A1)'
    of the constant, then `movea', `lea' and two `move.l' of its double
    to the frame, then `bne': the branch takes the last move's
    condition (the double's low longword zero), not the compare's.
    Written as the test of the low longword the code makes.
84. **A register variable read before any assignment on a path.**
    mul_proc (0x101D38) assigns its routine index (D2) on two of the
    classes' arms only and uses it on all; the conversions of arm 39
    (0x107976) assign the routine on 4 of the 11 entries of a jump
    table.  The registers keep their callers' values; the translation
    leaves the variable unset there too.
85. **A by-address boolean constant at the next routine's first byte.**
    opt_strength's doinsert (0x0E7BDC) and add_assign (0x0E8C8A) pass
    fixupchildren's `in' flag as `pea' of 0x0E7BFC, the entry of
    check_tree_node right after doinsert (byte 0x4E, false to the
    callee's `tst.b; bpl'), as pattern 31 passes the empty string.
    dpc puts the constant after the routine.

## Results and data (translator GG, final.pas)

86. **A function's result assigned to a dead variable is not stored.**
    plab (cc.m68k 0x10BE36) and backtrack (0x1103FA) call makejump and
    final_$unlink_opts and go on without touching A0; the Pascal must
    have assigned the result somewhere (a function cannot be called as a
    procedure), so Rev 8.89 drops the store of a value never read.
87. **A nested function's result left in D0 as its caller's.**
    final_$contiguous_distinct_addresses (0x109A80) assigns
    adjacent_disps's answer to its own result, which stays in D0 from
    the call to the return (no move to a register variable).
88. **Module data addressed by index from A5 with the table's offset as
    the displacement.**  cc_use (0x10AE26) reads the conditions' table
    at +0x88 as `lea (0,A5,D1.w),A1; move.w (136,A1),D0' with D1 the
    op less 138 (or 152), and as `(-112,A1)' and `(-228,A1)' with D1 the
    op itself (ops from 124 and 182): the lower bound folded into the
    displacement, so a table's offset can look negative.

## Sets (translator HH, emit.pas)

89. **Two removals from a register set kept apart.**  fnl_slct (cc.m68k
    0x0B74D0) takes the 68881's features out of its missing set with
    `andi.w #-9; andi.w #-2' (two statements, `- [3]' and `- [0]'),
    not merged into one mask as consecutive constant stores to packed
    fields are (item 10).  dpc does the same.
## Bit fields and nested frames (translator II, opt_main.pas)

90. **Bit numbers beyond 7 on a byte operand.**  opt_main's
    compute_variable_type_descriptors (cc.m68k 0x0DBD58) clears bits of
    the word at +24 of a type with `bclr #10,(24,A1,D4.l)' and `bclr
    #9': memory bit operations take the bit number modulo 8, so these
    are bits 2 and 1 of the byte at +24 (the word's bits 10 and 9); the
    neighbouring fields are written with `andi.b #7' and `ori.w #64'.
    Rev 8.89 numbers a packed word's bits from the word, not the byte.
91. **A nested routine's static link in A1 kept in a data register.**
    g_opt's nested routines take A1 (the parent's frame) and keep it in
    D5 or A2 (add_interior_node_to_postorder_node_list: `move.l A1,D5',
    then `movea.l D5,A1' before each recursive call); recompute_node_lists
    takes it from the dynamic link (`movea.l (A6),A2'), since only g_opt
    calls it.
## Stores, records and FPP words (translator JJ, final.pas)

92. **Constant stores to two adjacent word fields merged into one
    longword store.**  opta (cc.m68k 0x10F910) sets a cell's kind (+8)
    to 5 and its size (+10) to 2 with `move.l #0x50002,(8,A2)'; optmove
    (0x10E2AC) kind 16 and size 4 with `move.l #0x100004'.  Item 10's
    merging, for whole words of a record.  dpc stores each.
93. **More FPP operation words.**  0x0074 0xFF34: the operand (a double
    by address) compared with 0.0, the codes left for `beq'/`bne'
    (final.pas floatop 0x10FDE2; kfold 0x0AE534 before its division by
    zero error); 0x0074 0x00D0: trunc of the double into D0 (floatop
    0x10FE98, kfold 0x0AD898); 0x00C4 0x00B4: a longword pushed by value
    converted and compared with a double by address (floatop 0x10FEBA).
94. **An array of 10-byte records not padded.**  final.pas's table of the
    68881's ROM constants (A5 +0x2E8: a word and a double each) is
    indexed by 10 times the index (floatop 0x10FD4E: `add.l D3,D3' ...
    `(736,A1)'), unlike item 48's 62-byte entries padded to 64.
95. **A function's result not read.**  opttest (0x10D6BA) calls
    final_$collapsed_index_calc and branches to its end without testing
    D0 (item 86's dead assignment, here of a boolean); a procedure's
    caller passing a value its callee never reads: deltest pushes
    fn_ccset (`move.w (40,A5),-(SP)') for cc_change, which reads the
    module cell itself (item 44's unread parameter, at its only call).


## Inliner (translator NN, opt_inline.pas)

96. **A local held in a register also stored to its frame slot.**
    process_opr_ind (cc.m68k 0x091EDC, 0x091F6A) computes a
    displacement in D3 (`neg.l D3; add.l D0,D3'), stores it to a frame
    longword (-56) that nothing reads and pushes D3 for adjust_disp;
    unlike item 86, the dead store is kept (a local, not a function's
    result).
97. **Paths that set a flag branch past its test.**  process_index_opr
    (0x091A1E): the arms that need a's offset subtracted test ctx.sdn
    and branch to the subtraction or past it, while the two arms of an
    address (137 op 26) branch straight past it (0x091BC0, 0x091BEA);
    written with a flag (rebase) tested once, which dpc tests.
## The PRISM back end's leaf units (translator MM, cc.a88k)

98. **An internal routine from an insert dropped where nothing calls
    it.**  be_com utils.ins.pas has utils_ins_$operands_instruction's
    body (0x22 bytes, no frame: the operand at (4,SP), A0 the result):
    each of the 19 units that calls it has a copy at its start (com
    0x225DF4, xtp 0x287ABC, ...); dfa, sem_utils and the other units
    that open the insert without calling it have none.  dpc compiles
    every routine of a unit, so it keeps an extra copy there.
99. **A packed record's 3-bit field passed as a longword by `and.b'.**
    dfa and xtp pass at_backend_switches' level (+0x501 bits 2..0):
    `moveq #7,D0; and.b 0x485D31,D0' then `move.l D0,-(SP)' (or stored
    to a longword); a 1-bit field passed as a boolean by `btst #3;
    sne'.  dpc warns (passing a field that is not a whole byte, word
    or longword) and extends the byte (`ext.l').
100. **A zero-filling helper in each unit.**  zero (at_backend 0x221A60,
    zzzzz 0x287F80; 0x18 bytes, no frame): (n + 3) div 4 longwords
    cleared with `clr.l (A0)+' and `subq.l #1; bne', `beq' on n's move
    for 0 (the flags of `move.l (8,SP),D0' survive `movea.l').  Each
    unit has its own copy (the same name, internal).
## The optimizer's utilities (translator PC, cc.a88k tr_utils)

101. **A routine whose whole body is jumped over.**  tr_utils's
    copy$complex_complex (cc.a88k 0x27D540, 0xAE bytes) branches from
    its saves straight to its epilogue (`bra.w 0x27D5DE'); the code in
    between (a loop over the operands whose `dbf' counter is never set
    up, a merge of the live ranges, write_cc_or_delete_instr) is kept.
    Written as `return' first with the code after it; dpc compiles the
    dead code too.
102. **A constant set stored only from its significant bytes.**
    tst_elim_within_bb (0x280EA6) and validate_lts_for_tst test an
    opcode against [77, 79..83] as `moveq #95,D3; sub.w opc,D3; bcs;
    lsr.w #3,D3; btst opc,(0x280F1C,PC,D3.w); ble': the set's bound is
    95 but the constant after the routine is 4 bytes (00 0F A0 00, the
    elements 95..64 from the top), the bytes for 0..63 (all zero) left
    out.  dpc refuses `in' on such a set (docs/dpc-gaps.md 8).
103. **A parameterless call between another call's pushed arguments.**
    make_copy (0x27C3BA) pushes `pea (-8,A6); move.l (12,A2),-(SP)',
    calls lir_$new_live_range_ip_reg (which reads no parameters) and
    then pushes only its result and a word for
    lir_utils_$add_lts_to_lr, which finds the two earlier longwords as
    its third and fourth arguments (`lea (16,SP),SP' after it): item
    63 for an inner call with no arguments of its own.  tools/cc_params.py
    reads such pushes as the inner callee's parameters (its heading was
    narrowed to none).
104. **Validators passed by address and called through a register.**
    tr_utils_$attempt_autoincrement's and attempt_test_elimination's
    searches pass module-level routines as `move.l #0x27FB7A,-(SP)'
    and call them with `jsr (A0)' (find_complex_driving_ltss 0x27D8BE);
    utils_$apply_func_to_all_uses is given test_lts_for_n_bit_unconsumed
    the same way.  Written as routine pointer types (tr_valid_t) given
    addr(...), as docs/dpc-gaps.md 21's first case.

## The LIR utilities (translator PA, bv, exs, utils; cc.a88k)

105. **Two constant word arguments pushed as one longword.**
    utils_$begin_compilation (0x28494E) passes mrh_$initialize's flags
    and default size (1 and 8, then 1 and 248) as `move.l
    #0x10008,-(SP)' and `move.l #0x100F8,-(SP)': item 92's merging of
    adjacent constant stores, for the argument area.  dpc pushes each
    word.
106. **A shared tail entered at a conditional branch.**
    utils_$complete_copied_instr_at_bb_head (0x28641A) tests the
    operand's live range's +3 bit 6 (`btst #6,(3,A1)') and then `bra'
    to the `beq' after the other path's `btst #6,(3,A3)' of a new
    segment, both followed by utils_$put_lts_on_final_list: item 23's
    shared tails, cut at the branch so that the flags of two different
    tests reach one `beq'.
107. **A boolean module variable set with a longword store.**  exs's
    cache flag (A5 +4, read with `tst.b') is set by `moveq #-1,D0;
    move.l D0,(4,A5)' (0x069B1C) and cleared by `move.l #0,(4,A5)':
    the three bytes after it are not otherwise used (merged stores of
    neighbours never read, or a longword-sized flag).
108. **A redundant nil test kept.**  utils_$get_canonical_birthpoint
    (0x285E44) tests the load's segment (`tst.l (-16,A6)'; beq) and,
    further on, `cmpa.w #0,A1' of the same value before a bug_check,
    an `if ... = nil then bug_check' the earlier test makes dead; Rev
    8.89 does not remove it.
109. **Loops over vectors counted with a word index and an unsigned
    longword limit, tested at the bottom.**  bv's vector operations
    (bv_$copy 0x224E84 ...: `clr.w D1', `addq.w #1,D1', `clr.l D0;
    move.w D1,D0; cmp.l D2,D0; bls') run once even when the limit
    ((n + 31) div 32 - 1, unsigned) would be -1; written as for loops.
## The memory model (translator PC2, cc.a88k mmt, mmt_utils)

110. **A nil test made with a register holding an unrelated constant.**
    mmt_$points_for_good_behavior (cc.a88k 0x254E7C) tests its first
    descriptor pointer A3 for nil with `cmpa.w D1,A3', D1 holding the
    class set 16#210000 (load, store) it tested just before: `cmpa.w'
    sign-extends D1's low word, 0.  Item 75's reuse of a register's
    constant, for a pointer compared with nil.  dpc tests A3 itself.
111. **A pointer test after a store of another pointer's link.**
    mmt_utils' free_mmt_seqs_and_ltss (0x256CE4) and
    mmt_utils_$analyze_one_bb (0x257942) unlink an instruction or live
    range with `move.l A3,(4,A0)' (or `(12,A1)') and branch on the
    flags of that move (`bne') for the following `if next = nil': the
    store of the value tested sets the condition codes, so no `tst' is
    emitted (fill_in_ltss's like unlinking, 0x257342, does `tst.l').
    dpc tests again.


## The flow graph phases (translator PA2, df_utils, fga, hal, life, sanity; cc.a88k)

112. **An `and' with a mask that clears only low-byte bits done as
    `andi.b'.**  hal_$find_hammocks (0x238818) rounds a block count up
    to 32 bits as `addi.l #31,D2; andi.b #0xE0,D2; lsr.l #3,D2': the
    longword's `and' with not 31 narrowed to its low byte, since the
    mask's other bytes are all ones.  dpc does `andi.l'.
113. **Back-to-back identifier constants without a terminator.**  fga's
    conditionally_asynchronous passes 'setjmp' and 'SETJMP' to idntk
    (length 6 each) from 0x23807E and 0x238084: twelve bytes with no
    pad or NUL, so the next routine's `link' (0x4E56, "NV") follows the
    second; the strings of a routine are laid out at their exact
    lengths when they are not messages ending in %$.
114. **A routine's whole failure path as one branch target that also
    finishes the work.**  conditionally_asynchronous (0x237CC6) branches
    from some twenty tests to 0x23806C, a loop marking the block's
    instructions not examined yet, and returns its flag from there:
    written as `goto 99' to a label before that loop (a flag-structured
    version compiled 0x140 bytes longer).

## The assembler (translator PB2, cc.a88k asm)

115. **A 32-bit word built in a local packed record, field by field.**
    asm_$process_routine's encoder fills the frame's longword at -300
    with byte, word and longword `andi'/`or' pairs (`andi.b #-32,
    (-297,A6); or.b D0,(-297,A6)' for bits 4..0, `andi.w #-993,
    (-300,A6)' for 25..21, `andi.l #-262144,(-300,A6)' for 17..0,
    `bset #3,(-300,A6)' for bit 27): a packed record with variants,
    each field's width choosing the access (dpc does the same:
    asm_word_t).  The template is ORed in at the end (`move.l
    (-300,A6),D0; or.l (-188,A6),D0').
116. **A literal passed by reference placed among the routine's
    strings.**  bug_check's last argument 12 (the mnemonic's length
    for %a) is the longword 0x0000000C at 0x2214B8, between two
    messages; zzzzz_$new_code_cell's `in' opcode 204 is the word 0x00CC
    at 0x21E6BC before append_literal_pool__code_cell's message.
117. **A record's leading fields cleared from a code constant.**
    clear_literal_pool (0x21E768) copies 48 bytes (lo and hi -1, the
    rest 0) with `lea (0x21E7D0,PC),A0' and twelve `move.l (A0)+,
    (A1)+' (the last `move.l (A0),(A1)'), then stores the tails one by
    one: a structured constant (or an aggregate) for the first 48 bytes
    of an 80-byte record.  Written as field assignments.
118. **A char value parameter as a word.**  dump_pass_one_instruction's
    mark is pushed `move.w #0x2000,-(SP)' (' '), 0x2B00 ('+'), 0x7800
    ('x'): the character in the word's high byte, printed with %M1ZA
    from (16,A6).


## The dumps (translator PB3, cc.a88k dmp)

119. **String constants overlapped in the pool.**  dmp_$instruction
    (0x230A2E) pads an operand kind's name from a 24-blank constant at
    0x231D72 whose last two blanks are the start of '  fw=%ld%$'
    (0x231D88, used by the width lines): the pool shares a constant's
    head with the tail of another (a suffix of one string the prefix of
    the next).  Likewise 'AVAIL_ON_ENTRY', 'KILLED', 'LIVE_ON_ENTRY'
    (passed with their lengths, no terminator) lie back to back
    (pattern 113), and identical control strings ('%.', ' %$', ' ]%.')
    are one constant for the whole unit, referenced from routines far
    apart.  dpc lays each out on its own.
120. **A test of a pointer just cleared, folded into a jump.**
    display_ra_info (0x2336CA) clears A3 (`suba.l A3,A3') and branches
    straight to its epilogue (`bra.w 0x233878'): the loop over the
    conflicts' displacements and the preferenced set that follow are
    never reached, though their code is there, and the loop's test at
    its bottom is skipped too.  Written as `c := nil; if c <> nil then
    begin repeat ... until c = nil; ... end': Rev 8.89 knows the
    register's value from the clear (pattern 75) and drops the test.
121. **An operand's instruction computed inline.**  print_lts_list
    (0x233054) finds the instruction of a segment's operand as
    `operand - 32 - 12 * operand^.num' (`move.b (A0),D1; lsl.w #2;
    ...; subi.l #32; sub.l D4'), utils_ins_$operands_instruction's
    body, without a call: dmp does not open utils.ins.pas (an inline
    function or a macro in the original; written as the expression).
122. **A record after the object it describes, reached by a negative
    displacement.**  print_alias_desc (0x230834) reads a load's or
    store's alias descriptor (alias_$desc_t, 24 bytes) at the
    instruction's address less 24 (`subi.l #24'): lir allocates it in
    front of the instruction.
## The calling conventions and the LIR checks (translator PA3, call_conv, sanity, lir_utils; cc.a88k)

123. **A boolean register as a `btst' bit number.**  at_call_conv
    (cc.a88k 0x0B49EE) tests a kind 175 callee's byte +76 with
    `btst D3,(76,A2); sne D3', D3 holding nested, false (0) on that
    path: bit 0.  Written `(byte & 1) <> 0'.  Item 75's reuse of a
    register's value, as a bit number.
124. **An address loaded and never used.**  sanity_$check_entire_
    routine's third and fourth walks load lir_main_c86's address into D3
    (`lea 0x48C032,A1; move.l A1,D3', then `tst.w (A1)' through it) and
    `move.l #0x48BFEC,D4' (lir_main_c40's) that nothing reads before D4
    is reloaded.
125. **A word parameter before a longword: frame 8:w, 10:l.**
    make_expression_temporary (isc_user_routines 0x2144EA) is called
    `subq.l #2,SP; pea 0x20; move.w #122,-(SP)' (8 bytes): the word
    first at 8, the longword at 10, then two bytes of pad.
126. **A record array's elements of 26 bytes.**  at_call_conv's argument
    descriptors (call_conv_$arg_t) are indexed by `add.l; move.l; lsl.l
    #2; add.l; add.l; add.l' (26k) and the record allocated as 26(n - 1)
    + 108 bytes; copies move 6 longwords and a word.  dpc lays the
    record out at 26 bytes too (checked with sizeof).
## The common subexpression phase (translator PC4, cc.a88k com)

127. **A small local set kept in a data register.**  com's
    process_instruction (cc.a88k 0x22B46C) keeps a `set of 0..31' of
    the operand numbers whose canonical birthpoints it has cached in
    D6: tested `cmpi.l #31,D5; bgt; moveq #31,D0; cmp.w D5,D0; bcs;
    btst D5,D6; bls' (the range check's carry and btst's Z together),
    an element added by clearing a frame longword, `bset D5,(A0,D0.w)'
    into it and `or.l (-752,A6),D6'.  dpc refuses `in' on a set it
    holds in a register (docs/dpc-gaps.md 30).
128. **A nested routine that uses nothing of its parent called without
    a static link.**  ltss_on_stores_to_same_addr's nested
    get_the_right_instr (0x229968) is called `pea (A0); bsr' with its
    one argument only, and reads no frame of its parent.
## The debugger's lifetimes and the scheduler's utilities (translator PB4, cc.a88k dbg_life, sched_utils)

129. **A for loop's longword limit read as its low word.**  dbg_life's
    fill_not_killed_sets counts its live ranges `for i := 1 to
    rtn^.l192' with an integer index as `move.w (194,A1),D4; subq.w
    #1,D4' (the longword at +192 read at +194), the slots `move.w
    (198,A2)' of rtn +196, and write_register's words `move.w
    (34,A5)' of a longword module variable at +32; write_spilled_var
    computes `slot + words * 32' into an integer in word arithmetic
    from the same low word (`lsl.w #5'), where kill_spilled_var,
    whose result is a longword, reads the whole longword.  dpc reads
    the longword and narrows.
130. **A 2-byte argument pad left on the stack across a call for the
    next call's word.**  find_symbols pops 14 of the 16 bytes pushed
    for dbg_life_$open_pc_range (`lea (14,SP),SP') and pushes the next
    call's word without `subq.l #2,SP'; dbg_life_$process_routine pops
    2 of 4 after dbg_life_$initialize (`addq.l #2,SP') before mrh_$alloc's
    word: pattern 51 for internal routines.

## The LIR utilities, continued (translator PA4, lir_utils; cc.a88k)

131. **utils_ins_$operands_instruction inline in a unit that opens
    utils.ins.pas.**  lir_utils_$trans_insert_move (cc.a88k 0x24C312)
    finds op's instruction as `move.b (A1),D0; lsl.w #2,D0; ...; subi.l
    #32,D2; sub.l D1,D2' (pattern 121's expression) though lir_utils
    opens utils.ins.pas and has no copy of the insert's routine
    (pattern 98): written as the expression.
132. **A call pushing fewer arguments than the callee reads.**
    The routine was declared `options(variable)'.  lir_$get_new_
    instruction_no_exceptions (0x2433C2) passes its five frame slots (8,
    12:w, 14, 18, 22) on to begin_instruction, but most callers push
    three (`subq.l #2,SP; clr.l -(SP); move.w (10,A3),-(SP); move.l
    #0x48AD00,-(SP)'), four with the memory home (after `pea 0x2000'),
    and five where the operands are counted: the slots not pushed are
    read as whatever lies above (begin_instruction reads 18 only under
    flag bit 13).  Six routines of cc.a88k's back end are so:
    lir_$get_new_instruction and .._no_exceptions, begin_instruction,
    lir_$simple_instruction, prolog_store_instruction and
    epilog_load_instruction.  An argument the source gives as nil or 0
    is pushed (`clr.l -(SP)' twice in lir_$branch_instruction's call of
    begin_instruction, 0x246992), so a short call says which were left
    out.  The pad is of the arguments given: `subq.l #2,SP' for 10, 14
    or 18 bytes.  To look for more: the pushes outstanding at each call
    against the highest (n,A6) the callee reads.
## The induction variables (translator PC5, cc.a88k iv)

133. **A function returning a 12-byte record through its caller's
    space.**  ixr_$get_induction_instantiation_from_operand (cc.a88k
    0x23D9A0) is called `pea (-68,A6)' after its arguments, so the
    result's address is at (8) and the parameters start at (12); it
    builds the record in a local and copies it out at the end (`lea
    (-56,A6),A0; movea.l (8,A6),A1' and three `move.l (A0)+,(A1)+');
    the callers copy it again to a local of their own.  dpc does the
    same for a function of a record type (checked in its output).
134. **Routine pointers passed by reference as constants placed after
    the routine.**  iv_$locate_induction_variables_at_loop_end
    (0x23FA6A) calls iv_$walk_basic_blocks_in_order with `pea
    (0x23FAFA,PC)' (a longword 0: nil) for both nil arguments and `pea
    (0x23FAFE,PC)' (the longword 0x0023E2B6, the scanner's address);
    iv_$process_routine's four constants are at 0x240152..0x24015E, and
    its second walk pushes the nil constant's address twice (`move.l
    (SP),-(SP)').  The walk's parameters are `in' (item 116 for routine
    addresses); dpc places and shares the constants the same way.
135. **Stack pops merged across calls with uneven counts.**
    ixt_$replace_induction_expr (0x23EC12) pushes 32 bytes for
    ixt_$create_increment_instruction and pops 30 (`lea (30,SP),SP'),
    then pushes 10 for ixr_$find_induction_expr and pops 12;
    create_operand_from_elaborated_expression leaves
    lir_utils_$add_lts_to_lr's 16 bytes on the stack on its way to the
    epilogue.  The two-byte pads after a longword (item 125's) are
    popped with the next call's arguments.
136. **An argument pushed for a callee that reads none.**
    iv_$locate_induction_variables_at_loop_end pushes the block (`pea
    (A2)'; `addq.w #4,SP' after) for ivr_$finalize_induction_variables,
    which never reads (8,A6): written as an unused parameter (cf. item
    103, where the push belonged to another call).

## The register allocator's utilities (translator PB5, cc.a88k ra_utils)

137. **A real constant stored to a single real field as its bits.**
    choose_spill_cost (cc.a88k 0x26EC9A) stores a live range's spill cost
    (+28, a single) as `clrl (28,A2)' for 0.0 and `move.l #0x3F800000,
    (28,A2)' for 1.0: no FPP call for a constant assignment.  The
    integer-times-real roundings (`round(n * 0.9)') go through fpp_$
    (0x00BC for a word operand pushed by value, 0x00C4 for a longword,
    0x00A0 and the double, 0x0154 0x0068 the round to D0).
138. **A routine passed as a parameter set up at the parent's entry.**
    ra_utils_$add_spill_code (0x270F0C) builds new_db_lts's trampoline
    (item 12) and calls cache_$clear first thing, though the routine is
    passed only deep inside two loops (to lir_utils_$flesh_out_new_load_
    or_store), and on paths that return early too.
139. **A word of flags cleared once per outer iteration, reset per
    operand.**  add_spill_code's reload facts (-106, a byte count and a
    byte of flags) are `clr.w' for each instruction and `move.w #128'
    for each read operand; a write operand that is not also read sees
    the flags its instruction's previous operands left.  Written as a
    variant record (ru_fl_t) with the word's view.
## The loop optimizer (translator PC6, cc.a88k oli)

140. **A longword module variable multiplied as its low word.**
    oli's excess_register_pressure and build_bookkeeping_structures
    size their tables `move.w (11842,A5),D0; muls.w (11834,A5),D0;
    lsl.w #3,D0' (cc.a88k 0x25B6BA, 0x25C1AC): the interval and the
    iteration count are longwords at +0x2E40 and +0x2E38, read at +2
    and multiplied as words for mrh_$alloc's word size (pattern 129
    for a product).  dpc multiplies the longwords and narrows.
141. **An array's leading elements folded into the index's
    displacement.**  oli's tables by instruction number (element k at
    A5 + base + 4k, k from 1) are reached `lea (4,A5),A0' then
    `(5652,A0)' with A0 stepping by 4 (reverse_iteration_numbers
    0x258030), or `lea (0,A5,D1.l),A0; move.b #0,(11255,A0)' for a
    boolean array from 1 (init_sched 0x258630): the displacements
    name the nonexistent element 0, so the declared arrays (from 1)
    sit 4 (or 1) bytes above them.  Not a difference; noted for
    reading offsets.
142. **A routine that ends without setting its result on a path.**
    consumed_in_downstream_bb (0x25BE02) returns D0 as it holds the
    parameter's address when the final segment reaches no other block;
    get_materialized_in_re_duction_lr returns A0's leftovers on two
    paths.  Written with the result unassigned there.

## The LIR's frame code (translator PA5, lir_main; cc.a88k)

143. **A set held in a register ored from a frame copy that is never
    stored.**  lir_main_$entry (cc.a88k 0x249756) counts the
    conventions' floating registers into two `set of 0..31' kept in D1
    and D2 (`clr.l D0; move.l D0,D1; move.l D0,D2'), but each union is
    built in frame temporaries from the variable's frame home (`lea
    (-32,A6),A1; move.l (A1)+,D6; or.l (A0)+,D6'), which nothing ever
    writes, and the result is loaded back into D1 (`move.l (-168,A6),
    D1'): the union's left operand read from the variable's memory
    home while its value lives in a register (cf. item 127, dpc gap
    30).  Written `s1 := s1 + [r] + [r - 1]'.
144. **A call's argument area popped short and the next call pushed
    without its pad.**  lir_main_$entry pops 6 of lir_$add_flow_graph_
    edge's 8 bytes (`addq.l #6,SP', 0x249878) and lir_main_$handler_
    reentry 2 of lir_$label's 4 (`addq.l #2,SP', 0x24A182): item 130
    for global callees.
145. **Byte module variables packed one to a byte.**  lir_main's data
    has booleans at +0xC88, +0xC89 and +0xC8B..+0xC8E (and +0xDA4,
    +0xDA8, +0xDAA, +0xDB4 followed by unaddressed bytes): Rev 8.89
    gives a boolean module variable one byte.  dpc gives each two
    (docs/dpc-gaps.md 37).

## The loop optimizer, continued (translator PC7, cc.a88k oli)

146. **A run of a record's middle fields stored from a code constant.**
    adjust_induction_vars (cc.a88k 0x25F6EC) sets an adjustment record's
    final.kind (+34, a word 3), final.value (+36, 0) and mods (+40,
    nil) with `lea (0x25FAF6,PC),A1; lea (34,A0),A3; move.l (A1)+,
    (A3)+' twice and `move.w (A1),(A3)': ten bytes 00 03 00 00 00 00 00
    00 00 00 after the routine, three consecutive constant assignments
    merged and copied (pattern 117's form, not at the record's head).
    dpc stores each field.
147. **A record function result written straight to the caller's space
    on one path.**  get_exposed_operand (0x25D50C) builds its result in
    a local and copies it to (8,A6)'s address at its end (pattern 133),
    but its first path (no induction or reduction record) stores the
    kind and live range through (8,A6) directly and branches to the
    epilogue past the copy (`movea.l (8,A6),A0; move.w #1,(2,A0)';
    0x25D65A).  Written with the local on every path.

## The register allocator (translator PB6, cc.a88k ra)

148. **A data register's leftover value as a `btst' bit number on
    memory.**  ra_$accumulate_true_writes (cc.a88k 0x26D41E) tests a
    move's sets_cc with `btst D2,(A0)', D2 still holding the class mask
    0x100004 it tested just before: on memory `btst' takes the bit
    number modulo 8, so bit 4.  Item 123's reuse, for a constant bit
    number.
149. **The FPP's single operations (fpp_$eslv) in groups of twelve.**
    0x0000 add, 0x000C subtract, 0x0018 reverse subtract, 0x0024
    multiply, 0x0030 divide, 0x003C reverse divide, 0x0048 compare (the
    codes for `bpl'/`slt'); +8 takes an immediate single (0x002C 2.0,
    0x0050 1.0 or 1.0e-4); the accumulator is the last operand pushed,
    so `x := x - w' is 0x000C after `push w; push x' and `x := x - 2.0 *
    w' 0x0018 after `push x; push w; 0x002C 2.0'.  fpp_$ (doubles):
    0x005C an integer operand, 0x00C4 a longword, 0x00A0 a multiply by
    an immediate double, 0x007C the accumulator stored to an address
    operand, 0x0078 an immediate loaded, 0x0148 the power (accumulator
    ** the stored operand: ra's `2.0 ** (depth * 4.0)', 0x266C90 and
    0x269B32), 0x00D4 0xFF3E the result stored as a single.
150. **A constant comparison repeated, its second arm dead.**
    ra_$remove_lr_from_graph (0x26ABF6) tests `moveq #1,D0; cmp.w
    (58,A2),D0; bcc' twice: the arm after the second test (the live
    range moved between work lists) is never reached (an `else if' of
    the same condition; docs/questions.md 230).
151. **A routine's whole body jumped over, again.**
    ra_$spill_zero_cost_lrs (0x26D51C) returns false at once (`clr.b
    D0; bra.w' to the epilogue); its loop's live range is never set
    (item 101).
152. **A pointer list's link tags in the low bits.**  The conflict
    records' pointers (a live range's +44, a record's +8 and +12) are
    masked `andi.l #-4' before each use, and a record's +15 bit 0 (the
    low bit of its second link) marks it removed from the graph.
## The POST phase and the LIR builder (translator PA6, cc.a88k post, lir)

153. **`bset' with a bit number above 7 on a byte in memory.**
    lir_$begin_compilation (cc.a88k 0x242A52) sets two flags of
    lir_main_250 as `bset #14,0x48B650' and `bset #15,0x48B64E': the
    68000 takes a memory bit number modulo 8, so these are bits 6 and
    7 of the bytes +84 and +82; Rev 8.89 wrote the flag's number within
    its word (the field's word offset) for a byte access.  dpc emits
    the byte's own bit numbers.
154. **Tables of a byte-sized type laid out two bytes an element, the
    value in the first byte.**  lir's module data (+0x130 .. +0x16F,
    +0x260 .. +0x2DF, +0x3A0 .. +0xC05) and the section
    lir_readonly_tables (+0x300, solution_kind.init's operand kind to
    solution kind) hold 0..31 values (operand$t, solution$) as one
    byte followed by an unset byte (the .rwdi records set the even
    addresses only).  Written as two-byte packed records (solution_
    kind.init); dpc gives an array of 0..255 a word each with the value
    in the low byte.

## The scheduler (translator PB7, cc.a88k sched)

155. **A constant's register used as a shift count.**  register_pressure
    (cc.a88k 0x275382) loads its count's initial 2 with `moveq #2,D1'
    and computes the opcode's attribute index with `lsl.w D1,D0' twice
    (every other index in the unit is `lsl.w #2,D0'): item 75's reuse
    of a register's known value, as a shift count.  dpc shifts by an
    immediate and initializes the count apart.
156. **An element added to a 96-bit set through a cleared temporary.**
    test_p1_call_lock and test_p2_call_lock (0x2749A4, 0x276474) add a
    register number to a `set of 0..95' as `clr.l' three times into a
    frame temporary, `moveq #95,D0; sub.w D4,D0; bcs' (skip), `lsr.w
    #3; bset D4,(A0,D0.w)', then `or.l (A0)+,(A1)+' three times
    (`dbf'); the membership test is the guarded `btst' (`moveq #95;
    sub.w; bcs; lsr.w #3; tst.w; btst; bhi').  dpc refuses both
    (docs/dpc-gaps.md 29, 38).
157. **A 42-byte record copied as five longword pairs and a word.**
    pass2 (0x278900) copies its fitter records (`moveq #4,D0; move.l
    (A0)+,(A1)+' twice, `dbf D0', `move.w (A0),(A1)'); 12-byte queue
    cursors are three `move.l'.
158. **A loop re-entered past its own test.**  pass2's cycle loop, when
    select_first_instruction asks for a stall cycle, calls
    generate_stall_cycle and branches back to the slots' clearing
    (`bra' 0x278980), not to the loop's test of the ready queue
    (0x278D90): a repeat ... until inside the while.
## The LIR builder (translator PA7, cc.a88k lir)

159. **Module variables declared in an include file laid out in the
    reverse of their declaration order.**  lir's twelve build_ tables
    (build_action.init .. build_properties.init in the include order)
    lie at +0x3A0 (build_action) down to +0x000 (build_properties), each
    table's own entries ascending; the messages the build_message table
    points to lie before A5 (0x486D98 .. 0x48717F, the last kind's
    first), with the output file's variable at A5 - 0x3EC.  dpc lays
    defined cells out in define-list order: lir.pas defines them in
    address order and the .init files give their values with second
    define statements.
160. **An eight-byte set difference stored from its second longword.**
    call_or_svc_argument_register (0x247BDC) builds [r] and [r2] in two
    frame longwords, subtracts them from the eight bytes at the sets'
    address (`move.l (A3)+,D6; not.l D6; and.l (A0)+,D6; move.l D6,(A4)+'
    twice) and stores the second result into the first set
    (docs/questions.md 248).
161. **A constant word argument of the form `move.l #0x10010,-(SP)' for
    a word pair.**  lir_$complete_instruction and lir_$common_lhs_rhs_
    token pass build_non_register_reference's number and properties (1
    and 16, 2 and 8) as one longword: pattern 105 for an internal
    callee.
162. **A case whose arms end in a write share the last call.**  The
    printers of isc_user_routines (il_node_to_string 0x21805C,
    solution_to_string 0x219FA6, block_rec_to_string, label_to_string,
    vatt_rec_to_string) push each arm's last PAS_$WRITE arguments and
    branch to one `jsr pas_$write' (0x219434, 0x21AA1A, ...), even
    where the arms write different kinds (a string, a character, an
    integer): cross-jumping of the identical call tail.  Write each arm
    as it is; the shared tail is the compiler's (translator PD2).
163. **Two case labels with the same action kept apart.**
    il_node_has_integer_value (0x2121E6) and il_node_to_integer_value
    compile `77 .. 86, 200: ...; 87: ...' (one label list of eleven,
    then 87 with an identical arm) as a comparison chain ending in two
    copies of the action: the source's two arms, not one (translator
    PD2).


## The generated ISC (translator GA, cc.a88k)

164. **A routine longer than 32 KB reaches far code through thunks in
    its module's data.**  isc_print_il_node (isc_debug, 0x0BD1DC,
    0x168C0 bytes) has 54 `jmp (-n,A5)' (n = 12, 20, 28, ..., 420: one
    per far target, the one at -20 used 90 times, -380 96 times, -244
    28 times); each 8-byte cell holds `jmp abs.l <target>' and a pad
    word, initialized by .rwdi (isc_debug's data below A5 0x44E9A8:
    A5-12 = `jmp 0x0D3A80', A5-20 = `jmp 0x0D3366').  The targets are
    tails shared by many paths (cross-jumping): the first, at 0x0BD20E,
    pushes a write's arguments and jumps to `jsr pas_$write; writeln;
    return' at 0x0D3A80, 92 KB away.  dpc has no such form (a gap when
    isc_debug is translated).
165. **An empty procedure is a bare `rts'.**  45 of the ISC's pass-2
    actions (exported routines, called through isc_pass_2_main's table)
    are the two bytes 4E75 with no link, no A5 load and no unlk, though
    every non-empty action of the same modules loads A5 even when it
    does not use it (rule 2's at 0x1AA44C).  docs/iscg-design.md 1.1.
166. **Two boolean fields set by one `or.w'.**  Rule 397's pass-1 action
    (0x14B59C) sets bit_7_was_sign_extended and bit_15_was_sign_extended
    (+81 bits 5 and 4) with `moveq #48,D0; or.w D0,(80,A2)': the word at
    +80 covers the byte at +81.  Whether two assignments were merged by
    the compiler or the generator wrote one statement is not known.

## isc_debug (translator PE, cc.a88k)

167. **Every entry of a far `case' table has a stub of its own.**
    isc_print_il_node's jump tables (0x0BDE48: 153 entries; the
    assignment operators' 0x0BE6E6: 37; the tree operators' 0x0CA958:
    88) give each entry a 4-byte `jmp (-n,A5)' stub, even the 89
    entries that go to the otherwise arm (`jmp (-20,A5)') and the 10
    that go to the case's end (`jmp (-244,A5)'); the near arms of the
    nested tables are reached directly.  Pattern 164 counted the thunk
    cells: they are 53, A5-12 .. A5-428 (eight bytes nothing reads
    below them, from A5-436), each used by exactly one stub or arm end
    except -20 (90), -244 (28) and -380 (96).
168. **A long routine repeats its identifier tables.**  The writes of an
    enumerated value pass the type's identifier table pc-relative
    (`pea (d16,PC)'), so a routine longer than 32 KB gets a copy within
    reach of each group of writes: an_kind_t's at 0x0BD2D2, 0x0C523A and
    0x0D44BE, the tree operators' at 0x0C69A4, 0x0CE4C6 and 0x0D3F0C,
    the variable allocation kinds' at 0x0C7A7C, 0x0D2E18 and 0x0D5D6C,
    and so on (tools/cc_enumnames.py lists them all), between the arms.
169. **An enumerated value held in a byte written through a longword
    temporary.**  `write(t(ord(b)):1)' for a byte field b: `clr.l D0;
    move.b (n,A0),D0; swap D0; clr.w D0; move.l D0,(-8,A6); pea
    (-8,A6)', so the word at -8 holds the value (a 4-bit or 2-bit field
    the same, through `and.b'/`and.w', `lsr.l'), with the identifier
    table and `move.l #16#10000' (width 1, no digits) and format
    16#0F65.  A word field is passed by its own address.
170. **pas_$write's format words seen in isc_debug** (the high byte the
    default width, bits 7..6 the width's form, 5..4 the size, 3..0 the
    kind: source/evidence/lib/ftnlib/pasio.codegen.md): 16#0A71
    integer32 with a width, 16#0A31 integer32 without one (pointers
    written as integers: `write(integer32(p))'), 16#0A60 integer,
    16#0A68 a word subrange 0..65535 (unsigned), 16#0A79 an unsigned
    longword (a byte subrange through `clr.l; move.b' into a temporary,
    or a 0.. subrange longword field), 16#0F54 boolean (a packed one
    through `btst; sne' or `tst.b; smi' into a byte temporary), 16#0F65
    enumerated, 16#1877 double with a width, 16#0112 char (also a
    printer function's char result, stored to a byte temporary),
    16#0033 and 16#0023 character arrays.
171. **A constant compared twice in a try loaded once.**  pattern_matcher
    tests both children's kinds against the same kind with one `moveq
    #8,D0' and two `cmp.w (108,An),D0' (0x2058B4, rule 306's try under
    f_div_top); a single test is `cmpi.w #k,(108,A0)'.
172. **Case arms cross-jumped into one another.**  pattern_matcher's 683
    tries (in 184 arms) are 650 calls of hard_work in the code: an arm
    whose tail is the same as another's jumps into it, and each arm's
    last try is `pea rule; bra 0x2083AC' into the one call at the end
    of the last arm (followed by `bra' to the case's end).  A failing
    test of a try branches to the next try or to its copy in another
    arm.  docs/iscg-design.md 9.1; tools/iscg_extract.py follows the
    jumps.


173. **Two word arguments pushed as one longword.**  pass_1
    (isc_pass_1_main) calls new_solution(isc_heap, kind, nchildren, inh,
    node, il_kind) with kind and nchildren constants pushed together:
    `move.l #16#160002,-(sp)' (kind 22 proper_subtree, 2 children) at
    0x0F06F2, and #16#160000 .. #16#160005 in the other cases.

174. **A common subexpression kept across statements.**  The operator
    routines of isc_pass_1_main compute `depth + 1' once (`move.w D2,D3;
    addq.w #1,D3') for the first child's pass_1 and push D3 again for
    the later children's (isc_assign_node_add_to_aop 0x0DCC40,
    0x0DCD18), although the statements between call routines.

175. **Adjacent field copies merged through a post-increment.**  The
    copy of required_precision (+28) and of the position (+32: line and
    statement number) from the node's inherited attributes is `lea
    (28,A3),A0; move.l (A0)+,(28,A2); move.l (A0),(32,A2)' in every
    child block of isc_pass_1_main (0x0E6170).

176. **A constant index folded into an absolute address.**  rlen_arith(5)
    (the word table at isc_readonly_tables +0x140, its low byte) with a
    constant rlen is `move.b 0x2BCF47,(38,A2)' (isc_dindex_node), with
    a variable one `movea.l #0x2BCDFC,A1; move.w (24,A0),D1; add.w
    D1,D1; lea (0,A1,D1.w),A1; move.b (321,A1),(38,A2)' (0x0E6196).

## The generated pass-2 actions (translator GC, cc.a88k)

177. **Every module has a data block, four bytes at least.**  The 25
    pass-2 modules declare nothing (their actions read no module
    variable) yet own four bytes each: A5 0x480058 + 4k in section
    order, k = 0..24, including 0x4800A8 and 0x4800AC of sections 21
    and 22, whose actions are all empty and never load them.  std's
    four bytes (lang/common/source/std.pas) are the same thing.  dpc
    allocates nothing for such a module (nothing to compare).
178. **Two constant word arguments pushed as one longword.**
    pattern_match_error(pme, kind, math, line), four words: `move.w
    (32,A1),-(SP); clr.l -(SP); move.w #2,-(SP)' (0x1F722A, rule 120's
    action): kind and math, both 0, by one `clr.l'.
179. **`movea.l A0,A0' as a filler.**  0x2048 before a `dbf' loop's
    head (0x1CFB4E, rule 211's action, after the count is set up), and
    as the word after a module's last routine to keep 4-byte alignment
    (0x1CF06E after rule 1's `rts'); dpc pads with the same word
    (`.balignw 4,0x2048').
180. **A pop that keeps part of the arguments as the next call's pad.**
    After debug_lir_$label (8 bytes of arguments) `addq.l #6,SP'
    (0x1F014C), after a 24-byte simple_instruction `lea (22,SP),SP'
    (0x1F0122): the two bytes left are the `subq.l #2,SP' pad the next
    call with a word argument would push.
181. **An argument pushed again from the stack.**  `move.l (SP),-(SP)'
    (0x1F9AE6, rule 122's action): the value just pushed for this call
    is pushed once more for the next parameter.
182. **A boolean copied between packed bytes.**  `btst #3,(115,A2); sne
    D0; clr.l D1; lsr.b #7,D0; lsl.b #3,D0; or.b D0,D1; andi.b
    #-9,(115,A0); or.b D1,(115,A0)' (0x1BBEBA, rule 16's action):
    result.already_through_pass_2 := $1.already_through_pass_2.
183. **Signed division by a power of two.**  `move.l (360,A2),D1; bpl
    +2; addq.l #3,D1; asr.l #2,D1' (0x1AA724, rule 12's action): l360
    div 4, then the `beq' of the asr's flags is the `for' loop's guard.
184. **A call's arguments left on the stack to the epilogue.**  The
    pattern_match_error call at 0x1BC1C4 (rule 33's action) is not
    popped; the arm joins the other with eight bytes more on the stack
    and `unlk' discards them.
185. **A0 read after a procedure's call.**  `jsr
    set_isc_is_cse_on_live_range_if_local_cse; move.l A0,(20,A2)'
    (0x1A7AEC, rule 489's action) and `jsr
    side_effect_set_var_$address_exposed; move.l A0,(-8,A6)' (0x1AB17E,
    rule 442's action): the callers use the pointer argument the
    procedure left in A0 (docs/questions.md 285).
186. **A branch to a re-test threaded to the re-test's target.**
    entry_blk (0x0E409A): `bne' on the block's two bits goes straight to
    the kind-2 rewrite (0x0E415A), past the `tst.w d0; bne' (0x0E40B0)
    that tests the same bits again after the comparison with il_180's
    block; the then part `(bits <> 0) or (+188 <> il_180's +188)' and
    its inner `if bits <> 0' compile so (also function_blk,
    procedure_blk).
187. **An or-chain's last two tests merged with `seq' and `or.b'.**
    f_math_top (0x0E993A): `cmpi.w #12,d1; seq d0; ...; or.b
    (424,a3),d0; bmi then', the test of opmod1 = 12 and the boolean of
    isc_readonly_tables +424 by opmod1 evaluated together before the
    branch, the earlier tests (15, 14, 11) each a `beq then' and the
    last (13) a `bne else'.
188. **Module arrays begin on 8 bytes.**  The pass-1 modules' cost
    tables (`array [0..16]' of bytes or words) lie 24 and 40 bytes apart
    with the padding unset (module 07: tables at A5+0, +24, +48, +88);
    the module's last table is not padded (its block ends at the next
    pas_$output).  Also isc_pattern_matcher's pm_check_permissible at
    +0x8D0 after 563 longwords ending at +0x8CC (question 275's four
    bytes).  dpc packs (docs/dpc-gaps.md 47).
189. **Module data past 32 KB through an absolute base.**  Module 02
    (38,172 bytes): `movea.l #0x45732C,A0; lea (0,A0,D0.w),A1; add.w
    (3440,A1),D1' (0x1057BE), the far tables from A5 + 0x7FCC (not
    8-aligned), a later rule's small tables placed in the room left
    below 32 KB (docs/questions.md 297).
190. **Conditions: top-level `and'/`or' short-circuited, their operands
    evaluated into bytes.**  `cmpi.w #4,(16,A2); seq d0; cmpi.l
    #32,(24,A4); seq d1; and.b d1,d0; bmi' (rule 4, 0x11D656): each
    operand of the top-level `or' a byte expression, the `or' itself a
    branch to the next conjunct; function values combined the same way
    (`not.b d0; ... and.b d1,d0').
191. **A boolean function's value into a packed field.**  `jsr f; lsr.b
    #7,d0; clr.l d1; lsl.b #3,d0; or.b d0,d1; andi.b #-9,(83,A2); or.b
    d1,(83,A2)' (rule 397, 0x14B5C8; `add.b d0,d0' for bit 1, no shift
    for bit 0); a boolean copied into bit 7: `smi d0; clr.l d1; andi.b
    #-128,d0; or.b d0,d1; andi.b #127,(81,A0); or.b d1,(81,A0)' (rule
    69, 0x0F2068).
192. **Adjacent fields cleared, copied or set together.**  `clr.l
    (70,A2)' for ip_reg_max and ip_reg_result (rule 397), `move.l
    (70,A3),(70,A2)' copies, `moveq #48,d0; or.w d0,(80,A2)' sets two
    booleans of +81, `andi.w #-49,(80,A3)' clears them (rule 380).
193. **Block copies of fields through postincrement.**  `lea
    (32,A2),A1; lea (32,A0),A3; move.l (A1)+,(A3)+; ...' (rule 529,
    0x11C882); constants copied from the code: `lea (pc),A0; lea
    (32,A2),A1; move.l (A0)+,(A1)+ ...' (rule 13, 0x13D232).
194. **String constants shared by a module's routines.**  Rule 397's
    "Infinite cycle prevented ..." is `pea (0x144C0E,pc)', inside an
    earlier action of module 14.
195. **abs, min and max by branches.**  `tst; bpl +; neg; +:' for abs
    (rule 102), `cmp.l d0,d1; ble +; move.l d0,d1' for a minimum
    (rule 17, 0x13E14E).
196. **A bit of a word or longword field tested on its last byte.**
    `btst #0,(39,A4)' for bits_trusted & 1, `btst #0,(35,A4)' for
    bits_known & 1 (rule 150, 0x0F873E).
197. **The run time's 32-bit multiply, divide and remainder.**  `jsr
    m$mis$lll' (0x49300C), m$ois$lll (0x493000), m$ois$wlw (word result,
    a word divisor), m$dis$lll; arguments pushed right to left like a
    call's; they change only D0 (rule 158 reads D1 after m$ois$lll,
    0x0FFF94).
198. **Rules 399 and 402: the arm removed.**  Only `btst #5,(39,A3)'
    survives between the result/work clears and the epilogue
    (0x14B8C8), the restores already begun (docs/questions.md 299).
199. **Temporaries computed before a new solution's first stores.**
    Rule 258: an abs of two attributes between new_solution and the
    which_transform store; rule 200: a frame temporary set
    on both arms of an if (`move.l #512,(-8,A6)' / `clr.l (-8,A6)',
    0x154BE2) and tested later.
200. **Module data past 32 KB: which variables go far.**  In the two
    pass-1 modules over 32 KB (02, 24) the cost tables lie in order, each
    on 8 bytes, while a table's start plus three times its rounded size
    (24 bytes, 40) is within 32 KB; a table that fails goes far, and
    later small ones still fill the room below 32 KB (module 24: rule
    186's tables 92.. far from A5 + 0x7FC4, rule 188's first two byte
    tables near at +0x7F98 and +0x7FB0); the far tables follow the near
    ones' end rounded to 4 (+0x7FC1 -> +0x7FC4; module 02 +0x7FC9 ->
    +0x7FCC), in order, each on 8 bytes from there (item 189;
    docs/questions.md 301).
201. **A branch on the flags of the stores that end both arms.**  Rule
    211 (0x163B24): every way into the join ends in `move.l Dn,
    (356,A3)' (the registers differ: D0, D5) and the join tests `bne' at
    once: the stored field compared with 0.
202. **The FPP's test of a double against zero.**  Rule 9 (0x11DD9E):
    `pea (12,A1); jsr fpp_$', the words 0x0074 0xFF34, then `seq d0'
    (literal_64_bits_value_is_zero; final.pas floatop's `= 0.0' has
    the same words, docs/dpc-gaps.md 7); rule 10 (0x11DEB6) converts the
    same double to a single with 0x0074 0x00D4 0xFF3E into a temporary
    and copies it to a four-byte local read as a longword.  Rule 177
    (0x16ACF6) is item 148 again: `btst D2,(81,A0)' with D2 the 5
    loaded for a kind compare (bit 5 of +81).
203. **pas_$write's arguments: only the fields the kind reads.**  (All
    3,816 sites in cc.a88k; scan in the lead's scratchpad, lead/wr3.py.)
    The callee sees fmt @0, file @2, the value's address @6, then @10,
    @12, the names @14 and a slot @18; Rev 8.89 pushes only as far up as
    the last field the kind uses (format words: item 170).  A character
    array pushes its length word @10 (`move.w #34; pea; file; #16#33',
    isc_pass_1_04 0x10A0BA, `lea (12,SP)'), and with `:w' the width @12
    above it (16#73, mu_$dump 0x597A2); the integer kinds push only the
    width word @10 (0x0BEA14, `:1'), with no digits word; a char pushes nothing
    above the value but has its @10 word reserved, by `subq.l #2,SP'
    (mu_$dump 0x59892) or, more often, by the word a previous call's
    `lea (10,SP)' left behind after a 12-byte push (0x098906, then
    `pea "."; file; #16#112' and `lea (12,SP)' at 0x09891C).  Only the
    enumerations push the whole heading: `pea names; move.l
    #(w<<16 | digits); pea value', 20 bytes with the @18 slot taken the
    same way (0x0BDDAE..0x0BDDC8; `subq.l #2' first at 0x20B5B0).  dpc
    always passes the whole heading (`subq.l #2; clr.l' names, `move.l
    #16#220000'): the same result, extra fields (domain-pascal-j714,
    held with the Rev 8.89 form work).  Every integer site here has an
    explicit width, so the form without one is not seen.
204. **`or else' by branches, `or' whole.**  A condition of booleans
    joined by `or' is evaluated whole (`move.b (75,A0),D1; or.b
    (74,A0),D1; bpl', opt_main's make_new_postorder_node_list
    0x0E06C4; `or.b (74,A3),D0; bmi', 0x0DCF1C), one written `or else'
    by branches: `tst.b (74,A0); bmi; btst #6,(72,A0); bne' (cg_top's
    label_proc 0x0FE17C, the label's abnormal or else not fwrd),
    `tst.l (64,A0); beq; tst.b (74,A0); bpl' (0x0FE1C0), `tst.b
    (74,A2); bmi; tst.b (75,A2); bpl' (reg_save's
    registers_preserved_by_statement 0x0ED236).  dpc compiles both as
    the image does.  The rule holds for every condition, comparisons
    included: a plain `(a = 0) and (b = 0)' is `seq; seq; and.b; bpl'
    (oli's can_join, cc.a88k 0x259B92), and `(t^.op = f_div_top) or
    (t^.op = f_mul_top)' the same beside an `or else' of two kinds that
    jumps (opt_general's is_scale_candidate, cc.m68k 0x0D6412,
    0x0D6446).  So a condition that branches at each test is written
    `and then' or `or else', most of them in both programs: 6,300 of
    the 7,300 in the units outside the generated ISC, each decided by
    comparing the code both ways (2026-12-19).  Whole chains of
    comparisons: 593 operators in the images, 5,067 of ours before.
    dpc's `--program-forms', which jumps for a plain `and' of
    comparisons, is not Rev 8.89's rule.  `and then' binds looser than
    `or', `or else' looser still: `(a and then b) or c' needs its
    parentheses.
205. **A byte boolean read as such.**  A label's booleans (+74..+77)
    are tested `tst.b; bmi/bpl' (cg_addr's address 0x0F21A4, celpkg's
    getlabcell 0x0B64EC), moved as a function's result (`move.b
    (74,A2),D0', opt_main's assert_is_abnormal_label 0x0DB7A0), negated
    with `not.b' (assert_is_unsafe_abnormal_label 0x0DB80A) and set
    with `st' (cg_top's codegen 0x0FEC8A): a `boolean' field, not a
    byte compared with 0 or 128.
206. **An enumeration `in' a longword set: the element checked
    against 31.**  commit_top_$convert_aops_to__aop_to_mem tests an
    assignment's operator (il_$aop_t, 38 values) in sets of 0..31 as
    `moveq #31,D0; cmp.w D2,D0; bcs; move.l #0xC41,D1; btst D2,D1'
    (cc.m68k 0x076022, 0x076032, 0x0760A8): the check an integer
    element does not get, so the operator was held as the enumeration
    (dpc: `cmpi.w #0x1f; bhi'; docs/dpc-gaps.md 48).  A 12-value
    enumeration (il_$vat_t) in a set of a word has no check (`move.w
    (72,A2),D0; move.w #0xD9A,D1; btst D0,D1', opt_main's
    assert_defined_on_entry 0x0DEB42).  An enumeration stored into a
    packed field of 5 bits is not masked (c_stmt_sem's add_ldfn `move.b
    il_c6+1,D1; add.b D1,D1; or.b', 0x05C230: il_c6 an
    il_$label_class_t), where a 0..31 integer is (`andi.b #0x3E').
207. **A constant narrowed through the frame.**  Where an integral
    conversion of a constant is folded, the longword is stored as a byte
    or a word in a 4-byte local and read back, one local signed and one
    unsigned: `move.b (-197,A6),(-180,A6); move.b (-180,A6),D0; ext.w
    D0; ext.l D0', unsigned `clr.l D0; move.b (-184,A6),D0'.  Four
    places: add_node's add_tn twice (cc.m68k 0x0A2958, 0x0A456E), kfold
    (0x0AF138, -504 and -508), opt_reachdef's evalforeffect (0x0E3A8C,
    -48 and -44; from a register, `move.b D3,(-48,A6); ext.w D3').  The
    source is a record with the byte and the word as variants, not a
    mask or a pair of shifts, which the image has where they are written
    (kfold's dfetch, 0x0ACECA).
208. **A word field widened with `clr.l' is unsigned.**  `clr.l D0;
    move.w (16,A0),D0' reads a 0..65535 field, `move.w; ext.l' an
    integer one; compared, the branch says the same (`bls', `bhi'
    against `ble', `bgt'), and so does the format word of a `write'
    (16#0A68 against 16#0A60, item 170).  Decide a field by what the
    images do with it, not by whether one declaration alone brings the
    code nearer: an identifier's length (+16) is widened unsigned in all
    15 places seen, but changing it alone scores worse while the locals
    and parameters it goes to are still integer.
209. **0..32767 against 0..65535: look at what it meets.**  Both are
    widened with `clr.l' and compared unsigned with an unsigned word, so
    neither says which.  An integer does: a 0..32767 field is compared
    with it as a word, signed (an identifier's length, strings' idntk
    0x098A0C `cmp.w (16,A2),D2; bne'; a string's, token's strtk 0x099132
    `cmp.w (16,A2),D2; blt'; a set's, setcontk 0x099270), a 0..65535 one
    in a longword, each side widened its own way (`clr.l D1; ext.l D0;
    move.w,D1; cmp.l D1,D0', 0x0D706C, 0x0C0864).  A `for' guard
    (`subq.w #1; bmi') is no evidence: it follows the index variable.
    Both divide without a bias: (set length + 1) div 2 is `clr.l; move.w;
    addq.l #1; lsr.l #1' (is_all_zeroes, cc.a88k 0x210B52).
    Not settled this way, the fields never meeting an integer: an
    enumeration's and a record's counts (pds.pvt.pas, given as 0..32767)
    and a signature's (0..65535).
210. **The guard of a `for' names its index's type.**  `tst.w; beq', then
    the count less one, is a 0..65535 index (120 loops in the two
    images); `subq.w #1; bmi' an integer one (263); `subq.w #1; bcs' is
    not there.  With the index's widening (`clr.l; move.w' against
    `ext.l') it decides a loop variable.  63 locals were changed so, each
    in a routine whose widenings and guards came nearer the image's
    counts; 32 more that only scored better were left.
211. **A pop and the next call's pad are one instruction.**  When a call
    of 8 or 12 bytes of arguments is followed by `subq.l #2,SP' (item
    8's pad), the pop takes two bytes less and the pad is gone:
    `addq.l #6,SP', `lea (10,SP),SP' (lst_$prtlit, cc.a88k 0x24F97C).
    A small folded pop is `addq.l', a plain one `addq.w'.  They stay
    apart when the pad is a branch's target; with nothing between, the
    two images have 5424 folded and three apart (0x04BACC, 0x0BDEC4 in
    cc.m68k, 0x04BD4C in cc.a88k).  The rule behind items 51, 130 and
    180; domain-pascal-djlu.
212. **A condition with one arm.**  Where two tests branch to the same
    arm the source joins them (`and then', `or else'); an arm written
    twice is there twice, unless it ends with a call (gap 61).  Both
    are common: assert_is_entry_block_entry (0x0DB72A) has one `false'
    for two tests, il_node_has_float_value and sym_$has_displacement
    keep theirs apart.  This holds for arms of ONE instruction; longer
    ones Rev 8.89 merges itself (item 215).
    Three sources test the same thing again after `or else': `(p = nil)
    or else ((p <> nil) and then ...)' has the second `cmpa.w #0' in
    int_const_in_fp_reg (cc.a88k 0x25BA72), def_blk_skeleton (cc.m68k
    0x04858A) and il_utl_$classify_variable (cc.m68k 0x07DB20).
213. **A condition kept as a value.**  `st D2' before the first test,
    every test that holds jumping to the end, `clr.b D2' last, is one
    boolean expression assigned (final_$reg_is_killed, cc.m68k
    0x1095DC, the `st' inside the first call's arguments;
    final_$fp_reg_is_killed 0x1096FE), not a chain of `if's with an arm
    each.
214. **A result set before the tests.**  tr_utils's boolean functions
    clear the result once at the top (`clrb D2' after the frame) and
    each test that fails jumps to the one end (`moveb D2,D0'):
    `f := false;' first, then a bare `return' (nine of them, among
    them tr_utils_$try_twiddling_disp, cc.a88k 0x27E506).
    opt_inline's call_status (cc.m68k 0x093276) sets each status ahead
    of the tests it answers: 27, 43, 40, 35, 39, 40, 63.
    find_complex_driving_ltss (0x27D9DC) and bv_$find_next_val
    (0x225190) have the failing value at the end, behind a label.
    Elsewhere `f := false; return' at each test stands: most of the 38
    other functions tried so came out further from the image.
    The other way round is as common: `clrb D0; bra end' at every test
    and nothing set at the top is `begin f := false; return; end' each
    time (can_make_into_rmw_and_combine_lts, cc.a88k 0x27704E;
    il_utils_$trees_equivalent, cc.m68k 0x07E578, a `moveq #4' for each
    kind).  Where the constant stands, at the top or at the tests,
    decides it.  Not tried yet: functions that set it at the top and
    whose last statement does not set the result.
215. **An arm of two or more instructions may be merged by the compiler.**
    Tails without a call or a push that reach the same join: the two
    images keep 2744 of one instruction repeated and 53 of two or more.
    The sign is `bne next; bra T', the arm gone and its branch left
    (usewalk, cc.m68k 0x0E732A to 0x0E7382, six times `found := true');
    a `goto' gives the plain `beq T'.  So such an arm stays written out
    in the source, and only one-instruction arms say how the source
    joins its tests.  A conditional branch to the join counts as one:
    two arms `beq T; st D0' are merged and a lone `st D0' beside them is
    not (unaligned, cc.m68k 0x0F9CBC, 0x0F9CC2).  Not a fixed rule: a last arm falling into the join
    is often kept (build_call_graph_walk_il 0x0B0FA6, 0x0B0FC6), and so
    are tails with a call inside (body_opr 0x04B8F0, 0x04B9B4).
    domain-pascal-acbl.
216. **The arms of a `case' lie in the order the source has them.**  The
    jump table, or the chain of `cmpi.w; beq', says which label goes to
    which arm, and the arms' addresses their order.  Labels with the
    same code in arms of their own were written so: rlen_code_from_type_node
    (cc.a88k 0x214CCC) has one for each of 22 kinds, get_name_p
    (cc.m68k 0x06CD08) sixteen `moveal (32,A2),A0; bra'.  706 cases of
    the two images compared with ours: 550 were the same, 58 others
    joined what the image splits, 91 differed only in order; 54 changed.
    Not where the compiler merged the arms (item 215): the survivor's
    address is not the place of the others (exitwalk, cc.m68k 0x0EA292).

217. **The form of an index gives the declared range of its variable.**
    When the highest value times the element's size fits in 32767, the
    scaling is `lsl.w' (`mulu.w') and the index register a word,
    `(0,A0,D0.w)'; an `integer' is sign-extended and scaled as a long
    (`ext.l; lsl.l', `.l'), an unsigned word zero-extended (`clr.l;
    move.w; lsl.l', `.l').  (Found by domain-pascal.)  An index read
    through a pointer or from an enclosing frame goes by the array's
    bounds instead.  So push_lbl (cc.m68k 0x05C86E) says that its stack's
    top is a small range, 0..40 by lbl_stack.  First batch, the range
    taken from the array's bounds: the tops of the expression, operator,
    label, include-file and fp stacks, be_com's opcode parameters
    (opc$w_t), htm's table indexes, bv's word numbers and opt_reachdef's
    variable numbers.  bv_$find_next (cc.a88k 0x22519C) indexes lr_map
    by an unsigned word, a live range's number, not a word number.
    Second batch, 56 integer locals tried one at a time with the bounds
    of the array they index: kept where the routine came nearer and its
    word indexes did not move away from the image's, widened where the
    routine itself sets more (31 for no register, 7 for no exception).
    The bit vectors (bv_t, rv_set_t) are 0..1023 by the word indexes
    through their pointers.

218. **A loop that does not test before its first pass is a `repeat'.**
    bv's loops over a vector's words run the body and then `addq.w #1;
    clr.l; move.w; cmp.l; bls' back, with no test before the first pass
    and no `dbf' (cc.a88k 0x224EAC; 22 such loops, none outside bv).
    The loop of bv_$propagate_lifetimes that goes on from the next word
    jumps to its test first (0x225ABA), as a `while' does, so the others
    are not `for' loops whose first test was dropped.  Written as
    `repeat ... i := i + 1; until i > last' and `while'; 14 routines came
    nearer, none further.  With no bits at all such a loop still does
    one word.

219. **A nibble or a bit of a node is read as a packed field.**  `move.w
    #240,D0; and.b (11,A1),D0; lsr.w #4' reads a four-bit field
    (get_variable_rep, cc.m68k 0x0A9D0C), `btst #6,(10,A1)' a boolean
    (0x0A9D1C), and `andi.b #$0F; or.b' stores one.  `(ord(x) & 16#F0)
    div 16' gives a signed division instead, and `(ord(x) & 64) <> 0' a
    byte loaded before its `btst'.  il_$node_t has two more views of the
    node's words for this, four nibbles (xn) and sixteen bits (xb); our
    names, for fields whose own names are not known.  Some 270 reads and
    stores in 35 units changed; 80 routines nearer, 6 further (the
    largest -.015).
220. **A boolean function sets its result where it returns.**  Each
    failing test of utils_$instr_is_ref_to_memory_home (cc.a88k 0x28768A,
    0x2876BC, 0x28770C, 0x28771E) has `clr.b D0; bra' of its own: the
    source says `f := false; return' each time, not once before the
    first test.  So too consider_all_defs, look_for_path,
    every_interval_block_exits, instr_ok_as_trapcc_driver and
    instr_can_be_moved_along_all_edges, which had one assignment before
    the tests or a `goto' to one after them.
221. **How a flag is tested tells what it is declared as.**  `btst #6,
    (30,A0)' in memory is a boolean of a packed record (a descriptor's
    signed, cc.m68k 0x0FF21C).  `move.w (16,A0),D3; btst #10,D3' loads
    the word first: membership in a set (a variable's flags, 0x0C4624;
    the attributes and tree flags of a node, +4, +34).  For an element
    in the low byte of a word set the test is in memory too (`btst #3,
    (17,A2)', 0x0C46BC), so a word is read by all its tests, not by one.
    `bset #0,(16,A2)' and `or.w D0,(16,A0)' store either.  So
    cg_desc_t's flags are the packed record add_node has, g_opt_var_t's
    a set, and the node has a view in longword sets (xs).  In cc.a88k
    `moveq #7,D0; and.b (19,A2),D0' (0x280BBC) is a three-bit field:
    instr_attr_t ends in sets_cc, fp_ccs and log2_size, not in a word.
    71 routines nearer, 3 further (the largest -.006).

    Splitting a field of an initialized record moves the values after
    it: the tables give them by position, and dpc accepts a row that is
    too short.  Only the data check (tools/cc_datacheck.py) shows it.
222. **An operand's restrictions are a one-byte set.**  Byte +1 of an
    operand is tested, set and cleared by single bits in memory
    (`bclr #3,(1,A0)', cc.a88k 0x22A660) and by masks of several (`andi.w
    #12'), and it is added to and intersected with the live range's word
    set of the same elements (gap 64): rrp$opnd_set_t, the low eight of
    rrp$t.  Same-size uses give the same code either way, so only the
    types changed, at some 270 places.
223. **A packed field may lie across two words.**  `and.l #$FFFF00;
    lsr.l #8' of the longword at +42 (cc.m68k 0x0AD10E and some twenty
    more) reads a statement's number from a packed record of a byte, a
    word and a byte, and `andi.l #~$FFFF00,(42,A0)' clears it (0x05BF86):
    il_$stmt_no_t.  The number is unsigned: `cmp.w' against it, and
    `clr.l D3; move.w D1,D3' where it indexes (0x0AD12C).
224. **Where the images push the low word of a longword sum, the source
    has a longword variable for it** (gap 63): the size of an
    instruction worked out before mrh_$alloc (cc.a88k 0x243C82, 0x25C282,
    0x285FC0), and psect_rec_dump's padding (cc.m68k 0x07C038).
225. **A word cell is one of three kinds, and its uses tell which.**
    Signed (integer): `ext.l', `blt/bgt' against a constant, `bmi' after
    the count.  A small range within 0..32767: zero-extended (`clr.l;
    move.w') and compared with constants unsigned (`bcs/bhi'), but
    compared with a signed word as a word, and indexing as a word
    (`add.w D0,D0; ...(0,A0,D0.w)') where its bound lets the offset fit.
    Full unsigned (0..65535): zero-extended too, but compared with a
    signed word as longwords, and a longword sum of it compared `bhi/bls';
    an `in' test checks it against 31 first, as it does any range beyond
    31.  Examples: the register classes (cg_class_t, a descriptor's rlen
    and w6, the class size table's elements) are small ranges (chk_assign,
    inquire, the shift analysis of delay); a descriptor's w8, a bit width
    or a condition, is full unsigned (unpack_proc 0x101246) but for the
    bit test's condition, negated for the sense, which is signed
    (bit_test_proc 0x100C3E, add_tn 0x0A2BE0): two readings of one field.
    il_124, il_126 and the operand and statement counts are full unsigned
    (il_126 is compared with 65000, 0x0DFCBE).
226. **A loop's entry test follows its index's type**, not its limit's:
    `subq.w #1; bmi' for an integer index, `tst.w; beq' (or `bcs' from a
    computed start) for a full unsigned one (resetserial 0x0E56DA,
    against runbackend's 0x085B66 on the same counter).
227. **A set may be a packed field.**  `move.l (374,A0),D0; lsr.l #8,D0;
    lsr.l #3,D0; andi.l #258,D0; cmpi.l #258,D0' (cc.m68k 0x0FD07C) is a
    set of 21 elements at the top of a longword, compared with two of
    them; `btst D1,D2' after the same shifts tests an element by its
    number (cg_call_$att_in_any_entry 0x0F6A02); a constant stored into it
    is `andi.l #2047; or.l D0' (0x092F3C).  The routine attributes of a
    block and, at +77, those of a routine type are one type,
    il_$att_set_t, which get_atts (0x0F69AC) returns from either.  Tests
    of single attributes are elsewhere `btst' of the byte: the block has
    booleans there (il_$blk_atts_t), the same bits.
228. **`bset #n' and `bclr #n' of a word's low byte in memory update a
    set**; an integer's `! 2' is `ori.w #2', `& ~2' is `andi.w #-3', and
    its test loads the word first.  So an operand's memory attributes
    (f5 of codegen_$uads_t: `bset #0,(9,A3)' 0x0F0096, `btst #2,(9,A2)'
    0x0B6B16) are a set, though `ori.w #5' (0x0F2258) would serve either.
229. **A word stored into a byte field needs no mask**: `move.b
    (57,A2),(2,A0)' (cc.a88k 0x24C27E) is the assignment of the word
    itself.  A source mask `& 255' compiles to a `moveq; and.b' the image
    does not have.

230. **A longword cell with a small range.**  The spos region number is
    stored, passed and compared as a longword, and indexes the 36-byte
    regions as one, but the 4-byte captured marks as a word from the
    cell's low half, `move.w (4,A1),D1; lsl.w #2,D1; move.l (0,A5,D1.w)'
    (cc.m68k 0x071CF8).  Its type is `[long] 0..3000': 36 times 3000
    needs a longword, 4 times 3000 does not (217).  So too the counts of
    the be_com lists (com, tr_utils, utils), debug_sym_dmp's relocation
    blocks, coff_syms' name tables, konst's queue and gen_debug's section
    number.

231. **A table indexed through its element.**  ln_end (cc.m68k 0x0BCF2E)
    compares a block's parameter class in place and unsigned, `cmpi.w
    #6,(394,A1); bcc', and indexes a table by it, whose word indexes the
    next: no local variable, and element types that are small ranges.
    opt_inline compares the same words, and a routine type's at +80,
    unsigned with 6 (il_$parm_class_t).

232. **A `write's format word names the item's type.**  After pas_$write's
    kind in bits 3..0, bit 3 is an unsigned item: 16#0A20 an integer,
    16#0A28 a 0..65535 (dump_bit_field, cc.m68k 0x0BD2EA), 16#0A71 and
    16#0A79 the longwords; 0A60 and 0A68 the words with a width.
    16#0F25 and 16#0F65 write an enumeration by name, with the table of
    its names beside the routine: dbcod (0x0BE1F6) writes a code cell's
    kind so, hence codegen_$instyp_t and its 59 names.

233. **A set constant that reaches the type's last value is tested without
    a range check**, a shorter one with it (dpc gap 70), so the sets give
    the type's end: the 237 node kinds bare at 239 and checked at 223 and
    below, the 90 operators bare at 95, the instruction types (0..58)
    bare at 63, the C front end's tokens bare at 111 and checked at 47
    (c_token_t).

234. **A one-byte `packed record' or small range among a record's fields
    takes a word** in dpc unless it is declared `[byte]', and the fields
    after it move: found by compiling the address of every field with a
    `{ +N }' comment (4109 fields; nine records were off: mem's pool,
    at_backend's statement, ra's symbol, rewrite's node and others).
235. **When a `case' is a jump table.**  With n labels over a range R
    (last - first + 1): a table when n >= 4 and R <= 4 * (n - 1), else
    compares in the source's order.  Exact on both images: tables at
    n 4 R 12, n 9 R 32 (deltest, cc.m68k 0x10C7DE), n 32 R 124
    (get_rlen_and_size, cc.a88k 0x0B3F82); compares at n 4 R 13, n 10
    R 37, n 18 R 69.  So a table with one, two or three live entries
    says that the source lists labels with nothing to do, and so does a
    last entry that goes to the default: paramclass 2, 4, 5
    (0x0E23F8), call_status 1, 2 (0x09338E), lst_$procedure_entry 0
    (cc.a88k 0x24F0F8).  The table starts at the first label and ends at
    the last, so a first or last entry that goes to the default is
    always such a label.  Not explained: dense cases left as compares in
    create_use_def_ob, define_constant, add_tn, kfold_$general,
    assign_proc and end_statement.
236. **A signed number taken apart with a mask and a shift.**  `moveq
    #31,D1; and.w D2,D1' with `lsr.l #5' on a longword that is compared
    signed (`cmpi.l #31,D0; bgt', ra_$lrs_already_conflict, cc.a88k
    0x268578) is `n & 31' and `rshft(n, 5)' of an integer32: `mod' and
    `div' would call m$ois$wlw and shift with the sign.  ra, hal and
    dbg_life write their bit numbers so.
237. **A countdown loop on a longword or word with its test at the end**
    (`subq #1; bne') is written as a loop, `repeat ... n := n - 1 until
    n = 0' over a pointer that steps; a `for' gives `subq; bmi; ...;
    dbf'.  All of them, both images: the twelve copies of zero,
    ra_utils's init, rws_alloc_chunk, gspace32, mrh_$alloc and
    mrh_$alloc_fixed, add_node_$new_top_level, copy_set_aggregate,
    mark_stmts, build_work_list, zzzzz_$process_routine's operands.
238. **Copies and fills move two to four longwords a pass.**  n longwords:
    n mod 4 = 0 four at a time, else n mod 3 = 0 three, else two and
    the odd one after the loop (255 = 3 * 85, 59 = 2 * 29 + 1, 32 = 4 *
    8).  Copies stay in line to 8 longwords, fills to 5.  dpc does so
    for copies, not for the blanks of a string (gap 78).
239. **An array element: pointer, `with' or direct reference.**  The three
    are told apart by the array's offset in the record (32 for an
    instruction's operands: `opnds' at 44, elements of 12 from 1).
    - `o := addr(i^.opnds[k])': the offset is in the `lea', `lea
      (32,A0,D0.l),A1', and the fields are at their own offsets,
      `(3,A1)' (ixr_$induction_expression, cc.a88k 0x23E182).
    - `with i^.opnds[k]: o do': `lea (0,A0,D0.l),A2', once, where the
      `with' stands, and the offset is in the fields, `(35,A2)'.
      destroy_instr (0x22B074) forms the addresses of both instructions'
      operands at the head of its loop, before a test of com_level and
      long before their first uses.  `addr(o)' is then `lea (32,A2)'.
    - Direct references, `props^.args[k].size := ...': no address at all,
      the scaled index kept in a register, `(62,A2,D3.l)' each time
      (at_call_conv 0x0B5458); one reference alone also so.
    The offset 0 says `with' only where the direct form was possible: the
    base in a register and the field's offset within -128..127.  A
    larger one (opt_4009c, 22144 into its section) needs the `lea'
    anyway, and over a base loaded from memory it may be a shared
    address (dpc-gaps 94).
    Through a pointer cc.a88k has 934 `lea's with the offset 0 and 130
    with another (an array that starts its record has 0 in any form).
    Some 130 pointers of ours were a `with'.
240. **A one-element set shows its element's type.**  `[x]' is made in a
    register, `clr.l Dn; bset Dx,Dn', where x's type lies within the
    set's, or x is `y & 31' with y unsigned; otherwise the image checks
    the range and sets the bit in the frame (docs/dpc-gaps.md 105).  So
    pds_$add_var_attr's attrib is a 0..15 (its `cmpi.w #4; bls' is
    unsigned as well), hal's build_work_list works on an integer32 copy
    of the block's order, and begin_unwind_scope's index is an integer.
241. **A value parameter stepped itself.**  `movea.l (8,A6),A1; ...;
    movea.l (70,A1),A1' is the parameter walking the list; with a local
    for it the parameter is loaded first and copied.  Of 53 locals of
    ours that only copied a parameter of the same type 28 were not in
    the original (skip_reg_list, cspe, inliner_actual); without the
    others the routines move away from the images or do not show it.
    The zero of twelve units steps its untyped parameter likewise.
    Not where the value is needed again: classes_related steps `a' itself
    but reloads the inner pointer from `b' (`movea.l D3,A2') for each `a',
    so the inner walk has its own local.  And a copy that is the whole of
    an `if' or `else' arm cannot simply go: the next statement takes its
    place (mu_$def_macro, life_$union_reg_pair_operands).
242. **The branch directions show the source's order.**  Rev 8.89 lays the
    arms of an `if' out as they were written, so a compare that matches
    ours but is followed by the opposite branch means that the arms
    stood the other way round (or that our test is the reverse of the
    original's: read both sides).  157 routines had arms to exchange.
    Booleans show their form in the same way:
    - `f := a and then b': `st'; `bra'; `clr'.
    - `if n <> nil then f := X else f := false': the `clr' last;
      `if not A then f := X else f := true': the `st' last.
    - `f := false; if ... then f := true': the `clr' first, the `st'
      last, no `bra'.
    - 82 functions assigned their name directly where ours kept the
      result in a local and copied it at the end.
    - The same statement in both arms of `if A ... else if B ...' was
      one `if A or else B' (7 routines).
243. **Two loop forms.**  Both tests at the bottom, `bra' to the first:
    `while A and then not B do'.  Only A at the bottom and B's branch out
    of the body at its head: `while A do begin if B then exit; ...'.  The
    back end units (be_com) have mostly the first, but not only: choose
    per loop.
244. **Which parameters are held in a register.**  Rev 8.89 decides as our
    own allocator does (domain-pascal docs/register-model.md, part C),
    but for a parameter with one use outside loops, which DOMAIN C would
    leave in its slot:
    - a value parameter that is only pushed as an argument stays there,
      `move.l (12,A6),-(SP)' (cc.a88k: 279 sites, 13 held);
    - one passed by address and passed on is held (161, 6 not);
    - any other use holds it (0x04CEE2 `move.b (16,A6),D2').
    So where the image holds a value parameter that ours only pushes,
    look for another use in the original.
245. **A flag the image does not have was an exit.**  Rev 8.89 takes a
    branch past the `tst' of a boolean only where the branch follows a
    `clr' of it, not after `st'.  So `ok := true; while ok and then ...
    do ... ok := false' leaves `st' and `tst' behind, and a loop without
    them left by `exit', `next', `return' or `goto' (to a statement after
    an inner loop as well: trans_$alpha_motions, jmp_br_setup), or had
    the whole test as one `and then' chain (reorder_dest_reg).  Some
    thirty routines of ours had such flags.
246. **A loop tested at the top only**, the body ending in `bra' back to
    the test, is `while true do begin if A then exit; ... end' (or a
    `goto'); a `while A do' has its test at the bottom
    (next_contained_block, process_display_ptrs, trans_branches).
247. **`for' tests its range once.**  `for i := lo to hi' compares lo and
    hi before the loop by itself; `if lo <= hi then for ...' gives two
    compares.  The images have one at the seven loops where ours had the
    guard, calc_ln (0x0C956E) and loopopt among them.
248. **A set test shows its member's declared type.**  On a set of 256 in
    a variable an integer is checked (`sub.w; bcs; ...; tst.w; btst;
    bls'), a 0..255 is not (docs/dpc-gaps.md 114).  compute_costs
    (0x0C5D4A) has both for one number, v and an integer copy of it, and
    find_paths takes an integer and tests a 0..255.
249. **A shared tail entered at its second instruction was written in
    each arm.**  deltest's two early arms (0x10CA66, 0x10CA7A) each do
    `pea (A2)' and join the loop's last statement after its own `pea':
    the arms have `p := prvlcc(p); next', not a goto to it.  A tail
    entered at its first instruction may be either.
250. **A failure block that later tests branch back to** (loopopt,
    0x0DA5DC) has a label in the first arm and gotos in the others:
    identical arms merge into the last copy, not the first.  A test
    repeated inside its own arm whose failure goes to the outer else
    (assign_elim, 0x0D777C) likewise shows a label there.
251. **A value or an `if' by its last operand.**  `x := a and then b'
    leaves b as a value: `seq D0; bra; clr.b D0', or a flag's `move.b',
    or a function's result and a bare `bra'.  `if a and then b then x :=
    true else x := false' branches on b too: `bne; st D0; bra; clr.b D0'
    (iv_utils_$expression_is_zero, 0x2396C0 in cc.a88k).  With `or else'
    in the value the `st' follows a `bra', the last operand's
    (statement_contained_by_unreachable_basic_block, 0x0E41CC).  One
    `st; bra; clr.b' at a function's end for many tests is one `true;
    return' and one shared `false' (tm_utils_$can_increase_scale_by,
    0x27BB92), not a `false' preset at its head, which would show a
    `clr.b' there.
252. **0 and 1 made of booleans, and no boolean.**  `shi D2; clr.l D7;
    lsr.b #7,D2; move.b D2,D7' is ord of a set test kept as an integer32;
    the two of a register pair then meet in `and.l', `or.l' and `eor.l'
    (`&', `!' and xor: lir_main_$save_and_restore_code, 0x24B6AC to
    0x24BF00), where booleans would be tested by `tst.b' and joined
    before the conversion.
253. **A run of `cmp #a,X; beq' ended by one `bra' is a `case'.**  The
    compares stand in the order of the labels, the arms in the order of
    the source.  Two arms with the same statement stay two arms; a label
    whose compare goes to the end of the case has an empty arm; one
    label is enough for a `case'.  `cmp; beq end; bra set' before an
    assignment is `if ... then return' in front of it, and `seq; seq;
    or' a plain `or' where branches would be `or else'.
254. **Where a boolean function's result is loaded.**  `st' at the head,
    branches to the end and a `clr.b' there: `f := true; if ... then
    return; ...; f := false'.  `clr.b D0; bra' at each failure, not
    merged: `f := false; return' at each.  A branch out of a loop to an
    `st D0' after it: `exit', then `f := true'.
255. **Loops closed by a `bra' back** have their test at the head or in
    the middle: `repeat if not c then exit; ... until false', `repeat x
    := f(..); if x = nil then exit; ... until false'.  A loop entered
    at code that stands before its bottom test is `goto 10; repeat ...;
    10: get; until c'.
256. **Counted loops.**  `dbf' is a `for'.  The others are written out:
      - `subq; tst.l; bgt' entered by a `ble' past it: `while k > 0 do
        begin ...; k := k - 1 end'
      - `subq; bne': `repeat ... k := k - 1 until k = 0'
      - `subq; bpl': `until k < 0', or `while k >= 0'
      - `addq; cmp; bne' and `addq; cmp; ble': `until k = n', `until
        k > n'
      - `bra' to the test, `addq; cmp; blt' or `ble': `while k < n',
        `while k <= n'
    A step before the use is in the source: `k := k - 1; use t[k]'.
257. **`(An)+' is a pointer stepped by the source:** `p^ := x; p :=
    univ_ptr(integer32(p) + 4)'.  `p := addr(p^[1])' gives `lea
    (4,An),An'.  `cmpm.l (A0)+,(A1)+; dbne' compares two records.
258. **A word's widening shows its sign.**  For a comparison or a sum with
    a longword an integer is widened by `move.w; ext.l', an unsigned
    subrange by `clr.l; move.w' (and then `bhi', `bls', `bcc', `bcs'
    when both sides are unsigned).  Two words compared with `bhi' and
    its like are both unsigned subranges (docs/dpc-gaps.md 119).
259. **A `with' statement's pointer is a copy.**  `moveal a0,a1', stores
    through one of the two, the other used afterwards: `with r^ do
    begin f := ...; g := ... end'.  Stores through the variable's own
    register, with no copy: `r^.f := ...'.  Each `with' makes its own
    copy, and takes an address register from the routine's other
    pointers: a parameter in a data register there says nothing about
    its type.  dpc makes the copy with `--with-pointer-slots'.
260. **One `with' for each operand.**  In oli and in
    lir_utils_$create_preference_move an instruction's operands are
    each filled in under their own `with i^.opnds[k] do' (the copy is of
    i, the element's offset folded into the displacements).  Names used
    inside must not be fields of opnd_t (lr, ptr, link, value, rrp ...).
261. **The frame counts the locals.**  Each local of a longword or less, a
    `with' statement's pointer and a function's result keep 4 bytes of
    the frame even when they live in a register.  An image frame
    smaller than ours: a local (or a `with') too many in ours; larger:
    one missing, perhaps one that leaves no trace in the code.
262. **A copy of a parameter in a local.**  Of a value parameter
    (options(val_param)) the images have none: a pointer handed over as
    univ_ptr is converted where it is used (`rec_p_t(rec_p)^.flags';
    lir_$end_call_or_svc, the pds_$add_* routines, sym).  Of a
    parameter by address (`in') the copy is real, its value loaded once
    at the entry: `n := t' in movenode, varcheck, run_backend.
263. **A field read again was not in a local.**  Where the image loads
    `e^.target' again after every call or store through it, the source
    wrote the path each time (cc.a88k: depth_first_search,
    compute_successors, utils_$drop_jbi_input).  A value kept in a data
    register or a slot over a call or a store was a local: `k' in
    sym_$reformat_literal (D2), `src' in fg_utils_$forward_this_block
    (slot -20).  Read what happens between: a local that keeps an old
    value (`first := bb^.first; bb^.first := instr') cannot be written
    out, though the frame and the score say so.
264. **A variable passed by address from its own slot.**  A variable or
    value parameter that lives in a register is stored to its slot
    just before each call that takes it by `var', once in each arm
    (mem_$release, cc.a88k: `move.l A3,(-8,FP); pea (-8,FP)' twice).
    That is the variable itself, not a second local.
265. **A change of locals is judged without the frame offsets.**  Taking
    out any local moves the others' offsets, and the plain score rises
    even when the local was the original's.  Compare with the offsets
    masked, require the image's frame, and read the image as well.
266. **`min' and `max' are built in, and leave their own code.**  The
    first operand copied, compared with the second, the second loaded
    over it, the result stored always: `move.l D3,D2; cmp.l (32,A3),D2;
    ble; move.l (32,A3),D2; move.l D2,(32,A3)' is `low := min(sv, low)'
    (def_enum_list, cc.a88k).  `if low > sv then low := sv' stores in
    one arm only.  The branches are `ble' and `bge' signed, `bls' and
    `bhi' unsigned: the unsigned `max' takes the second operand when
    both are equal, so `if a <= b then a := b' in a reading is
    `a := max(a, b)'.  Operands of different types are widened first;
    the images' comparison of two words means both were unsigned words.
    Not every clamp is one: `n := len; if n > 513 then n := 513' stands
    in write_ln, `min(len, 513)' in iosub_$write.
267. **`min(-r, r)' for `abs(r)'.**  simple_test of oli has `neg.l D6;
    cmp.l D3,D6; ble; move.l D3,D6', the smaller of r and -r, compared
    with a maximum by `>': never true for a positive one.  An original
    slip (`max' meant), kept.  `abs' is `tst; bpl; neg' (195).

268. **A function's result assigned directly.**  A local that is only
    written and, as the last statement, copied to the function's name is
    not in the images: their frames have a longword less, the result's
    own.  The result stays in a register over calls and loops like a
    local (obj_alloc, cc.a88k 0xA9E5A: the call's value also stored at
    (-4,A6), never read).  life_$equivalence_class_parent 0.550 to 0.976
    (no local at all: the parameter moves up the chain),
    next_contained_block 0.505 to 0.824, ra_$calc_canonical_desc_bit
    0.568 to 0.811.  Functions whose local is read as well (sum_sect_buffers's
    total, ra_$close_live_range_preferences's
    last) have the same missing longword; how they were written is open,
    a function's name cannot be read.

269. **A printed line is a record.**  prtsub_$line_t is a length word,
    0..32767, and 256 characters (258 bytes), not a varying [256] of char
    (262): the frames of list_tree's print_integer, print_hex and
    print_object_ptr and c_lex_pp's put_es_line.

270. **The order of the declarations shows in the frame.**  A `for' index
    declared before a pointer costs dpc a longword more than one declared
    after it, when the loop is counted (dbf): strtk, print_con and others
    have the image's frame with the index last.  spill_something has it
    with its declarations reversed (0.970 to 0.994).  So a frame 4 bytes
    too large need not mean an extra local.  The order is accepted
    only where the code with its frame offsets comes nearer as well;
    where an offset is known from the image, that decides (fix_array_decl
    0.736 to 0.923, cat_time_info 0.469 to 0.566, both in the reverse of
    the order first written).

271. **A value parameter reused as the working variable.**  Where a frame
    has no room for an accumulator that is also read (268's open case),
    a val_param parameter of the same type may be it: the first value is
    computed from the parameter and goes where it is kept.
    iv_utils_$elaborate_expression is `e := elaborate_expression(e,
    ...)', all its tests on e, the result e (0.934 to identical);
    isc_$get_home_solution maps sym in place (0.947 to 0.992);
    bv_$enlarge_complex_id_to_lr_map is `n := n + 1' (0.732 to 0.811).
    A record result can be filled field by field through the function's
    name, `make_type_ref.tag := ...', with no local record (make_type_ref
    0.938 to 0.964).

272. **Records of 8 bytes or more at multiples of 8 decide the order.**
    An object of 8 bytes or more lies at a multiple of 8 from A6, below
    the reserved longword of an internal or nested routine.  Two 34-byte
    records 40 bytes apart are therefore not 40-byte records.  A pointer
    declared before the first record pushes it 8 bytes down, one declared
    last only takes its own longword: setup_profiling's v is last (0.754
    to 0.902), and do_monstartup has its sibling's order and its v, the
    result of def_varn assigned and not read (0.694 to 0.895).
    Two words, or a byte and the function's boolean result, declared next
    to each other share a longword (process_eval_node 0.783 to 0.801,
    tr_utils_$attempt_autoincrement 0.847 to 0.932).

273. **What a slot holds can show it is a temporary.**  ppio_$get_line
    has the same slots (-20, -24) for a length in one lib_$data_move call
    and for an address in the other, and dump_related_vectors keeps its
    loop count and a line's length in one slot: these are the compiler's
    temporaries for expressions passed to `in' parameters, not locals.
    Passed directly, `integer32(line1.length)', `addr(lex_text.body)',
    they give the image's frames (ppio_$get_line 0.513 to 0.563,
    open_include 0.542 to 0.600, dump_related_vectors 0.640 to 0.761).
    Where the image shows two 4-byte halves where an 8-byte record could
    not lie (htm_$hash_quad's at -12, not a multiple of 8), they are two
    variables: two crc_t's, l and h (htm_$hash_quad 0.301 to 0.386,
    htm_$hash_running_quad_multiple 0.184 to 0.400).

274. **A frame a longword larger than ours, unused, can be a local the
    optimizer kept in a register.**  create_solution_for_ip_reg's frame
    is 8 with the result at -4 and nothing at -8; bvs_$set's is 4 with
    nothing in it.  An index used twice in one statement, `bit div 32',
    held in a local set just before it gives the frame and changes the
    code (bvs_$set 0.511 to 0.682, bvs_$clear 0.489 to 0.696, bset and
    bclr).  A function that only assigns its name can hold the result in
    a local and assign the name once at the end.
    How far the evidence goes: 86 routines are written so.  In 22 the
    instructions changed.  In 64 only the frame did, and their higher
    scores (def_su 0.738 to 1.000) are the `link' and the offsets.
    There the extra longword is evidence of some local, since other
    functions of the same units agree without one, but not of this one.
    Where the image names a slot it can confirm the longword:
    mem_$alloc stores its result at -8 just before the return,
    zzzzz_$preallocate_case_table has size at -8 and
    iv_utils_$locate_definition no at -16, each one longword below
    where they would lie without it.  pds_$make_alias_rec has size at
    -10, right after the first longword, but that longword is not its
    result: it is a copy of a parameter (276).
    A call's result stored in a slot the routine never names again and
    then passed on from its register, `bsr; addq.w #4,sp; move.l
    a0,(-12,a6); ...; pea (a0)', is a local too: `i := f(x); g(i)'.
    `g(f(x))' stores nothing (cc.a88k 496 calls against 55).
    utils_$remove_reader_from_lts 0.885 to 0.941,
    utils_$excise_lts_cleanly, recurrence_test (`d div a'),
    trans_$omega_motions, life_$process_routine: each has the image's
    slots with it.
    A routine nested in an internal one has a longword more for another
    reason (dpc-gaps.md 125), and so has one that keeps a set across a
    call (126): no local is to be added for them.
275. **A plain `or' or `and' joins two results in a register; the
    short-circuit forms branch.**  `seq d1; ...; seq d2; or.b d2,d1' is
    a plain operator, and so is a call's result joined to a frame byte
    or a flag in memory (`not.b d0; and.b (3498,a5),d0').  A branch
    between the two tests is `or else' or `and then'.  One condition can
    mix them: array_dim_init has a plain `or' whose second half is an
    `and then' (`bne; cmpa; seq d1; bra; clr.b d1; or.b d1,d7').  The
    constant may be loaded first (`moveq #109,d3; cmp.w d3,d1; seq d3;
    or.b d3,d2'), so a `moveq' ahead does not make it a mask.  The
    score does not decide: setflag scored 0.571 with the wrong form and
    0.528 with the right one.  test_operands and cannot_move became
    identical with the plain forms.
276. **A parameter the routine changes can be a copy in a local.**  Our
    assigning to a value parameter gives the same instructions with a
    frame a longword shorter for each one.  With `s := src_loc_p; if s
    = nil then s := pds_$make_src_loc(0, 0)' twelve pds_$make_..._rec
    are identical; has_ecb, mu_$free_tle_list and
    assert_is_dominated_by_some_entrypoint likewise.
    The frame alone does not show it.  Of 187 routines that assign to
    their own parameter 143 have the image's frame as they are, so the
    image assigns to the parameter there too.  Of 35 others tried, 10
    were kept: nine then have the image's frame and score higher, and
    life_$distribute_ltss_to_new_lrs is still 4 short (0.611 to 0.727,
    the registers follow the copy).  gcd's frame also fits with copies,
    but its code gets worse (0.900 to 0.721): it changes the parameters
    themselves.  tab_to_column's longword is a temporary for the
    widened line length (`move.l d1,(-12,a6); sub.l (-12,a6),d1').
    One pointer of ours can also be two in the image, one walking in a
    register and one in the frame because its address is passed:
    add_or_update, copy_const, process_labels.
