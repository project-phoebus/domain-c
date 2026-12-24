# dpc gaps met translating the DOMAIN C 6.9 compiler

Constructs the language reference allows and the image needs that dpc
refuses.  The Pascal keeps the construct; `tools/cc_check.sh` compiles a
scratch copy with the rewrite listed in `tools/cc_gap_rewrites.txt`, so
that the unit's other routines are still compared.  Report these to the
domain-pascal project (and to `../source/docs/pascal-translation-notes.md`
when this tree is merged).

The gaps still open are tracked in beads (`bd list -l dpc-gap`), one
issue per gap; this file keeps the evidence and the fix history.

## Status (dpc fixes)

- **Gaps 2, 8, 12, 24: fixed in domain-pascal eaddf6c; their remaining
  variants (`in' on a set expression of more than a longword, any
  calling right operand of plain `and'/`or', two pointer functions'
  results compared) in 72d3ee3 (2026-11-11).**
- **Gap 3 (short-form `new'/`dispose') and gap 15 (a parameter assigned
  to a pointer result): fixed in fad3e37.**  The long form of `new'
  with tag constants is still refused.
- **Gaps 9 (nested `forward'), 11 (`nil' as a pointer function's
  result) and 23 (`in' on a one-word constant set with a char, byte or
  4-byte element; a boolean element is still refused): fixed in
  6aabd92 and 1240eb7.**  Their 18 rules removed.
- **Gaps 13 (packed boolean arrays: tests up to 65536 elements,
  constant indices, values under and/or) and 21 (routine parameters):
  fixed in 307a0fb and 78f475b.**  An integer32 variable as a packed
  boolean index: a228d3c.  Still refused: nested or internal routines
  passed as routine parameters (reg_color_68k, debug_sym_dmp; the
  image builds an 18-byte trampoline in the parent's frame, sent to
  domain-pascal), whose rules are marked "[still needed with dpc
  78f475b]".
- **Gaps 17 (string constant to a varying string), 18 (string constant
  to a varying parameter), 22 (`ord' of a boolean), 33 (a function
  returning a 4-byte array) and 34 (string constants to short char
  arrays): fixed in 3e7b09c and ca0dd28.**  Their rules removed, but
  for cg_call's gap 22 rule: without it the routine meets gap 28.
- **Gap 30 (`in' on a set held in a register, as a value or under
  `and'): fixed in 8cd3f59.**  Its rules (reg_save, com, dbg_life)
  removed.
- **Gap 35 (the internal error): fixed in c83ade9** (a plain bug fix:
  a call inside another unit's array index cleared the held array
  bases).  sched_utils' temporary removed.
- **Gap 36 (a pointer result of a call through a routine pointer or
  parameter): fixed in 3bad22b.**  Its rule removed (lir_utils still
  needs gap 21's stand-in for the nested new_db_lts).
- Gap 37 is a version difference, not a dpc bug: dpc's one word per
  byte module variable is the SR10.2 kernel compiler's rule (verified
  against the kernel image; domain-pascal docs/codegen-patterns.md,
  "Byte-sized module variables"), while Rev 8.89 packs them one per
  byte.  A Rev 8.89 layout mode in dpc is an owner's decision
  (docs/questions.md 224); until then the cells after such booleans
  sit at other offsets than the image's.
- **Gaps 38 (a set constructor with a run-time range) and 39 (`odd' of
  a byte value): fixed in 1c64d15.**  Their ra rules removed.  Gap 40's
  form (link.w, then suba.l for the big local, the saves below it, the
  array reached through a base pointer kept in a frame slot) was sent
  to domain-pascal from the image.
- **Gaps 40 (a local beyond link.w: link.w, suba.l, the saves below,
  a base pointer in a frame slot), 5 (an offset beyond 16 bits through
  a pointer) and 41 (a string constant passed by address to a packed
  array of char): fixed in d6d6a24 and 608fb88**; the last gap 5 case
  (a loop's array stepped by a pointer whose displacement exceeds 16
  bits, c_macro_utl) in d6cccc1.  All their rules removed.
- **The 96-bit set variants of gaps 29 and 38 (sched: a longword `in'
  a `set of 0..95', and `regs := regs + [n]'): fixed in 2a75806.**
  Their rules removed.  Gap 42 (a positional initializer for a variant
  record) is with the domain-pascal owner: the reference shows a
  variant's fields initialized only by name (3.10.4); rewrite.pas's
  second view type stays.
- **Gaps 44 (short strings blank-padded in initializers; now dpc's
  rule) and 45 (a `for' loop from a negative start): fixed in 5534be4**,
  with gap 43 (an initialized varying string).  The rules removed and
  the gap 44 data cases (cargs, prfpkg, list_tree's line) now match; ass's
  program_name, which differed (the image ends the text with one NUL,
  the rest unset), matches since dpc 6d33696.
- **Gaps 25 and 28 (virtual register numbers, the spiller's limit):
  fixed in a5890fd** (16-bit register numbers).  78 rules removed;
  kept only for cg_tree (its region holds real arithmetic, gap 7) and
  lir_utils / ra_utils (nested routines as arguments, the trampoline,
  on hold).
- **Gaps 7 (real arithmetic, by Apollo's fpp_$ interpreter protocol), 6
  (a real passed by address through a temporary) and 19 (a single
  function's result in D0; a double result still refused): fixed in
  ece74d5.**  99 rules removed (cg_tree's gap 25 ones with them).
- **Gap 4 (write and writeln to the standard output): fixed in
  498d8b1.**  45 rules removed; kept for isc_debug (a routine over
  32 KB once its writes stay, gap 46).  isc_main's (its read and readln)
  removed with dpc 161d429 (read and readln, PAS_$READ code 0xA31).
  isc_pattern_matcher and isc_pass_1_04, _09, _10 kept theirs a while
  because their data check differed with the writes compiled.  The
  cause was the checker's: a module whose trace strings lie past a
  16-bit pc-relative reach of their use (dpc pools a string once, after
  its first user: pass-1 04, 09 and 10 share `Infinite cycle prevented
  ...' over more than 32 KB) gets dpc's header cells (a far
  constant's address, `.long .LcN', read below A5), which dpc puts at
  the start of its .moddata, before .Ldata, and the code loads A5 as
  `lea (.Ldata).l,%a5' (the section plus 4, or 0x28 for the pattern
  matcher's ten).  tools/cc_datacheck.py took the section's +0 as A5.
  It now takes the header's size from that relocation and compares
  from .Ldata on, the header left out (the image's cell at -4 is the
  loader's pas_$output address; the image keeps each routine's strings
  right after it, `pea (d16,pc)', e.g. cc.a88k 0x10A0BE).  The other pass-1 modules have no far constant, so no
  header.
- **Gaps 8 (c_expr_sem's `in' on constant sets), 10 (ordering arrays
  of char), 14 (non-local `goto'), 25 (lir_utils' and ra_utils' last
  rules), 29 (a word `in' a 32-byte set) and 31 (an 8-byte set
  expression compared with `[]'): compile with dpc ef89745**
  (2026-12-13; the likely fixes are 9623238 for 10, c97f681 and 621700c
  for 14, f13c14a for 31).  Their 15 rules removed; the gate, with the
  data check, is clean on the eight units without them.
- **Gaps 27 (a set constant passed to an `in' parameter) and 42 (a
  positional initializer for a variant record): compile with dpc
  cf33d0c** (2026-12-17; 27 by 010bf19, 42 seemingly by 07c9faa).  Gap
  27's rule removed.  rewrite.pas's step table is the variant record
  again (rw_seq_t; rw_steps_t gone): dpc's output is the same, byte for
  byte.
- **Gap 4: its last rules gone.**  objio's `writeln' compiles; what
  stops isc_debug with its writes is its length (gap 46), and its rule
  is named for that now.
- Gap 26: `substr' itself compiles now; what dpc cf33d0c still refuses
  is the comparison of a varying string with a string constant
  ("operands of the comparison are not compatible"), also without
  `substr': `b := a = 'CommandCIR'' with a `varying [120] of char'.
- **Gap 1 (a whole varying string assigned to another): fixed in
  228eaae** (2026-12-17).  Its two rules removed (diag, c_main); both
  copies have the image's form (cc.m68k 0x06843E and 0x05AAA0: the
  length, `addq.w #2; lsr.w #2', then `move.l (A0)+,(A1)+; dbf').
- **Gap 20 (a set expression passed to an `in' parameter): fixed in
  58bf8b8 for call statements** (2026-12-17), all the sites c_expr_syn
  and c_syntax have; inside an expression's call it is still refused.
  Its three rules removed.  The set is the image's, the form is not:
  dpc copies the variable and sets each constant member with `bset',
  the image ors the constant's longwords (cc.m68k 0x050974).
- **Gap 26 (a varying string, `substr' of one included, compared with a
  string constant): fixed in b440da4** (2026-12-17), by a call of
  pas_$str_compare as the image has it.  Its two rules removed (outbin,
  final).
- **Gap 16 (`ptoc' and `ctop'): fixed in 4b56f3c** (2026-12-18).  Its
  rule removed; c_main's three calls are the image's.
- **Gap 32 (an initialized overlay section named as its variable):
  fixed in c80e771** (2026-12-18), one symbol for both.  Its four rules
  removed (backend.ins.pas, lir.pvt.pas, isc.pvt.pas,
  isc_types.ins.pas); no insert needs a rewrite now.  The data check
  finds each section under its own name.
- Open after that: 28 (ra_utils, refused by cf33d0c), and on the
  owner's hold 21 (nested routines) and 46.
- Gap 28 is gap 25 in another form (domain-pascal's diagnosis): the
  spiller finds values to spill but runs out of virtual register
  numbers (240 per class) adding the reloads, and the colouring's
  message is reported.  Widening the numbering, with the
  domain-pascal owner as part of 25, would cover both.
- Gap 32 is queued in domain-pascal; `while true do' is refused on
  purpose (the image cannot tell it from `repeat ... until false'):
  write such loops with a label.
- All compile best effort (a warning; `--strict' still refuses).  Their
  rewrites are gone from tools/cc_gap_rewrites.txt (516 rules removed in all);
  the full gate is clean without them.
- Gaps 4 (write/writeln) and 7 (real arithmetic) are not being worked
  on in dpc for now (the domain-pascal owner's choice).
- **Gaps 71, 73, 75, 77, 79, 82, 83, 88 to 93, 95, 99, 100 and 102:
  fixed in d276578** (2026-12-19, our pin; stable follows), each checked
  with its test here.  Over our 225 compilations 2391 routines come
  nearer the images and 542 move away.  What stays:
  - 72: (a) is fixed, (c) is not (agg_assign_proc still calls
    M$MIS$LLL).
  - 96: the chains are made; the two differences are in its entry.
  - 98: scaled indices are stepped; which loops the images leave
    unreduced is open.
  - 102: c_lex_pp's 16384 bytes at +11092 stay unexplained.

1. **Assignment of a whole varying string longer than dpc copies.**
   `line_prefix := prefix` of two `varying [200] of char` module variables
   (diag.pas `about_to_write_to_line`, 0x068438: the image copies
   `(length + 2) / 4 + 1` longwords with `move.l (A0)+,(A1)+; dbf`).
   dpc: "a 206-byte value is not supported yet" (diag.pas:76).
   Reproducer:

       module g1;
       var a, b: varying [200] of char;
       procedure p;
       begin
         a := b;
       end;

2. **A `case` whose labels are too sparse for dpc's jump table and too
   dense for its compare chain.**  errorlst's case on the character
   after '@' (c_error.pas, cc.m68k 0x0498B0: `subi.w #48; cmpi.w #35;
   bcc' and a 35-entry jump table at 0x0498C8) has 12 labels ('0'..'9',
   'L', 'R') over the range '0'..'R'.  dpc: "a `case` of 12 labels over
   a range of 35 (between the sparsest jump table and the densest
   compare chain seen, codegen-patterns 7.3) is not supported yet".
   Rev 8.89 builds the table (also runbackend.pas normalize_il, cc.m68k
   0x0B1AC0: 10, 11, 15, 21 over 10..21, a table of 12).  Reproducer:

       module g2;
       var n: integer;
       procedure p(c: char);
       begin
         case c of
           '0', '1', '2', '3', '4', '5', '6', '7', '8', '9': n := 1;
           'L': n := 2;
           'R': n := 3;
           otherwise n := 4;
         end;
       end;

   Also delay.pas delay_$shrink_top_level_node (0x07907E): a case on a
   node's kind of 4 labels (140, 139, 142, 151) over a range of 13, a
   compare chain in the image (`cmpi.w #140; beq; cmpi.w #139; ...').
   dpc: "a `case` of 4 labels over a range of 13 ... is not supported
   yet"; the check adds empty labels for the other 9.

   Also cg_addr.pas address (cc.m68k 0x0F1C38: `subi.w #77; cmpi.w
   #136; bcc', a 136-entry jump table on the node's kind): 46 labels
   over 77..212.  dpc: "a `case` of 46 labels over a range of 136
   ... is not supported yet"; the check adds the otherwise's 90 kinds
   as labels of the cgerr.

   Also cg_tree.pas compare_proc (cc.m68k 0x10386E, translator DD):
   `case n^.desc.w6 of 2, 3, 12, 13' as a jump table of 12 from 2
   (six labels added for the check).

   Also zzzzz.pas zzzzz_$process_routine (cc.a88k 0x2882A8, translator
   MM): the -EXP listing's case on the opcode, 75, 79, 81, 88, 89, as a
   jump table of 15 from 75 (`subi.w #75; cmpi.w #15; bcc'); dpc: "a
   `case` of 5 labels over a range of 15"; the check adds the other ten
   as empty labels.
   Also opt_strength.pas (translator FF): ptrsub's case of 139, 140,
   142, 151 (a compare chain at 0x0E7786).

   Also final.pas (translator JJ): deltest's `case' of the op (cc.m68k
   0x10C8B0: a table of 22 from 102) with 8 labels (102..104, 107..109,
   119, 123); the check adds the otherwise's 14 ops as labels.

3. **`new` and `dispose`.**  c_macro_utl's mu_$enter_name (cc.m68k
   0x058FDC: PAS_$NEW with 0x100E), mu_$alloc_tle (0x05993C, 134182)
   and mu_$initialize (0x059220, PAS_$DISPOSE).  dpc: "undefined
   identifier `new`".  Reproducer:

       module g3;
       type r_t = record a: integer; end;
       var p: ^r_t;
       procedure q;
       begin
         new(p);
         dispose(p);
       end;

   Also opt_strength.pas (translator FF): newexpr, newindvar (new of
   8-byte list cells, PAS_$NEW 8) and strengthreduce (dispose).

4. **`write` and `writeln` to standard output, and field widths.**
   c_macro_utl's messages and mu_$dump (PAS_$WRITE, PAS_$WRITELN on the
   file at (-4,A5); `write(m^.name:m^.name_len)' passes the array, its
   size and the width).  dpc: "undefined identifier `writeln`"; with a
   width, "expected `)`, found `:`".  Also lang/bind/source/objio.pas's
   check_init (0x088028, PAS_$WRITE and PAS_$WRITELN).  Also be_com
   lir.pas lir_$build_operand (translator PA7, cc.a88k 0x2443A8): the
   dump of a physical register's attributes that differ between a
   solution and its live range (strings, booleans and integers with
   widths, an enumerated value: the solution's kind, through the
   SOLUTION$ identifier table at 0x24526E), to the output file at A5
   -0x3EC.  Reproducer:

       module g4;
       var s: array [1..10] of char; n: integer;
       procedure q;
       begin
         writeln('text');
         write(s:n);
         writeln;
       end;

5. **A field displacement beyond 16 bits.**  c_macro_utl's text list
   block (134182 bytes) has its flags at +0x20C04 and its bitmap at
   +0x20C06 (mu_$alloc_tle 0x05983A: `move.l #134148,D0; tst.b
   (0,A0,D0.l)').  dpc: "a displacement beyond 16 bits is not supported
   yet".  Reproducer:

       module g5;
       type b_t = record a: array [0..70000] of char; f: boolean; end;
       var p: ^b_t;
       procedure q;
       begin
         p^.f := true;
       end;

6. **A single real where a double is expected.**  `rlcontk(r)` with
   `r: real` and rlcontk's `in value: double` (token.pas
   `token_$single_float_to_constant`, 0x073716: the image widens r with
   FPP_$ESLV into a temporary and passes its address).  The reference
   allows single and double to mix (its UNIV example assigns `(s + t) /
   2.0` of singles to a double).  dpc: "Assignment statement expression
   is not compatible with the assignment variable (double := real)"
   (token.pas:143); `d := r` and real constants are refused too
   ("a real constant is not supported yet").  Reproducer:

       module g6;
       function rlcontk(in value: double): univ_ptr; extern;
       function f(r: real): univ_ptr; options(val_param);
       begin
         f := rlcontk(r);
7. **Real arithmetic.**  A real constant (`1.0`), real division, and
   the assignment of a double to a single (`real := double`, the
   conversion Rev 8.89 does with `jsr fpp_$`): token.pas get_reciprocal
   0x098E48 (`r := 1.0 / t^.real_value'), token_$make_real_lit_pair
   0x098F2E (`sa.r := a').  dpc: "a real constant is not supported
   yet", "real arithmetic is not supported yet", "Assignment statement
   expression is not compatible with the assignment variable (real :=
   double)".  Reproducer:

       module g7;
       var d, e: double; s: real;
       procedure p;
       begin
         d := 1.0 / e;
         s := d;
       end;

   Also opt_main.pas (translator II): realloc_postorder_node_list's
   `trunc(old * 1.05)' (0x0DB07C) and convert_exponentiation's
   `trunc(e^.real_value)' compared back with the real (0x0DE046):
   "undefined identifier `trunc`", and under --check-only "operands of
   the comparison are not compatible" for the integer compared with a
   double.
   Also final.pas floatop (translator JJ, cc.m68k 0x10FB84): `n^.real_value
   = 0.0' (FPP 0x0074 0xFF34), `iv := trunc(v.d)' (0x0074 0x00D0), `iv
   <> v.d' (0x00C4 0x00B4), and the copy of a double into a variant
   record, `v.d := n^.real_value' (dpc: "a 8-byte value is not
   supported yet"); the check compares and copies the longwords.
   Also lst.pas lst_$display_literal (translator PB, cc.a88k
   0x251878): a single literal held as a double converted for
   lib_$cv_sfp_out (FPP 0x0074 0x00D4 0xFF3E); the check leaves it
   unset.
   Also ra_utils.pas (translator PB5): spill costs stored as single
   real constants (`cost.r := 0.0', `:= 1.0': `clr.l', `move.l
   #0x3F800000'), and `round(n * 0.9)', `round(n * 0.75)', `round(n *
   0.6)' of integers (FPP 0x00BC or 0x00C4, 0x00A0 <double>, 0x0154
   0x0068): "a real constant is not supported yet", "undefined
   identifier `round`"; the check stores the bits and uses integer
   arithmetic.
   Also the generated isc_pass_1_07_constants (translator GF, cc.a88k
   0x11DD9E, 0x11DEB6): rule 9's `il_$node_ptr_t(subject.sym)^.real_value
   = 0.0' (FPP 0x0074 0xFF34, `seq') and rule 10's `f.value :=
   ...real_value' (real := double, 0x0074 0x00D4 0xFF3E); the check
   compares the high longword with 0 and drops the conversion.

8. **`in` on a constant set with a word element.**  `t^.kind in [77..87,
   101, 200]` (token.pas set_is_nil 0x09930E: `move.w #207,D0; sub.w
   kind,D0; bcs; lsr.w #3,D0; btst kind,(set,D0.w); ble', the set a
   26-byte constant after the routine).  dpc: "`in` on a constant set of
   more than a longword with an element of more than a byte ... is not
   supported yet" (it names the `ble').  Reproducer:

       module g8;
       var k: integer; b: boolean;
       procedure p;
       begin
         b := k in [77..87, 101, 200];
       end;
   Also lst.pas lst_$display_code_cell (translator PB, cc.a88k
   0x251172, 0x2511CE, 0x251684): an operand's symbol's kind against a
   26-byte constant of IL kinds ([45..58, 60, 61, 69, 156, 176, 198,
   200]); one rule rewrites the three into comparisons.

9. **A nested routine declared `forward`.**  il_utils.pas: search_point
   (0x07E206) and search_walk (0x07E252), nested in
   il_utils_$search_tree_for_node, call each other; search_point comes
   first in the image, so search_walk is declared forward.  dpc: "a
   nested routine declared `forward` ... is not supported yet".
   Reproducer:

       module g9;
       procedure p;
         procedure b(n: integer); forward;
         procedure a(n: integer);
         begin
           if n > 0 then b(n - 1);
         end;
         procedure b;
         begin
           if n > 0 then a(n - 1);
         end;
       begin
         a(3);
       end;

10. **Ordering arrays of char.**  `a[i]^.idnt_name > pivot^.idnt_name`,
   two `array [1..4096] of char` (sortidntk.pas qsort 0x098598: `move.w
   #4095,D0; cmpm.b (A0)+,(A1)+; dbne D0' then `bhi', `bcs', `bls').
   dpc: "ordering records is not supported yet" (with a best-effort
   warning on comparing arrays).  Reproducer:

       module g10;
       type n_t = record len: integer; name: array [1..4096] of char; end;
       var a, b: ^n_t; r: boolean;
       procedure p;
       begin
         r := a^.name > b^.name;
       end;

11. **`nil` as a pointer function's result.**  cargs.pas
   arg_option_parameter (cc.m68k 0x0B27AC): `arg_option_parameter :=
   nil' on one path (the image `suba.l A0,A0', 0x0B27F2).  dpc: "`nil`
   as a pointer result where every assignment of the result is the last
   statement of a path ... is not supported yet".  Reproducer:

       module g11;
       type p_t = ^integer;
       var q: p_t; b: boolean;
       function f: p_t;
       begin
         if b then
           f := q
         else
           f := nil;

   Also met by translator S in add_node.pas: a pointer function whose
   body is the one statement `f := nil' (make_temp 0x09F9BC,
   make_char_temp 0x09F9D6: `movea.l #0,A0' between the A5 load and
   the restore).  dpc: "a pointer function body of the one statement
   `f := nil` (no site; ...) is not supported yet".  Reproducer:

       module g11s;
       type p_t = ^integer;
       function f(n: integer): p_t; options(val_param);
       begin
         f := nil;
       end;

12. **A pointer function's result compared with a variable.**
   `get_bucket(main_index) = b` (pds.pas append_root_rec_to_bucket,
   cc.m68k 0x06CF9C: `bsr.w get_bucket; cmpa.l A3,A0; bne'; also
   append_to_merge_list 0x070BE6, 0x070C62).  dpc: "comparing the value
   of a function whose result is in A0 other than `=` / `<>` with a
   constant is not supported yet".  Reproducer:

       module g12;
       type r_t = record a: integer; end;
         r_p = ^r_t;
       var g: r_p; n: integer;
       function f(i: integer): r_p; options(val_param);
       begin
         f := g;
       end;
       procedure p(b: r_p); options(val_param);
       begin
         if f(1) = b then n := 1;
       end;

   Also met by translator H in c_lex_pp/c_main (same refusal):
   **A pointer function's result compared with a variable.**
      c_lex_pp.pas ppio_$get_line (0x0562AE): `if
      spos_$region_user_name(spos_$region) = std_include_tok' (`jsr;
      addq.w #4,SP; cmpa.l (10972,A5),A0').  dpc: "comparing the value of
      a function whose result is in A0 other than `=` / `<>` with a
      constant is not supported yet".  Reproducer:
   
          module g12h;
          var p: univ_ptr; b: boolean;
          function f(n: integer32): univ_ptr; options(val_param); extern;
          procedure q;
          begin
            b := f(1) = p;
          end;

   Also utils.pas (translator PA): utils_$remove_lts_from_exposed_list
   and _final_list's `if utils_$find_exposed_lts(lr, bb) <> lts'
   (cc.a88k 0x284D58: `bsr.w; addq.w #8,SP; cmpa.l A2,A0; beq'); the
   rewrite swaps the operands.

13. **Testing an element of a packed array of more than 256 booleans.**
   pds.pas's bitmaps of the files a bucket or a scope refers to
   (`packed array [1..2048] of boolean', reached through a pointer):
   `if (i <> main_index) and scope_refs^[i]' (pds_$end_scope 0x06D7C6:
   `subq.w #1; lsr.l #3; andi.b #7; moveq #7; sub.b; btst Dn,(0,A1,D2.l)'),
   dag_visit 0x070D9C, build_dependency_graph 0x070EC4, and do_merge's
   `m^.refs^[i] := m^.refs^[i] or node^.bucket^.refs^[i]' (0x070B0E).
   dpc: "testing an element of a packed array of more than 256 booleans
   (the byte arithmetic of the 64-element sites would not reach it,
   codegen-patterns 5.2) is not supported yet"; as an operand of
   `and'/`or', "an element of a packed array of booleans as a value
   other than a condition ...".  Reproducer:

       module g13;
       type bits_t = packed array [1..2048] of boolean;
       var b: ^bits_t; n: integer;
       procedure p(i: integer); options(val_param);
       begin
         if b^[i] then n := 1;
       end;
   Also bin.pas (translator PB, cc.a88k): a routine's statement bits
   (`packed array [0..65535] of boolean' through a pointer) in
   map_statement_to_src_loc_and_offset (0x223396: `btst' of 7 less
   stmt mod 8 in the byte stmt div 8) and, with the constant index 0,
   put_procedure_start (0x223C1C: `tst.b (A0); bpl'): dpc "an element
   of a packed array of booleans with a constant index (no site in the
   image, codegen-patterns 5.2) is not supported yet" for the second.

14. **A non-local `goto`.**  c_lex_pp.pas: get_character (cc.m68k
   0x054DBA), get_comment (0x054DFA) and get_identifier (0x055336),
   nested in get, leave get for its end (0x055F20) at the end of the
   source: `pea label; move.l frame,-(SP); jsr pas_$nlg2' with get's
   frame (from A1, kept at (-4,A6), or the routine's dynamic link);
   get keeps A5 at (-16,A6) and reloads it at the label.  dpc: "a
   `goto` to a label of an enclosing routine (a non-local `goto`, ref
   p. 4-97; its frame unwinding has not been looked for in the image)
   is not supported yet".  Reproducer:

       module g14;
       var n: integer;
       procedure p;
       label 9;
         procedure q;
         begin
           if n > 0 then goto 9;
           n := 1;
         end;
       begin
         q;
         n := 2;
       9:
         n := 3;
       end;

15. **A pointer result assigned from a parameter.**  c_lex_pp.pas
   clex_$catstring (0x055FE4): `clex_$catstring := s1' (or s2) on the
   paths that give up (`movea.l A2,A0' / `movea.l A3,A0' and a branch
   to the epilogue).  dpc: "a pointer result in a body of several
   statements assigned other than a pointer function's result, a
   variable or `nil` ... is not supported yet".  Reproducer:

       module g15;
       type p_t = ^integer;
       var n: integer;
       function f(a: p_t; b: p_t): p_t; options(val_param);
       begin
         if a = nil then begin
           f := b;
           return;
         end;
         n := 1;
         f := a;
       end;

16. **`ptoc` and `ctop`** (reference 4-149, 4-61).  c_main.pas addarg
   (cc.m68k 0x05A5D2: `pea (-1040,A6); jsr pas_$ptoc' on the copy of
   its varying parameter), preprocess (0x05A99E pas_$ptoc, 0x05ACBE
   pas_$ctop).  dpc: "undefined identifier `ptoc`".  Reproducer:

       module g16;
       var s: varying [1024] of char;
       procedure p;
       begin
         ptoc(s);
         ctop(s);
       end;

17. **A string constant assigned to a varying string.**  c_main.pas
   preprocess: `arg := '-D__apollo'' and nine others (cc.m68k 0x05AB2A:
   the length word and the characters copied from a literal laid out
   as a varying string, `lea (lit,PC),A0; move.l (A0)+,(A1)+ ...').
   dpc: "Assignment statement expression is not compatible with the
   assignment variable (arg_t := string of 10 characters)".
   Reproducer:

       module g17;
       var s: varying [1024] of char;
       procedure p;
       begin
         s := '-D__apollo';
       end;

18. **A string constant passed to a varying parameter.**
   commit_top_node.pas commit_top_$convert_aops_to__aop_to_mem (cc.m68k
   0x0760B8) passes 'Compiler may not guarantee atomic behavior.' to
   token_$make_string_token's `in s: univ token_$vstring_t': the image
   passes a varying constant (the word 43, then the text, at 0x07613A).
   The reference converts a string constant to a varying string in
   assignments and value/`in' arguments (3.11.4).  dpc refuses it for a
   varying parameter ("Assignment statement expression is not
   compatible with the assignment variable (v_t := string of 16
   characters)") and passes the characters alone (no length word) for a
   univ one, which the translation uses (no rewrite).  Reproducer:

       module g18;
       type v_t = varying [32767] of char;
       procedure f(in s: v_t); extern;
       procedure p;
       begin
         f('Compiler may not');
       end;

19. **A function returning a single real.**  kfold.pas's dbl_to_real
   (cc.m68k 0x0ACDC2) returns the single in D0; unix_objmod.pas
   emit_constant (0x09A450: `jsr dbl_to_real; move.l D0,(-32,A6)')
   stores it in a real local and emits its four bytes.  dpc: "functions
   returning real are not supported yet (codegen-patterns 3: result
   convention unknown)".  Reproducer:

       module g19;
       var s: real;
       function f(n: integer): real; options(val_param); extern;
       procedure p;
       begin
         s := f(1);
20. **A set expression passed to an `in` parameter.**  c_expr_syn.pas
   func_call_stat `check(102, follow + [ctk_lparen])' (cc.m68k 0x050970:
   the 14-byte set formed in a frame temporary with `or.l'/`or.w' and
   `pea' of it) and primary_expr `eval_expr(s + [ctk_rparen])'
   (0x050FAC).  dpc: "a 14-byte expression passed by address is not
   supported yet".  Reproducer:

       module g20;
       type s_t = set of 0..111;
       procedure q(in s: s_t); extern;
       procedure p(in f: s_t);
       begin
         q(f + [61]);
       end;

21. **A routine parameter** (reference 5.4).  c_syntax's cc_walk_it
   takes a routine (c_stmt_sem's add_cbranch and c_expr_sem pass
   call_kfold: `move.l #0x066162,-(SP)'), declared in c_externs.ins.pas
   as a routine pointer by value (c_walker_t, `^procedure(var n:
   il_$node_ptr_t)', called as walker^(t)) and given addr(call_kfold),
   which dpc compiles the same way.  dpc: "a routine parameter (ref 5.4) is not supported
   yet".  Reproducer:

       module g21;
       type p_t = ^integer;
       procedure kf(var n: p_t); extern;
       procedure walk(var t: p_t; procedure f(var n: p_t); b: boolean);
           options(val_param); extern;
       procedure q(t: p_t); options(val_param);
       begin
         walk(t, kf, false);

   Also ra_utils.pas ra_utils_$add_spill_code (translator PB5): its
   nested new_db_lts passed to lir_utils_$flesh_out_new_load_or_store
   (the image's 18-byte trampoline at -148, then cache_$clear), as in
   lir_utils' fix_store_through_lrs: "the address of a nested routine
   cannot be taken"; the check passes a module-level stand-in.
   **Fixed in 78f475b (module-level routines) and 4079c697 (nested
   ones: a trampoline in the frame and cache_$clear, as the image).**
   Its rules are removed.  spos_$apply_over_*'s routines take their
   parameters by value: options(val_param) in the parameter's heading.
22. **`ord` of a boolean.**  attributes.pas attr_curr_align_env
   (cc.m68k 0x0A63F6: `moveq #1,D0; and.b 0x2C3677,D0', the packed
   boolean cargs_$options.b28b_0 as 0 or 1 in a word result).  The
   reference defines `ord' for any ordinal type, boolean included
   (false 0, true 1).  dpc: "this predeclared function is not
   supported yet" (for an unpacked boolean too).  Reproducer:

       module g22;
       var r: packed record a: boolean; b: boolean; end;
         b: boolean; n: integer;
       procedure p;
       begin
         n := ord(b);
         n := ord(r.b);
       end;
   Also bin.pas (translator PB, cc.a88k): add_unwind_rec's and
   bin_$emit_compilation_pure_text's traces print booleans as 0 or 1
   (`lsr.b #7' of the byte, 0x223874, 0x22455C).

23. **`in` on a one-word constant set with a byte element.**  The
   alias descriptor's class, a byte of a packed record (0..255):
   alias.pas alias_ptr_node `d.class in [alias_xdb_relative,
   alias_xsf_relative]' (cc.m68k 0x073BC8: `clr.w D0; move.l #0xC000,D1;
   move.b (18,A3),D0; btst D0,D1'), check_the_ind, get_alias_desc,
   alias_$ind_for_captured_lvalue, formal_may_alias_actual.  dpc: "`in`
   on a one-word constant set with a one-byte element (boolean, char,
   `[byte]`: no site ...) is not supported yet" (the longword sets of
   the same element pass).  Reproducer:

       module g23;
       var r: packed record c: 0..255; f: boolean; end; b: boolean;
       procedure p;
       begin
         b := r.c in [14, 15];
       end;

24. **A function call as a right operand of `or'.**  alias.pas
   get_alias_desc (cc.m68k 0x0740CA: `cmpi.w #153; beq; cmpi.w #211;
   beq; cmpi.w #154; beq; pea; bsr.w is_display_ptr; tst.b D0; bpl'):
   `(y^.kind = 153) or (y^.kind = 211) or (y^.kind = 154) or
   is_display_ptr(y)'.  dpc: "a right operand of a plain `and`/`or`
   with a call other than a comparison of the function's result is not
   supported yet" (`... or (is_display_ptr(y) = true)' passes).
   Reproducer:

       module g24;
       var k: integer; b: boolean;
       function f(n: integer): boolean; options(val_param); extern;
       procedure p;
       begin
         if (k = 1) or f(k) then b := true;
       end;

   Also opt_inline.pas (translator KK): function_return's `(b^.kind =
   108) and assert_routine_returns_void(b)' (cc.m68k 0x08F690);
   process_operand's `(t^.xp[17]^.kind = 155) and not
   inline_$is_fortran_asf(e^.caller)' (translator NN, 0x0924F6).
   Also opt_strength.pas (translator FF): `and check_tree_node(t)'
   (checkauto 0x0E7F92), `and opt_str_$is_loop_constant_integer(...)'
   (recognize_induction_variables 0x0EA862), `and
   il_utils_$is_strength_reduction_temp(...)' (reduce 0x0EB03E).

   Also final.pas (translator JJ): a negated call as an operand, `... and
   not testcc(p, 15)' in try_long_extend_opts (0x111130) and `and not
   has_untouchable_mem_attrs(c^.ads2)' in final_$try_reducing_literal
   (0x10A492): the generic rule's `not ((f(...)) = true)' is refused
   too; a second rule makes it `((f(...)) = false)'.

Gap 21 (a routine parameter, reference 5.4; translator L's entry) also
met in debug_sym_dmp.pas (translator N), where it differs in two ways:

- The routines passed are nested (write_files' add_file_table_entry,
  write_string_for_file_table_entry, add_unit_table_entry and
  debug_sym_dmp_$init's add_file_entry, passed to
  spos_$apply_over_marked_source_files and spos_$apply_over_source_files:
  `pea' of a trampoline built in the parent's frame,
  docs/rev889-patterns.md 12), so L's way out (a univ_ptr given
  addr(routine)) is closed: the reference forbids the address of a
  nested routine (3.13.3, p. 3-50; dpc: "the address of a nested
  routine cannot be taken").  The headings must take a routine
  parameter.
- The heading is in a shared insert (lang/common/source/spos.ins.pas,
  opened by every unit that opens spos), and dpc refuses the
  declaration even where nothing calls it, so a rewrite of the unit
  alone cannot keep the other units checked.  tools/cc_check.sh now
  applies tools/cc_gap_rewrites.txt rules naming an insert to a scratch
  copy of the insert, which every unit's compilation finds first (dpc
  looks in its working directory before the -I directories); the spos
  headings go back to the routine pointer types spos_$region_proc_t and
  spos_$marked_region_proc_t there, spos.pas calls them with `^', and
  debug_sym_dmp's calls pass nil.  Reproducer (the nested routine):

      module g21n;
      procedure apply(procedure proc(region: integer32)); extern;
      procedure p;
      var n: integer32;
        procedure q(region: integer32); options(val_param);
        begin
          n := region;
        end;
      begin
        apply(q);
      end;

  The reference gives no syntax for the options of a routine
  parameter's own parameters (the routines passed are val_param; the
  only trace is the error "Incompatible routine OPTIONS"), so the
  headings give none (a TODO in spos.ins.pas).
   Also reg_color_68k.pas (translator EE): color_graph passes its
   nested targetfunctionresult, computecommonregs, setcommonregs and
   paint's nested checkout to walkconflicts (cc.m68k 0x0C51C0, `pea'
   of a trampoline at -52, -74, -92, -36); walkconflicts is the unit's
   own, so the rewrite gives it a routine pointer (rc_walk_t, called
   with `^') and the calls pass nil.
   Also cg_tree.pas (translator AA): `or assert_is_f_math_op(...)',
   `and consecutivebits(...)' (needs_lib_support 0x0FF0AA, const_mul
   0x0FFF22).  And (translator DD) `or unaligned(...)' (agg_compare_proc
   0x101674) and `and (peek(...) in [16..23])' (generate's floating
   negation, 0x10606E: the check keeps the lower bound).
   Also cg_assign.pas (translator AA): `and not (k in getphase(n))',
   `and not check_use(...)', `or unaligned(...)', `and
   register_tickle(...)', `and zero_check(...)' and `(rlen = 5) and
   ((peek(...) <> 31) or ...)' (assign_proc 0x0F469E, agg_assign_proc
   0x0F3826): the rewrites compare the results with true or false, or
   put the call first.
   Also reg_save.pas (translator HH): `or cg_call_$is_proc_var_call(...)'
   (registers_consumed_by_tree_operator, cc.m68k 0x0EC8E6) and
   `unaligned(...) or unaligned(...)' (registers_consumed_by_agg_aop
   0x0ECB9C, evaluated whole); the rewrites compare with true.
   And emit.pas: fnl_slct's `chk_op_restr(...) and chk_op_restr(...)
   and chk_sz_restr(...)' (cc.m68k 0x0B750A, evaluated whole).

25. **A routine needing more virtual registers than dpc numbers.**
   c_expr_sem.pas expr_op (cc.m68k 0x04CDBA, 0x2B7A bytes of code, some
   900 lines of Pascal in one body) exhausts dpc's virtual register
   numbers (regs.rs new_reg: VBASE plus a u8 counter per class, never
   reused within a routine) about a third of the way through: "a
   routine needing this many registers is not supported yet".  The
   check compiles expr_op with its cases from subtraction on left out
   (a conditional variable that is not set: tools/cc_gap_rewrites.txt).
   kfold.pas kfold_$general (0x0AD1A0, 0x223C bytes) likewise: its
   integer operators and everything from its real operators on are left
   out.  Reproducer: any procedure of a few hundred statements that each
   index a record array, e.g.

       module g25;
       type e = record a, b: integer32; end;
       var t: array [1..100] of e; k: integer;
       procedure p;
       begin
         t[k].a := t[k + 1].b;   { ... repeated 300 times }
       end;

   Also met by translator Q in outbin (wr_instr, refused as a whole; the
   rewrite drops its operand-listing case):
   **A routine needing more registers than dpc allocates.**  outbin.pas
      wr_instr (cc.m68k 0x0C0464, 0x171A bytes, nested in outcode): with
      its listing of the operands (a `case' of 56 kinds at the end) dpc
      reports "a routine needing this many registers is not supported yet"
      at whatever statement comes last (moving with the code; reusing
      locals does not help); without that `case' the routine compiles.
      The rewrite drops the listing `case' from the scratch copy.  No small
      reproducer found (the size of the routine seems to matter).


   Also cg_tree.pas generate (cc.m68k 0x10484E, 0x3B38 bytes, a
   `case' of 74 operators; translator DD): its floating operators'
   arms (34 .. 42) are left out of the check (a conditional variable
   that is not set); tools/cc_typecheck.sh type-checks them.

   Also the generated isc_pattern_matcher.pas pattern_matcher (cc.a88k
   0x200D6E, 0x7944 bytes, 683 tries of nested `if's each ending in a
   call; translator GB): written with flat `and's it ends in "a routine
   needing this many registers is not supported yet" after some 140
   tries; with one `if' per test, "more values live at once than there
   are registers not supported yet" (reported at the routine's heading)
   as soon as the il$t case holds its first seven arms.  The check
   leaves out the il$t arms from and_to_aop to the otherwise (a
   conditional variable that is not set); dpc --check-only accepts the
   whole routine.  No small reproducer found: a routine of one such try
   (eight nested tests through children's children, a set test, a call
   with six parameters) compiles.  Reproducer: the unit with its
   gap-25 rewrite lines removed from tools/cc_gap_rewrites.txt.

   Also cg_assign.pas assign_proc (cc.m68k 0x0F469E, 0x2224 bytes):
   three conditional regions are left out of the check (the memory
   path's constant masks, unary operators and shifts; the register
   path's record of the register's new contents; the floating store
   through a floating register).

   Also ra_utils.pas ra_utils_$add_spill_code (translator PB5, cc.a88k
   0x270F0C, 0xD5E bytes): the reads that keep their live range or are
   narrowed to a smaller load (moves, TST/TSTB/TSTW, EXTEND7/15,
   EXTRACTU, floating control) are left out of the check; gap 28
   follows once they are.

   Also rewrite.pas rewrite_$routine_call (translator PD, cc.a88k
   0x21B770, 0x1296 bytes): the arguments' value selection (from the
   widening for op 86 to the copy into a home) and the FORTRAN I/O
   marking are left out of the check; with less left out dpc reports
   gap 28's "more values live at once than there are registers".

26. **`substr`** (reference 4-189, an extension).  outbin.pas
   assert_is_an_fpx_command_instr (cc.m68k 0x0BBE28): `substr(chars, 1,
   len) = 'CommandCIR'' of a string constant's characters (pas_$ctov of
   120 characters into a varying temporary, pas_$substr from 1,
   pas_$str_compare with the varying constant at 0x0BBEE2).  dpc:
   "undefined identifier `substr`".  The rewrite compares the length.
   Reproducer:

       module g26;
       type c_t = array [1..120] of char;
       var b: boolean; a: c_t; n: integer;
       procedure p;
       begin
         b := substr(a, 1, n) = 'CommandCIR';
       end;


27. **A set constant passed to an `in` parameter.**  c_syntax.pas stat
   `error(101, [ctk_if, ...])' (cc.m68k 0x065630: `pea' of the 14-byte
   constant after the routine), enum_list `identifier([ctk_rbrace,
   ctk_assign, ctk_comma], 117, nm)', function_def `body([])',
   array_decl's constant_expr, parse_attributes and declaration's
   error and identifier calls.  dpc: "a 14-byte set constant passed by
   address (no site known) is not supported yet".  The rewrite
   (tools/cc_gap_rewrites.txt) declares a module variable gap25_s in
   the scratch copy and passes it for every set constant argument.
   Reproducer:

       module g27;
       type s_t = set of 0..111;
       procedure q(in s: s_t); extern;
       procedure p;
       begin
         q([1, 2, 100]);
       end;

   c_syntax also meets gap 8 (`in' on constant sets, and on `cases +
   [... 200]', a set expression), gap 20 (set expressions passed by
   address) and gap 7 (a real compared with 0.0, an integer converted
   to a double, trunc, double assignments); its rules are generic over
   the whole file (BEGIN { undef $/ }, the sets span lines).
28. **A routine whose values outlive dpc's registers and spill slots.**
   cg_call.pas gen_call (cc.m68k 0x0F720A, 0x15D2 bytes, some 750
   lines of Pascal in one body with two nested routines that use its
   locals): dpc reports "more values live at once than there are
   registers" at the routine's heading (regs.rs's colouring, then
   spill.rs's `choose' finding nothing to spill).  No one region is to
   blame: dropping either the call's code (the static link and the
   five ways of calling) or the loop over the registers after it
   (reg_save's set, the aliases of the arguments) lets it compile, any
   smaller cut does not.  The rewrite drops the loop over the
   registers.  Reproducer: gen_call itself (no small one found; the
   size of the routine seems to matter, as in gap 25's wr_instr).
   Also add_node.pas add_tn (0x0A1ABC, 0x30AE bytes): its reassociations
   and its constant folding are left out of the check (two conditional
   regions); the gap 8 rule for add_node rewrites every `in' on a
   constant set into comparisons with one perl substitution (`/e').
   Also lst.pas lst_$display_code_cell (translator PB, cc.a88k
   0x250A0A, 0xD28 bytes): the classic form's registers' column (a
   loop of three) is left out of the check.
   Also ra_utils.pas ra_utils_$add_spill_code (translator PB5, cc.a88k
   0x270F0C, 0xD5E bytes, after gap 25's cut): the linking of a
   store's later readers to the stored register is left out of the
   check (a conditional variable that is not set).
   All of it compiles now: the last rules, ra_utils's, went with dpc
   15a2e7c (2026-12-19).  The whole add_spill_code is accepted from
   fe5e254 on; cf33d0c still refused it.

29. **`in` on a 32-byte set variable with an element beyond 0..255.**
   list_tree.pas print_top_node (cc.m68k 0x08356A): `i in
   t^.st_used^' with i a longword loop index and the set `set of
   0..255' behind a pointer, tested as `move.w #255,D0; sub.w D4,D0;
   bcs; lsr.w #3,D0; btst D4,(A0,D0.w)' (the guarded test).  dpc:
   "`in` on a 32-byte set with an element whose type reaches beyond
   the set's 256 bits (the guarded test, NAME_$INIT 0xE3183E,
   codegen-patterns 5.1) is not supported yet".  The check replaces
   the test with `i <= 255'.  Reproducer:

       module g29;
       type s_t = set of 0..255;
       var s: ^s_t; i: integer32; b: boolean;
       procedure p;
       begin
         b := i in s^;
       end;

   Also sched.pas (translator PB7, cc.a88k test_p1_call_lock 0x2749A4,
   test_p2_call_lock 0x276474): a longword register number tested in a
   `set of 0..95' (12 bytes) with the same guarded `btst' (`moveq
   #95,D5; sub.w D1,D5; bcs'); dpc: "`in` on a 12-byte set with an
   element whose type reaches beyond the set's 96 bits".  The check
   replaces the test with `n <= 95'.  Reproducer: g29 with `set of
   0..95' for s_t.

30. **`in' on a set held in a register as an operand of `and'.**
   reg_save.pas tally_extra_temp_regs_needed (cc.m68k 0x0EBF4E): `if
   (b in s) and (b in [27..29]) then ... else if (b in s) and (b in
   [24..26]) ...' with s a value parameter (a set of 0..31, kept in D0;
   the image tests `btst D2,D0' before each class's mask).  dpc: "`in`
   on a set held in a register, as a value, is not supported yet".
   The rewrite drops the `b in s' tests from the scratch copy.
   Reproducer:

       module g30;
       type s_t = set of 0..31;
       var n: integer;
       procedure p(s: s_t; b: integer); options(val_param);
       begin
         if (b in s) and (b in [27..29]) then
           n := 1;
       end;

   Also com.pas process_instruction (translator PC4, cc.a88k 0x22B46C):
   a local `seen: set of 0..31' (the operand numbers whose birthpoints
   are cached) that the image keeps in D6 (`btst D5,D6' after `cmpi.l
   #31,D5; bgt'; an element added by `bset' into a cleared frame
   longword and `or.l' into D6): `if (k <= 31) and (k in seen) then'
   draws the same message.  The rewrite makes the test `k <= 0' (never
   cached) in the scratch copy.  Reproducer:

       module g30b;
       var n: integer32;
       procedure p(k: integer32); options(val_param);
       var s: set of 0..31;
       begin
         s := [];
         if (k <= 31) and (k in s) then
           n := 1;
         s := s + [k];
       end;
   Also dbg_life.pas dbg_life_$find_symbols (cc.a88k 0x22DC08, translator
   PB4): `clobbered := (reg in set32) or (reg + 1 in set32)' with set32
   a local set of 0..31 (the image keeps it in D5: `btst D0,D5' and
   `btst D6,D5'); same message.  The rewrite tests the record's set.

31. **A set expression of more than a longword compared with `[]'.**
   final.pas floatop (cc.m68k 0x10FDF0): a double's low 29 bits tested
   as `v.s * [0..28] = []' with v.s a `set of 0..63' view of the real
   (`and.l' of the 8 bytes with a constant 0x00000000 0x1FFFFFFF in a
   frame temporary, `tst.l' of both longwords).  dpc: "comparing a set
   of more than a longword that is not a variable (no site known,
   codegen-patterns 5.1) is not supported yet".  The check masks the
   low longword.  Reproducer:

       module g31;
       type s_t = set of 0..63;
       var s: s_t; b: boolean;
       procedure p;
       begin
         b := s * [0..28] = [];
       end;

32. **An initialized overlay section named as its variable.**  The
   back end's named sections (`var (instruction_assembly)
   instruction_assembly: ...' in backend.ins.pas) are given their data
   by the .init files with a `define' statement (reference 7.2.2,
   method 2; docs/questions.md 161): asm.pas defines
   instruction_assembly, operand_string and operand_string_length,
   lst.pas instruction_mnemonic and instruction_mnemonic_length.  In
   Apollo's object module the variable is the section itself (offset
   0); dpc emits a global label for the variable beside the section's
   symbol and refuses the clash: "an overlay section named like a
   routine or variable symbol of the unit (`INSTRUCTION_MNEMONIC`) is
   not supported yet" (an uninitialized section, a .comm, passes).
   The gate renames the five sections (`_s') in backend.ins.pas's
   scratch copy.  Reproducer:

       module g32;
       var (tab) tab: array [0..1] of integer;
       define tab := [1, 2];
       procedure p;
       begin
         tab[0] := tab[1];
       end;

   Translator PB2 (asm.pas) also met gaps 22 (the traces' flags as 0
   or 1) and 25 (asm_$process_routine, 0x19A2 bytes: the check leaves
   out pass 1's literal and pipeline-kind code, from `{ Its
   literals. }' to label 2, and pass 2's immediate forms, `case form
   of' to `{ The forms done. }').  dpc refused `while true do' in
   dump_literal_pool (codegen-patterns 7.2: written with a label).

Translator PC (cc.a88k tr_utils) met gaps 8 (`opc in [77, 79..83]', a
word element: tst_elim_within_bb, validate_lts_for_tst), 11
(index_operand, base_operand: `:= nil' last), 12 (a pointer function
compared with a variable: bb_interval, base_operand,
utils_ins_$operands_instruction), 15 (bb_interval and
find_suitable_driving_lts_for_tst returning a parameter) and 24 (calls
as right operands of `and'); the rewrites are in
tools/cc_gap_rewrites.txt under tr_utils.

33. **A function returning a 4-character array.**
   dmp_$three_char_lr_name_from_lr (cc.a88k 0x232010) returns a live
   range's name, `packed array [1..4] of char', in D0 (`move.l
   (-8,A6),D0'; the callers store D0 and pass its address to vfmt).
   dpc: "functions returning dmp_$lr_name_t are not supported yet
   (codegen-patterns 3: result convention unknown)".  The gate
   rewrites the type to integer32 in backend.ins.pas (dmp.pas reads
   and writes the result through a variant).  Reproducer:

       module g33;
       type n_t = packed array [1..4] of char;
       var m: n_t;
       function f(i: integer): n_t; options(val_param);
       var r: n_t;
       begin
         r[1] := 'a'; r[2] := 'b'; r[3] := 'c'; r[4] := chr(i);
         f := r;
       end;
       procedure p;
       begin
         m := f(32);
       end;

34. **A string constant assigned to a short character array.**
   dmp's print_memory_home (0x2304E8) names a vat with 9-character
   constants, dmp_$instr_print_single_line a literal's kind with
   7-character ones (copied `move.l (A1)+; move.w (A1)+; move.b
   (A1)+'), print_lts_list tags with 4-character ones stored as
   longword immediates (`move.l #0x4A425020,(-36,A6)', 'JBP ').  dpc:
   "assigning a record or array that is not a variable is not
   supported yet" (7, 9 characters) and "a 4-character string constant
   as a 4-byte scalar value is not supported yet".  The gate stores one
   character instead.  Reproducer:

       module g34;
       var a: packed array [1..9] of char;
           b: packed array [1..4] of char;
       procedure p;
       begin
         a := 'externdef';
         b := 'JBP ';
       end;

Translator PB3 (dmp.pas) also met gap 4 (dmp_$instruction writes an
IL node kind as an enumerated value: `write('<object.kind= ',
an_kind_t(...), '>')', PAS_$WRITE with the run time's name table).

35. **An internal error on a function result dereferenced inside an
   index inside an `in' test, in a large routine.**
   sched_utils.pas sched_utils_$operand_delay (cc.a88k 0x279266, 0x5E8
   bytes, translator PB4): `if instruction_attributes[
   utils_ins_$operands_instruction(o)^.opc].class in su_branchy then'
   in one arm of a long `case'.  dpc panics: "internal error: insertion
   index (is 1) should be <= len (is 0) (at .../alloc/src/vec/mod.rs:
   1972; please report)", at the routine's first line.  The same
   expression elsewhere in the routine compiles, and so does the whole
   routine when any one arm is removed; no small reproducer was found.
   Worked around in the source with a temporary
   (`i := utils_ins_$operands_instruction(o)'), which the image's code
   allows (the result is in A0 either way); no gate rule.
36. **A pointer result of a call through a routine parameter.**
   lir_utils_$flesh_out_new_load_or_store (translator PA4, cc.a88k
   0x24D34C) takes `function new_db_lts: lts_ptr_t' (fix_store_through_
   lrs passes its nested routine, through a trampoline) and calls it
   for the DB register's segment (`jsr (A1)', the result in A0).  dpc:
   "a pointer result of a call through a routine pointer is not
   supported yet".  The rewrite assigns nil.  Reproducer:

       module g35;
       type p_t = ^integer;
       procedure q(var r: p_t; function f: p_t); options(val_param);
       begin
         r := f;
       end;

   Translator PA4 also met gap 21's nested case (new_db_lts passed;
   the rewrite passes a module-level stand-in), gap 7 (dpcontk(0.0)),
   gap 25 (fix_store_through_lrs: the stores after a written
   store-through register left out of the check) and gap 32
   (lir.pvt.pas's section spill_instr_forms).

37. **Byte module variables given a word each.**  lir_main's data
   (translator PA5, cc.a88k A5 0x48B3AC) has boolean cells at
   consecutive bytes (+0xC88, +0xC89, +0xC8B..+0xC8E), as Rev 8.89
   lays out byte variables; dpc pads every boolean or char module
   variable (own or defined) to two bytes, so the define list cannot
   reproduce the layout.  No rewrite: the translation keeps the cells
   (they shift by a byte or more, docs/questions.md 219).  Reproducer:

       module g37;
       var a: extern boolean; b: extern boolean; c: extern integer;
       define a, b, c;
       procedure p;
       begin
         a := b; c := 1;
       end;

   (A at +0, B at +2, C at +4 in dpc's output; the image's layout
   would put B at +1.)


38. **A set constructor with a run-time range.**  ra.pas
   ra_$begin_compilation (translator PB6, cc.a88k 0x266C90) and
   ra_$determine_available_registers (0x26BD72) build the allocatable
   registers as `[first .. first + count - 1]' from target_properties
   (+0x1C/+0x24, +0x3C/+0x44): Rev 8.89 clears a temporary, clamps the
   upper bound to the set's (`cmpi.w #31; bls'), skips an empty range
   (`sub.w; bcs') and sets the bits downwards with `bset; dbf'.  dpc: "a
   set constructor with a run-time range or several run-time members
   (codegen-patterns 5.1: PAS_$SET_BUILD 0xE11FA8 is never called from
   compiled code) is not supported yet"; for a 64-bit set "`in` on a
   large set with a computed byte element".  The check subtracts the
   two bounds as members (the 64-bit one dropped).  Reproducer:

       module g38;
       var s: set of 0..31; a, b: integer;
       procedure p;
       begin
         s := [a .. b];
       end;

   Also sched.pas (translator PB7): `regs := regs + [n]' with n a
   longword and regs a `set of 0..95' (rev889-patterns 156); dpc: "`in`
   on a large set with a computed byte element is not supported yet".
   The check leaves the addition out.

39. **`odd' of a byte field.**  ra.pas get_lr_equivalence_class_parent
   (0x266EB8): `odd(lr^.f2.reg)' of a packed 0..255 field (`btst
   #0,(2,A2)').  dpc: "`odd` of a byte value is not supported yet".
   The check masks the low bit.  Reproducer:

       module g39;
       type r_t = packed record b: 0..255; c: 0..255; end;
       var r: r_t; x: boolean;
       procedure p;
       begin
         x := odd(r.b);
       end;

40. **A frame beyond `link.w'.**  ra.pas ra_$collapse_conflict_graph
   (0x26AE56) has a local table of 65536 pointers: `link.w A6,#-120;
   suba.l #262144,SP' (the table above the other locals, its address
   kept at -106).  dpc: "a 262280-byte frame (beyond `link.w`) is not
   supported yet".  The check shrinks the table's type to two entries.
   Reproducer:

       module g40;
       type t_t = array [0..65535] of integer32;
       procedure q(var t: t_t); extern;
       procedure p;
       var t: t_t;
       begin
         q(t);
       end;

   ra.pas also meets gap 7 (the spill costs: rules store 0 and compare
   the bits), gap 28 (ra_$build_conflict_graph, 0x1000 bytes: a write's
   conflicts, its going live and a call's clobbers left out of the
   check) and gap 37 (its boolean cells at +0x662..+0x66A).
41. **A 4-character string constant passed by address.**  lir's
   initialize_physical_solutions and lir_$begin_compilation pass the
   well-known registers' names ('PC  ', 'AP  ', 'DB  ', 'RPC ', ...) to
   isc_$init_well_known_ip_reg, whose first parameter is an `in'
   packed array [1..4] of char (`pea (0x242DB0,PC)': the four bytes in
   the routine's constants).  dpc: "a string constant passed by address
   (as a 4-byte object) is not supported yet" (gap 34 is the same
   constant by value).  The gate passes a module variable instead
   (translator PA6).  Reproducer:

       module g41;
       type n4 = packed array [1..4] of char;
       procedure q(in name: n4; k: integer32); options(val_param); extern;
       procedure p;
       begin
         q('AP  ', -1);
       end;
42. **A positional initializer for a variant record.**  rewrite.pas's
   multiplication tables (translator PD) are arrays of an 8-byte packed
   record that the image reads both by step fields (op, a, b) and by
   whole 10-bit steps (`and.l #16#3FF000' of the first longword):
   overlapping variants.  dpc: "a positional initial value for a
   variant's field is not supported yet".  No rewrite: the translation
   declares the record without variants and reads the whole steps
   through a second record type (rw_steps_t, by a pointer cast).
   Reproducer:

       module g42;
       type t = packed record
         case integer of
           1: (a: 0..15; b: 0..15);
           2: (w: 0..255);
         end;
       var v: array [0..1] of t := [[1, 2], [3, 4]];
       procedure p;
       begin
         v[0].w := 0;
       end;
43. **An initialized varying string.**  ass.pas's program_name
   (translator QA, the data check): the image's data block holds its
   initial value, `ass_$' (+216: the length word 5, then the
   characters).  dpc: "initialising a varying string (length word,
   trailing null) is not supported yet".  The gate drops the
   initializer in the scratch copy (tools/cc_gap_rewrites.txt), so
   tools/cc_datacheck.py reports the five bytes as a difference.
   Reproducer:

       module g43;
       var name: varying [80] of char := 'ass_$';
       procedure p;
       begin
         name.length := 0;
       end;

44. **A short string constant in an initializer padded with NULs.**
   cargs.pas's opt_names (30 names of 1024 characters, `'SETHI_U.',
   ...'): the image's .rwdi bytes pad each with blanks, as the
   reference has a string constant shorter than its array padded; dpc
   pads with NULs.  The code is not affected (the gate does not see
   it); tools/cc_datacheck.py reports the padding (translator QA).
   Reproducer (dpc's data: `41 42 00 00 ...', the reference's `41 42 20
   20 ...'):

       module g44;
       type n8 = packed array [1..8] of char;
       var t: array [0..1] of n8 := ['AB', 'CDE'];
       procedure p;
       begin
         t[1] := t[0];
       module g45;
       var
         a: extern array [-1..32] of univ_ptr;
       function f(k: integer): univ_ptr; options(val_param); extern;
       procedure p;
       var
         k: integer;
       begin
         for k := -1 to 32 do
           a[k] := f(k);
       end;
45. **A `for' loop over an array whose index starts below zero.**
   isc_main.pas isc_$begin_compilation (cc.a88k 0x0D9AB4, translator
   PD2): `for k := -1 to 32 do isc_literal_solutions[k] :=
   solution_ptr_t(well_known_literal(k))' over an array [-1..32]; the
   image steps a pointer (`lea (-4,A0),A2' from the array's address,
   `move.l A0,(4,A2)', `addq.l #4,A2', `dbf' from 33).  dpc: "a `for`
   loop stepping a pointer formed in place from a negative start (not
   seen, codegen-patterns 7.4) is not supported yet".  Rewrite: the loop
   from 0 to 33 with the index and argument less one, for the check.
   Reproducer:



46. **A routine longer than 32 KB: a `case' arm beyond a 16-bit table
   offset.**  isc_debug.pas isc_print_il_node (cc.a88k 0x0BD1DC, 0x168C0
   bytes, translator PE): a `case' of 153 kinds whose arms reach 92 KB
   past the jump table.  Rev 8.89 makes every table entry a 4-byte stub
   `jmp (-n,A5)' into a cell of the module's data holding `jmp abs.l'
   to the arm (docs/rev889-patterns.md 164).  dpc: "a `case` arm beyond
   the reach of a 16-bit table offset is not supported yet" (and, best
   effort, "a branch beyond the reach of a 16-bit displacement").  The
   gate does not meet it: the gap-4 rule drops the writes, and the
   routine compiles to 0x4B0C bytes.  With the writes compiled (gap 4
   fixed) a gap-25-style rule will be needed, leaving arms out of the
   check.  Reproducer:

       module g46;
       procedure q(a, b, c: integer32); options(val_param); extern;
       procedure p(k: integer);
       begin
         case k of
           1: begin
             q(1, 2, 3);   { ... repeated 3000 times }
             end;
           2: q(4, 5, 6);
           3: q(7, 8, 9);
           4: q(10, 11, 12);
           5: q(13, 14, 15);
         end;
       end;

47. **Module arrays begin on 8 bytes in Rev 8.89.**  The pass-1 action
    modules' cost tables are `array [0..16]' of bytes or words, 24 and
    40 bytes apart in the image (pattern 188); dpc lays module variables
    one after the other (an even boundary).  Worked around in the
    generated modules, no rewrite: the tables are declared `packed
    array [0..23] of 0..255' and `array [0..19] of integer' with 17
    initial values (the module's last table unpadded), which dpc lays
    out as the image does.  Reproducer:

       module m;
       var
         a: packed array [0..16] of 0..255 := [1, 16 of 0];
         b: array [0..16] of integer := [2, 16 of 0];
       procedure p; begin a[0] := b[0]; end;

    Rev 8.89: b at +24; dpc: b at +18 (and an unpacked `array of 0..255'
    gets 2 bytes an element: gap 37).

48. **`in' on a longword constant set with an enumerated element.**
    list_tree's print_top_node tests an assignment's operator (the word
    at +76, il.ins.pas's il_$aop_t of 38 values) against a set of 0..31
    held as a longword (`move.l #0x05F84006,D1; btst' after a range
    check against 31: cc.m68k print_top_node 0x083462, docs/questions.md
    92).  dpc takes an enumeration of fewer than 256 values for a byte
    element and refuses: "`in` on a constant set of a word or a
    longword with a byte element (no site, codegen-patterns 5.1) is not
    supported yet".  The same test on a 0..65535 word compiles.  The
    rewrite tests the operator as a word (lt_word_t) against the
    numbers.  Reproducer:

       module g48;
       type e_t = (e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, e10, e11, e12,
                   e13, e14, e15, e16, e17, e18, e19, e20, e21, e22, e23,
                   e24, e25, e26, e27, e28, e29, e30, e31, e32, e33, e34,
                   e35, e36, e37);
       var k: e_t; b: boolean;
       procedure p;
       begin
         b := (k <= e31) and (k in [e1..e2, e14, e19..e24, e26]);
       end;

    Fixed in dpc b9d77de (stable build, 2026-11-12): the element is
    checked against 31 and tested in the longword mask (`cmpi.w
    #0x1f; bhi; ...; move.l #0x5f84006,D2; btst D1,D2'), best effort
    with a warning; refused when the element contains a call.  The ten
    sites' rules are dropped; the six units pass the gate.

49. **A `[byte]' packed record's first boolean read as a word.**
    list_tree's node flags are `[byte] packed record rewritten, f6 ..
    f0: boolean end' followed by a byte (docs/questions.md 330: Rev
    8.89 gives a packed record at least 16 bits, the image's one-byte
    records take `[byte]', reference 3.15.5).  The image tests
    rewritten (bit 7) with `tst.b (A2); bpl' (print_tree_ref 0x07FA44,
    print_tree_exp 0x07FDF6, print_top_node 0x0838EE); dpc reads the
    word, `tst.w (A0); bpl', two bytes of a one-byte field (the same
    as for a 16-bit packed record of the 8 booleans and the byte, the
    form the views had before).  The other bits (`btst #6,(A0)') and
    stores (`bset #7,(A0)') are bytes; so is bit 7 of a `[byte] set of
    0..7' (`tst.b (A2)', print_basic_block 0x0857C2, as the image).
    It compiles (no rewrite); the code differs.  Reproducer:

       module g49;
       type
         fl_t = packed record
           rewritten: boolean;
           f6, f5, f4, f3, f2, f1, f0: boolean;
         end;
         n_t = record
           flags: [byte] fl_t;
           b1: char;
           kind: integer;
         end;
         p_t = ^n_t;
       var cnt: integer;
       procedure f(p: p_t);
       begin
         if p^.flags.rewritten then cnt := 1;
       end;

    Rev 8.89: `tst.b (A0); bpl'; dpc: `tst.w (A0); bpl'.

    Fixed in dpc 9e4f837 (stable, 2026-11-12): a `[byte]' packed
    record's bit 7 is `tst.b'; list_tree's five tests of it now read
    `tst.b (An)' as the image does.
50. **`x := x or e' for a boolean in memory: or'd in place.**  il_utils'
    il_utl_$count_vars ors two bits of a variable's +44 into a label's
    nlgoto and abnormal: `btst #0,(44,A2); sne D0; or.b D0,(75,A0)'
    (cc.m68k 0x07DC84, again for +74 at 0x07DC90), the right operand
    computed and or'd into the byte in memory, which is `q^.nlgoto :=
    q^.nlgoto or (...)' (docs/questions.md 331).  dpc loads the
    boolean first, ors in a register and stores it back: `move.b
    (75,A0),D0; ...; sne D1; or.b D1,D0; move.b D0,(75,A0)'.  It
    compiles (no rewrite); the code differs.  (dpc does the same for
    an integer field, `q^.w := q^.w + p^.w': `move.l (A0),D0; add.l
    (A1),D0; move.l D0,(A0)'; the image has 202 `add.w/add.l Dn,(d,An)'
    in cc.m68k, not looked at one by one.)  Reproducer:

       module g50;
       type
         n_t = record
           w: integer32;
           b0, b1: boolean;
           c: char;
         end;
         p_t = ^n_t;
       procedure f(p, q: p_t); options(val_param);
       begin
         q^.b1 := q^.b1 or (p^.w <> 0);
       end;
       procedure h(q: p_t; x: boolean); options(val_param);
       begin
         q^.b1 := q^.b1 or x;
       end;

    Rev 8.89 (by count_vars): f `tst.l (A0); sne D0; or.b D0,(5,A1)';
    dpc: `move.b (5,A0),D0; ...; tst.l (A0); sne D1; ...; or.b D1,D0;
    move.b D0,(5,A0)', h `move.b (5,A0),D0; or.b (12,A6),D0; move.b
    D0,(5,A0)'.
51. **A one-bit `&' test of a 0..65535 word: widened first.**  dpc
    widens an unsigned word to a longword before testing one of its
    bits with an integer mask, `clr.l D1; move.w D0,D1; btst #1,D1',
    and says so (best effort: "an unsigned word with an integer mask:
    `clr.l; move.w; btst` is not seen in compiled code", beads
    domain-pascal-kqa2, domain-pascal-9js).  A site for those beads:
    evaluation_order_function (cc.a88k 0x212450) zero-extends its
    legal for number_of_one_bits (`clr.l D5; move.w D4,D5', 0x2124CC,
    the widening of a 0..65535) but tests its bits in the word, `btst
    #1,D4' and `btst #0,D4; ...; btst #1,D4' (0x2124A6, 0x2124B4,
    0x2124BA), so if legal was a 0..65535, as the widening says, Rev
    8.89 tests such a word's bit without widening it (docs/questions.md
    342).  Retyping legal moved the call's argument to the image's
    form and the three tests away from it, so it is not retyped.  It
    compiles (no rewrite); the code differs.  Reproducer:

       module g51;
       type
         w_t = 0..65535;
       var cnt: integer;
       procedure f(legal: w_t); options(val_param);
       begin
         if (legal & 2) <> 0 then cnt := 2;
       end;

    Rev 8.89 (by evaluation_order_function): `move.w (8,A6),D0; btst
    #1,D0'; dpc: `move.w (8,A6),D0; clr.l D1; move.w D0,D1; btst
    #1,D1' (an integer legal gives the image's form).

    Fixed in dpc 359a91c (stable, 2026-11-13): the bit is tested in the
    word.  legal is now an isc_eval_orders_t (0..65535):
    evaluation_order_function's call gets the image's `clr.l; move.w'
    (0x2124CC) and its three tests stay `btst' on the word; the seven
    generated callers compile the same.

52. **A `[byte]' field narrower than its byte in a packed record.**
    `class: [byte] 0..31' in a packed record is refused ("a packed
    record field whose size attribute gives other bits than ref 3.10.7
    Table 3-3 does").  Ref 3.15.5, p. 3-61: a size attribute can specify
    more bits than the minimum, and all of them then hold the value.
    The image has such a field, the class (0..16) of an alias descriptor
    (alias.ins.pas's alias_$desc_t, +18):
    - it shares a packed word with the flags at +19: build_alias_desc
      clears the class and a flag with one `andi.w #0x00F7,(18,A3)'
      (cc.m68k 0x07452E) and five flags with `andi.w #0xFF43,(18,A3)'
      (0x0744F6);
    - it fills its byte: that mask clears all eight bits, and it is read
      with no mask;
    - its type lies within 0..31: `clr.w D0; move.b (18,A2),D0; btst
      D0,D1' (cc.a88k 0x2534E6 and on, the set 16#FFFE) has no range
      check.
    The instruction class in instr_attr_t (backend.ins.pas, +7) is such
    a field too.  Fixed in dpc fe5e254 (stable f966c1d, 2026-12-18);
    both records are written so.  Reproducer:

       module g52;
       type
         d_t = packed record
           class: [byte] 0..31;
           f7, f6, f5, f4, f3, f2, f1, f0: boolean;
         end;
       procedure p(var d: d_t);
       begin
         if d.class in [1..15] then d.f7 := true;
       end;

53. **A byte in memory compared with a constant: widened first.**  Rev
    8.89 compares in place, `cmpi.b #19,(7,A2,D0.w)'; dpc does for a
    char, but loads a subrange's byte into a cleared register and
    compares a word (`clr.w D0; move.b (A0),D0; cmpi.w #11,D0'), for
    [byte] 0..31 as for 0..255.  In named
    routines the originals compare in place and widen: cc.a88k (from
    0x1D0000) 270 and 66, cc.m68k (0x060000..0x137FFF) 58 and 3.  (The
    1425 first given here took in 1088 outside any named routine.)
    The declaration decides (domain-pascal): a field of a [byte] type is
    compared in place, one of a word's type that a packed record makes a
    byte (0..255 without [byte]) is widened; the layout is the same.  So
    the image tells which to write.  An operand's first byte is both: as
    its number (num, against 1..3) it is widened, as a register's (reg,
    against 30 and 31) compared in place, hence two names in opnd_hdr_t.
    `ord(f) = 3' widens f: the source compares the field, or a char with
    chr(3).  In domain-pascal it is domain-pascal-j1uy, fixed in dpc
    e2b9b3d (stable 04103a2, 2026-12-18) under --compiler-revision=8.89.

54. **Adjacent booleans of a packed record cleared one by one.**
    Consecutive assignments of false (and of 0 to the byte beside them)
    are one `andi.w' on the word in Rev 8.89: the two sites of entry 52.
    dpc has five `bclr', and `clr.b; bclr'.  A true beside a false is
    not merged: `bset #7; bclr #6' at 0x074516.  Seen in
    build_alias_desc only, not searched for elsewhere.  Compiles; the
    code differs.

55. **An enumeration in memory tested in a set: read twice.**  When the
    enumeration reaches past the set's longword (il_$aop_t, 38 members,
    in a statement's word at +76), dpc compares the field in memory and
    loads it again: `cmpi.w #31,(76,A0); bhi.s; clr.l D0; ...; move.w
    (76,A0),D0; btst D0,D1; beq.s'.  Rev 8.89 loads it once, as dpc does
    for 0..37 or an integer: `move.w (76,A3),D1; moveq #31,D2; cmp.w
    D1,D2; bcs.s; move.l #2013265920,D2; btst D1,D2' (opt_livevar's
    assign_elim, cc.m68k 0x0D744E; the same in opt_main 0x0DD0F2,
    opt_general 0x0D671A, opt_reachdef 0x0E2FF0, opt_assign 0x0D39D2,
    commit_top_node 0x0760B4).  add_node's and kfold's also load once,
    but compare a longword (`clr.l D2; move.w (8,A1),D2; moveq #31,D3;
    cmp.l D2,D3', 0x0A2FA0).  22 sites of ours in each program have
    dpc's form (dpc 7926d9c).  Compiles, and the code is right; it
    differs.  Reproducer: `if s^.op in [a27..a30]' with op of an
    enumeration a0..a37, against the same with op: 0..37 and [27..30].
    Fixed in dpc fe5e254 (stable f966c1d, 2026-12-18).

56. **Not a gap: an opcode tested for a range is `in_range'.**  Where
    final.pas tested a cell's op (+48, up to 505) with `in [lo..hi]',
    the image has no set: `clr.l D0; move.w (48,A2),D0; subi.l #9,D0;
    cmpi.l #2,D0; bhi.s' (final_$is_int_load, cc.m68k 0x109236).  That is
    `in_range(t(c^.op))' with t = 9..11 (ref p. 4-104; found by
    domain-pascal), and for a range from 0 `cmpi.w #2; bhi'.  The
    image's ranges are those of our sources, routine by routine, in 16
    routines of final and in outbin's genfpinst, which now use it
    (reversecond 0.143 to 0.537).  Where the image branches after each
    range (`bls' to the common target, the last `bhi') the source has
    `or else' or `and then'.  Still different: the image loads an opcode
    tested for several ranges once (reversecond, 0x10B89A), dpc for
    each; domain-pascal has that as domain-pascal-yyh0.

57. **A constant in a register compared with a register: operands the
    other way.**  Since dpc 0796a4b a constant compared several times is
    loaded once.  When the other side is in a register too, dpc writes
    `cmp.w D1,D0' with the constant in D0; Rev 8.89 writes `cmp.w D0,D1',
    the tested object as the destination (opt_main's makedindex, cc.m68k
    0x0DD18C and 0x0DD1D2).  Register compares with a constant loaded in
    the same run of code, both images: the object is the destination 128
    times; the constant is in the bound check of a set test (`moveq
    #31,D2; cmp.w D1,D2; bcs', 154 times) and in a `max' (0x251FCA in
    cc.a88k).  Compiles, and the code is right; it differs.
    Fixed in dpc 15a2e7c (stable, 2026-12-19).

58. **A signed field of a packed record, read into a longword.**  dpc
    (a best effort by its own warning: no site was known) has `move.l
    #0xFFFF00,D0; and.l (42,A0),D0; lsr.l #8,D0; ext.l D0'; Rev 8.89
    `move.l (42,A2),D0; lsl.l #8,D0; swap D0; ext.l D0' (list_tree's
    sanity_check_countdown, cc.m68k 0x085E70, cc.a88k the same; one
    site, a -32768..32767 at bit 8 of the longword).  Compiles, and the
    code is right; it differs.

59. **A byte field written as two bytes (wrong output).**  `write(r.n:1)'
    of a field `n: [byte] 0..255' passes the byte's own address with
    16#0A60, an integer of two bytes: n and the byte after it are printed
    as one number.  Rev 8.89 widens it, `clr.l D0; move.b (78,A2),D0;
    move.l D0,(-16,A6); pea (-16,A6)', 16#0A79 (solution_to_string,
    cc.a88k 0x21A2F4).  In every mode of dpc up to 15a2e7c;
    domain-pascal-cbm2.  **Fixed in f084982**; lir_$build_operand's
    way round it (two integer32 locals) dropped.

60. **An integer literal written.**  `write(0:5)' stores a word in the
    frame and passes 16#0A60; Rev 8.89 passes the address of a longword
    in the code with 16#0A79 (9 of 9, each the literal 0 with a width:
    cc.m68k 0x097268, cc.a88k 0x20B438 and seven more).  The output is
    the same.  domain-pascal-v0qn.  **Fixed in f084982.**

61. **Identical case arms merged.**  dpc gives arms (and `if' branches)
    with the same instructions one copy; Rev 8.89 leaves those without a
    call apart (opt_strength's fetch_uc, cc.m68k 0x0EA276, four times
    `move.w (16,A0),D0; bra'; opt_inline's set_address_exposed;
    isc_user_routines' il_node_has_integer_value, cc.a88k 0x21224E).
    Groups of identical arms kept, both images against ours: without a
    call 510 and 33, with one 54 and 46 (dpc 94ea7de).
    domain-pascal-qlz1.  The code is right; it differs.  **Fixed in
    f084982**, which shows the arms our sources repeat where the image
    has one (rev889-patterns.md 212).  Shared tails
    with a call: rev889-patterns.md 23, 78, 172.

62. **A longword variable that indexes by its low word.**
    isc_user_routines_30c (isc_to_lir; +0x30C) is counted as a longword
    (`addq.l #1', cc.a88k 0x209746) and indexes arrays of 16 longwords
    by its low word (`move.w 0x48110E,D0; lsl.w #2', 0x20975E), at every
    index in the unit.  It is `[long] 0..16' (domain-pascal's reading): a
    longword whose range says the index fits a word.  **Accepted
    since 116965b**, in stable with 1893a20; the other cells of the kind
    are in rev889-patterns.md 230.

63. **A longword expression passed or assigned to a word is computed in
    words.**  `take(n * 4)' with n an integer32 and the parameter an
    integer value: the image reads n's low word and multiplies that
    (`move.w (11834,A5),D0; lsl.w #2; move.w D0,-(SP)', cc.a88k
    0x25C114; two variables by `muls.w', 0x25C1AC; `addq.w #1; lsl.w
    #2', 0x25CC8C), and so for an assignment (0x22CB1A).  dpc computes
    the longword (`move.l; lsl.l #2', M$MIS$LLL for two variables) and
    takes its low word.  Where an image does push the low word of a
    longword sum, the source has a longword variable for it: a size
    worked out before the allocation (lir_$opt_new_instruction, 0x243C82;
    build_fan_in_seq_instr, 0x25C282; copy_instr_template_to_bb,
    0x285FC0).  A right shift in the expression, or a mask over 127,
    keeps all of it a longword (domain-pascal's finding).  Sites: oli
    (excess_register_pressure, build_bookkeeping_structures,
    build_final_lr_in_col_list, add_reduction_partial_sums), dbg_life's
    write_spilled_var and read_spilled_var, c_syntax's init_with_string
    (cc.m68k 0x064A58).  domain-pascal-1uj8.  **Fixed in 1893a20.**

64. **Set operations on sets of different sizes.**  An instruction
    operand's restrictions are a one-byte set (rrp$opnd_set_t, the low
    eight elements of rrp$t), a live range's and a lifetime segment's a
    word set of the same type, and the source adds and intersects one
    with the other: `clr.w D5; move.b (1,A0),D5; or.w D5,(A2)' (cc.a88k
    0x27D194), with `andi.w #3' for a part (0x22A5C8), and the other way
    `moveq #3,D0; and.b (1,A0),D0; or.b D0,(33,A2)', which takes the
    word set's low byte (0x22A5D4).  dpc refuses: `a set operation on
    sets of 2 and 1 bytes is not supported yet'.  Until it takes them
    the mixed places keep their casts (integer(l^.rrp), rrp$set_t(...)
    and opnd_bytes_ptr_t's byte).  domain-pascal-gme0.  **Fixed in
    8156335.**  A word set's part into a byte set is two
    statements, `b := b - [0, 1]; b := b + w * [0, 1]'.

65. **A sum of a small range compared with a constant.**  The listing's
    line (list_tree, A5+24) is a length word, 0..256, and 256
    characters.  The images compare `length + 1 >= 256' unsigned,
    `clr.l D0; move.w (24,A5),D0; addq.l #1,D0; cmpi.l #256,D0; bcs'
    (print_char, cc.m68k 0x07E906, cc.a88k 0x0802E6; print_2_chars,
    print_3_chars), and index the characters as a word; dpc compared it
    signed, `blt'.  (First reported as an index width for a length of
    0..65535: the range is what explains both.)  domain-pascal-4cqm.
    **Fixed in 8156335**; print_char is then identical.

66. **A signed loop to an unsigned limit, from a computed start.**  `for i
    := last_node + 2 to il_126', i and last_node integer and il_126
    0..65535: the image subtracts words, `move.w il_126,D0; sub.w D3,D0;
    bmi' (print_tree_ref, cc.m68k 0x07F9C4); dpc extended both and
    subtracted longwords, `sub.l D2,D3; blt'.  The guard goes by the
    index's type alone.  domain-pascal-741l.  **Fixed in 8156335.**

67. **A set in a register gets elements added in a copy.**  `r := r +
    [24]', r a local set held in a register: the image does it in place,
    `ori.l #16777216,D2' (registers_consumed_by_tree_operator, cc.m68k
    0x0EC76C, and eleven more there; def_blk_skeleton 0x0486BE; get_options
    0x0614B2); dpc copies, `move.l D3,D0; ori.l #2,D0; move.l D0,D3',
    for a word set too.  Taking elements away is in place already
    (`andi.w #-0x201,D3').  domain-pascal-061i.
    **Fixed in 8156335.**  Test: scratch repro-narrow/rs21.pas, rsw.pas.

68. **A set of 21 elements in a packed record, changed and stored back.**
    `s := s - [11] + [10]' of the top 21 bits of a longword
    (def_blk_skeleton, cc.m68k 0x0489BC): the image adds within the word
    it has just masked, `andi.w #-2049,D0; ori.w #1024,D0' (dpc `ori.l
    #0x400'), and shifts the set into place without masking it, `lsl.l
    #8; clr.l D1; lsl.l #3; or.l D0,D1; andi.l #2047,(374,A3); or.l
    D1,(374,A3)' (dpc adds `andi.l #-0x800,D0'): the shift leaves no bits
    below.  The same for a value made elsewhere (0x04887C, 0x048980).
    domain-pascal-18um.  **Fixed in 8156335**, but for one
    `clr.l D1' that two branches share in the image and dpc writes in
    each.

69. **A constant offset that takes an index past 16 bits.**  In an array
    of characters the images index `line[i]', i integer, as a word,
    `(-1,A0,D2.w)', but `line[i - 1]' and `line[i + 1]' as a longword,
    `move.w D2,D0; ext.l D0; move.b D4,(-2,A0,D0.l)'
    (get_decommented_line, cc.m68k 0x0570A2): the sum's range no longer
    fits a word.  dpc folds the offset into the displacement and keeps
    the word.  Ten places in cc.m68k and none against (extract_params,
    queue_error, str_locate_c_id, mu_$compress_macro, do_ansi_defs,
    unix_put_obj_name, put_name in coff_syms, set_name in cargs).  A
    small range with an offset that fits stays a word: the expression
    stack's entry below its top, `(-128,A0,D0.w)' (0x0504A8).  An
    unsigned range from 0 goes below it, less one: std_$append_integer
    (0x0734C4) has `clr.l D5; move.w D4,D5; move.b
    (0,A1,D5.l),(1,A1,D4.w)', so its index is 0..n (domain-pascal's
    reading; 0..255 here).  domain-pascal-1kyph.  **Fixed in
    8156335.**  Test: scratch for-t21/ixo.pas.

70. **A set test that covers the operand's type needs no range check.**
    `kind in [...]' with a set constant of more than a longword: where
    the constant's size, rounded up to words, reaches the type's last
    value, the image tests the bit directly, `move.w #239,D0; move.w
    (2,A0),D1; lea set(PC),A1; sub.w D1,D0; lsr.w #3,D0; btst
    D1,(0,A1,D0.w)' (assert_is_top_level_statement, cc.m68k 0x0DAEA0 on);
    a shorter constant has the check, and its `lea' after it: `sub.w;
    bcs; lsr.w; lea; btst' (moveinvariants 0x0D9A30 on).  dpc checks in
    both.  No site is against it: of the 237 node kinds, bound 239 is
    bare in all 31 tests of the two images, 159 to 223 checked in all
    the rest; of the 90 operators, 95 is bare in all 9, 47 to 79
    checked.  dpc has the rule for a set of one longword and for a set
    variable.  **Fixed in
    8156335.**  Test: scratch for-t21/setg.pas.

71. **A shared tail ends at the last label in it.**  Two arms that end in
    the same statements get one copy of them, but where the alike part
    has a branch inside it (a division's rounding, an `if'), dpc shares
    only what follows the last label and keeps the rest twice.  The
    images share all of it: gen_unwind's write_unwind_info_rec, kind 2
    into kind 0 (cc.m68k 0x07AFE0 `bra.s 0x07AFF6', 350 bytes with seven
    labels in them); cg_addr's address, the nodes 138 and 143 running
    into 137's arm (0x0F1E70, with a call).  For a tail without a
    branch, kind 3 into kind 1 of the same routine (0x07B1B4), dpc does
    the same as the image.  Test: scratch for-t21/tail.pas.
    domain-pascal-dl92m.

72. **The multiplication after an unsigned division is unsigned too, and
    a word's remainder by a variable is a call.**  (a) `(offset div
    page_size) * page_size' with page_size 0..2147483647: dpc calls
    M$DIU$LLL and then M$MIS$LLL, the image M$MIU$LLL (obj_$put cc.m68k
    0x088CF6, obj_$get); also `(il_124 + 1) * (opt_last_block + 1)' of
    two unsigned words (compute_dominator_matrix).  (b) Not a gap: math_mod's
    `ext.l' and M$OIS$WLW (0x052F08), where `a mod b' of two integers
    gives `divs.w D0,D2', is a longword local for a (domain-pascal's
    reading; the source has it since).  Test: scratch for-t21/uns.pas.
    (c) One site: a longword times a 0..65535 is M$MIS$LLW with the word
    as it is (agg_assign_proc's `cnt * unit', cc.m68k 0x0F3AD2, unit
    zero-extended elsewhere); dpc extends it and calls M$MIS$LLL.

73. **No frame for a leaf that keeps nothing.**  dpc gives every routine
    a `link.w' and `unlk' (290 of ours against none in the images).  A
    routine that calls nothing, saves no register and has no local in
    memory has neither (nested ones too, entry 107): it reads its
    parameters at (4,SP) up.  Exact in cc.a88k: 162 without, 448 with.
    mmt's zero, 0x251DEA: `move.l (8,SP),D0; movea.l (4,SP),A0; beq;
    addq.l #3,D0; lsr.l #2,D0; clr.l (A0)+; subq.l #1,D0; bne; rts'.
    Both parameters are loaded at the top in the registers they work in,
    the last first.  Test: scratch for-t21/frame73.pas.

74. **A longword divided by a small constant is a call.**  `(p - q) div
    524' into an integer: dpc `divs.w #524,D0', the image M$DIS$LLW
    (mu_$free_tle, cc.m68k 0x059A9C).  Every `divs.w' by a constant in
    both images (10 and 8) divides a word extended with `ext.l'.
    Test: scratch for-t21/mulc.pas, m2.
    domain-pascal-cex6e.  **Fixed in 3801b641** (mu_$free_tle 0.707 to
    0.753).

75. **A longword times a constant is shifts and adds, always.**  No call
    of M$MIS or M$MIU in either image has a constant operand.  First the
    power of two, then the odd part from its lowest bit, a copy shifted
    on by the distance to the next bit; three or more ones in a row are
    one subtraction and one addition.  Seen: 3, 5, 7 (neg; lsl 3; add),
    9, 13 (lsl 2; add; add x,x; add), 15, 17, 63, 65, 131 (1 + 2 + 128),
    and 163808 = 32 * 5119 (lsl 5; copy; neg; lsl 8; lsl 2; add; lsl 2;
    add: -1 + 1024 + 4096, init_data cc.m68k 0x099E60); 26 is add x,x
    and then 13 (at_call_conv, cc.a88k 0x0B4B4A).  dpc calls M$MIS$LLL
    and M$MIS$LLW for the last two.  Test: mulc.pas, m1 and m4.
    domain-pascal-sahm1.

76. **`s + [n]' and `s - [n]' of a set of 256 build the set of one.**
    The image clears a 32-byte temporary in a loop (`moveq #7,D; clr.l
    (A)+; dbf'), tests the range when n is an integer (`move.w #255,D1;
    sub.w D0,D1; bcs'), sets the bit and then merges eight longwords in
    a second loop (`move.l (A)+,D1; not.l D1; and.l D1,(A')+; dbf', or
    `or.l').  dpc sets or clears the bit in place, without the test.
    23 sites in cc.m68k: mu_$alloc_tle, mu_$free_tle, buildsets,
    walk_tree, markuses, propagate, reviseuses and others.  Test:
    mulc.pas, m2 and m3 (m3's eight longwords are unrolled, not a loop).
    The same with a constant member and a smaller set: the parser's
    `s + [c]' of a set of 0..111 (14 bytes) is a union with the whole
    constant set in a loop (three longwords by `dbf', then the word)
    into a temporary, and then a copy (bit_and_expr, cc.m68k 0x052760);
    dpc copies and then does one `bset'.  34 routines of c_expr_syn and
    c_syntax.
    domain-pascal-4ndb9.

77. **An assignment leaves out a record's trailing pad.**  c_exp_t is 62
    bytes of fields in 64 (aligned on 4): the image copies fifteen
    longwords and a word, three longwords a pass (27 sites, e.g.
    swap_top cc.m68k 0x04BD74); dpc's `[aligned(2)] record' copies
    sixteen longwords.  Test: scratch for-t21/stride_aligned2.pas.
    domain-pascal-1m05y.

78. **Blank fills and literals.**  (a) The blanks that fill up a string go
    in passes of two to four longwords as copies do: 1023 longwords are
    3 x 341, 255 3 x 85, 252 4 x 63, 59 2 x 29 + 1, 31 2 x 15 + 1, 7 2 x
    3 + 1, 6 3 x 2 (set_name cc.m68k 0x0B2610, build_my_name_string
    0x0B4734); dpc one at a time.  (b) A literal of 5 to 8 longwords is
    copied in line (init_lex 0x0535CE: six and a word); dpc uses a loop
    of single longwords.
    domain-pascal-6fgdg.

79. **A character array reached through a pointer is copied by
    longwords.**  dpc copies `q^ := p^', `l := p^.name' and `[aligned(1)]'
    arrays a byte at a time.  The image does so only where one side is a
    parameter by address or another module's variable (cc.m68k 0x05A610
    addarg, 0x05A978 preprocess, 0x0887CA obj_$get_my_obj_info); through
    a pointer it takes longwords (open_include 0x054A80, preprocess
    0x05ACAC, search_apollo_section_tables, inlib_read_obj_inlib).
    Test: scratch for-t21/chcopy.pas.
    domain-pascal-tsb8n.

80. **A run of constant stores longer than 8 bytes is a block.**
    Consecutive statements that store constants to adjacent memory, in
    ascending order: up to 8 bytes they stay separate stores (44 runs in
    cc.m68k); beyond that, with a value other than 0, the bytes are a
    literal copied by `lea literal,A; lea dest,A; move.l (A)+,(A)+ ...'
    (all but one of the runs in cc.m68k: type_exp 12 bytes 0x045C64,
    def_enum_list 16 0x04736C, init_graph 20 0x0C7412, output_data_info
    24 0x09E508, process_statements 28 0x092E4E; cc.a88k
    clear_literal_pool 48 0x21E768).  Trailing zeros stay out of the
    block (init_graph's next three fields are `clr's) and so does a
    byte at its end (process_statements' boolean).  All zero: from 14
    bytes `lea dest,A; clr.l (A)+ ...'; 12 both ways.  The exception:
    initialize_legal_specs 0x060B46, ten words.  dpc with
    `--merge-constant-stores' joins two words and no more.  89 such
    runs in 53 of our routines.  Test: scratch for-t21/mcs.pas.
    domain-pascal-2gdjs.
    **Fixed in 33905102**, and the zero runs, domain-pascal-01i9j
    (nil_out_dispinfo identical).  It joins some 12-byte zero runs the
    image keeps apart (obj_$map, stack_operand).

81. **A varying string passed by value is copied by its length.**  The
    callee's copy of a `varying [1024] of char' value parameter is the
    loop of gap 1's assignment: `move.w (A),D; addq.w #2,D; lsr.w #2,D;
    move.l (A)+,(A)+; dbf' (addarg, cc.m68k 0x05A5C0, cc.a88k 0x05A840);
    dpc copies all 1030 bytes.  Its assignment is right.  Test: scratch
    for-t21/vvarying.pas (byvalue, byassign).
    domain-pascal-274pr.

82. **`ord' of a boolean in a register.**  The images shift the sign
    bit down and widen: `lsr.b #7,Dm; clr.l Dn; move.b Dm,Dn'
    (at_call_conv 0x0B46B6, cc.m68k 0x047EBE; 13 more in cc.m68k), as
    for a boolean stored in a field.  dpc: `ext.w; andi.w #1; ext.l'.
    No `andi #1' of a boolean is in either image.  58 places of ours,
    nearly all in cc.a88k (call_conv 15, lir_main 13, asm 11).  Test:
    scratch for-t21/ordb.pas.
    domain-pascal-6zsaq.

83. **A set variable in a register updated by way of another.**
    `f := f - [18, 27] + [29]' with f in D2: the images do it in place
    (`andi.l #,D2; ori.l #,D2', lir_utils_$add_memory_home 0x24D192;
    `ori.l #,D2', sym_$initialize_this_local_symbol 0x27A7EE); dpc:
    `move.l D2,D0; andi.l; ori.l; move.l D0,D2'.  Neither image has the
    form with the two moves; our output has it 65 times (get_options,
    merge_attribs_natural, ra_$initialize_lr).  As integers, with `&'
    and `!', dpc works in place.  One operation stays in place in the
    test, scratch for-t21/setreg.pas, but not in those routines.
    domain-pascal-4flwg.

84. **Several elements put in or taken out of a packed set in memory.**
    `outputs := outputs + [1, 2, 5]', a 7-bit set in bits 7..1 of a
    byte: the images or the shifted mask into it (`moveq #76,D; or.b
    D,(7202,A2)', parse_options 0x0B6F6C; `- [0, 1, 2]' `moveq #-15,D;
    and.b D,(7202,A2)', 0x0B7C0C).  dpc does so for one element
    (`bset', `bclr') but loads, shifts, masks and inserts the field for
    more.  Five places in parse_options, at most five elsewhere.  Test:
    scratch for-t21/packset.pas.
    domain-pascal-xie4f.

85. **A mask that clears bits of the low byte only.**  `(i + 7) & (-8)',
    a longword in a register: the images mask the byte, `addq.l #7,D0;
    andi.b #-8,D0' (emit_literal_pool, cc.a88k 0x21E434), -2 and -4
    alike (0x21E494, 0x21E4A0); dpc `andi.l #-8,D0', though it has the
    word form where the mask clears bits of the low word.  cc.m68k has
    no such `andi.l' of a data register, our output 23; cc.a88k's nine
    are all differences of sets of 32 (get_token_for_call,
    ra_$spill_lr), so the rule is for integers.  Test: scratch
    for-t21/andb.pas.  **Fixed in 3801b641** (emit_literal_pool 0.482
    to 0.563).

86. **A constant set added to a wide set goes in by a loop.**  `s :=
    follow + [...]' and `stat(follow + [...])', follow a set of 112
    elements: the images keep the constant as a literal after the
    routine and work a longword at a time into a temporary, `lea
    lit(PC),A1; lea (-72,A6),A3; moveq #2,D1; move.l (A1)+,D0; or.l
    (A0)+,D0; move.l D0,(A3)+; dbf; move.w (A1)+,D0; or.w (A0)+,D0;
    move.w D0,(A3)+' (do_while_stat, cc.m68k 0x065E1A), for one element
    too (`[ctk_lparen]', 0x065E62); an assignment then copies the
    temporary (switch_stat, 0x065A36).  52 places in each image, and 4
    with `and.l' for elements taken away or an intersection
    (unary_expr 0x0518AE, floatop 0x10FE00).  dpc copies the set and
    sets the bits one by one, up to 35 `bset's.  A set with one element
    put into itself is a `bset' in the images as well (data_init
    0x063D8C).  Test: scratch for-t21/bigset.pas.

87. **One bit changed in an indexed byte.**  `buf[i] := chr(xor(ord(
    buf[i]), 16#20))', buf a local array: the image has `bchg
    #5,(-25,A6,D1.l)' (lst_$display_code_cell, cc.a88k 0x250F7E, the
    only site); dpc loads the byte, `eori.w #32' and stores it.  For a
    field at a fixed offset dpc has the `bchg'.  Test: scratch
    for-t21/bchg2.pas.

88. **A longword shifted by 16 or more goes through `swap'.**  The
    images shift right by 16 with `clr.w D2; swap D2' (arith, cc.m68k
    0x075416; get_memory_loc, cc.a88k 0x0AA8D6; asm 0x220B1A), by 20
    with `lsr.l #4' after it (floating_token 0x09A6A8), by 30 with
    `lsr.l #8; lsr.l #6' (check_register_conflicts 0x261538); left by 16
    with `swap D0; clr.w D0' (get_const_rep 0x0AC6B8), by 24 with `lsl.l
    #8' after it; and signed, the low word or byte extended, `swap;
    clr.w; swap; ext.l' and `swap; clr.w; lsl.l #8; swap; ext.l; asr.l
    #8' (sign_extend 0x212E1E).  No place has two shifts by 8.  dpc
    writes `lsr.l #8' twice or three times.  Two places, both the carry
    in arith's add_middle (0x075324, 0x07533C), have `moveq #16,D2;
    lsr.l D2,D1': read as `div 65536' of an unsigned longword, since the
    shift of another operand in the same expression is a `swap'.  Test:
    scratch for-t21/sh16.pas.

89. **A low-word mask into another register is a zero-extending move.**
    `(v & 16#FFFF) = 0', v a longword kept in D5: `clr.l D1; move.w
    D5,D1; tst.l D1' (asm, cc.a88k 0x220A9C, 0x220ADC, 0x220B10); `(m &
    16#FFFF) + w' in arith's add_middle (cc.m68k 0x075318).  dpc:
    `move.l D5,D1; andi.l #65535,D1'.  The images have `andi.l #65535'
    only in place, on the register the value was in (19 in cc.a88k, all
    of them).  Test: scratch for-t21/and1.pas, sh16.pas's manner.

90. **A field already masked is masked again.**  A 16-bit field in bits
    8..23 used as an index: the images `move.l #16776960,D0; and.l
    (42,A1),D0; lsr.l #8,D0; lsl.l #2,D0' (add_cse_ranges, cc.m68k
    0x0C7814); dpc puts `andi.l #65535,D0' after the `lsr.l'.  Nine of
    ours in add_cse_ranges and add_range, and in opt_strength,
    opt_loop, opt_livevar, some 25 in all; the images have none.

91. **A small unsigned number times a constant, in a longword sum.**
    `integer32(op) - 32 - op^.h.num * 12', num 0..255: the product fits
    a word and the images form it in words, then zero-extend it, `clr.w
    D0; move.b (A3),D0; lsl.w #2,D0; move.w D0,D1; add.w D1,D1; add.w
    D1,D0; clr.l D1; move.w D0,D1; ...; subi.l #32,D2; sub.l D1,D2'
    (ra_$assign_registers, cc.a88k 0x26CA02): all 53 places, in 20
    units.  dpc widens the byte first, `andi.l #65535,D0; lsl.l #2; ...
    add.l'; for `32 + num * 12' it does form the product in words, but
    extends it signed, `ext.l'.  Test: scratch for-t21/wmul.pas.

92. **A signed `[byte]' field is compared as a byte.**  The images never
    compare a signed byte: every one is loaded and widened, `move.b
    (294,A0),D0; move.b (294,A1),D1; ext.w D0; ext.w D1; cmp.w'
    (delete_unreferenced_blocks, cc.a88k 0x0B30BC), against 0 `move.b;
    ext.w; ble' (88 such loads in cc.a88k), equality too
    (instrs_are_identical 0x261B7E); no `cmp.b' there has a signed
    branch, and unsigned bytes are compared in bytes.  dpc does this for
    a -128..127 field of a packed record; for a `[byte] -128..127' field
    it writes `cmp.b' and `tst.b'.  Test: scratch for-t21/sbyte.pas.

93. **A local passed by reference still lives in a register.**  The
    images keep such a local in a data or address register, store it in
    its own frame slot before the pushes of a call that takes its
    address, and go on using the register.
    - An `in' argument: the store only.  obj_$open_r (cc.a88k
      0x08B65E), s in D2: `move.w D2,(-18,A6); pea (A3); pea (8,A2); pea
      (-18,A6); jsr' at 0x08B71E, the same store again at 0x08B762,
      0x08B79E and 0x08B7D2 though the slot already has the value, and
      `move.w D2,(32,A2)' between them.  dmp_$memory_usage (0x23474A)
      stores two, `move.l D3,(-8,A6); move.l D4,(-4,A6)', then pushes
      both addresses, then compares D4.
    - A `var' argument: the store, and the register loaded again after
      the call.  call_or_svc_argument_register's cnt in
      lir_$emit_call_or_svc (0x247FFC): `move.l D2,(-12,A6); ...; pea
      (-12,A6); ...; bsr; lea (16,SP),SP; move.l A0,(-20,A6); move.l
      (-12,A6),D2'; a pointer in A2, tr_utils' adjust_hammock_contents
      (0x27FFAE .. 0x27FFC0).
    In cc.a88k 79 locals in 58 routines are stored so at two places or
    more, 280 places together, and some 50 are loaded again after a
    `var' argument.  A few locals with many such uses stay in memory
    (emit_addr_con's sym, 0x09C462); what decides is not known.  dpc
    keeps every local that is passed by reference in memory throughout,
    and a pointer is then loaded again at each use.  Test: scratch
    for-t21/inreg2.pas.

94. **The address of an element whose array is reached through memory
    is formed once.**  Where the array's base is itself loaded, the
    images form base plus scaled index once and reach every reference
    through it, until a store could have changed the base.
    - elim_chains (cc.a88k 0x2A4314): the cell `d^.vars^[k]', `movea.l
      (22,A1),A0; lea (0,A0,D2.w),A2', kept in the frame and used for
      four references, each loading the pointer `(-4,A2)' again; after
      the stores, at 0x2A4372, base and address are formed anew.  So it
      is no `with', which would keep the pointer.
    - assert_is_predecessor (0x2A88BC): the cell of `il_11c^[a]', kept
      in A2 over the loop and its call.
    Not a gap, and first listed here as one: `lea (0,A0,D0.l),A2' over a
    base in a register.  That is a `with', and dpc has it; direct
    references then keep only the scaled index, `(58,A2,D2.l)', some
    forty times in at_call_conv (0x0B55CC .. 0x0B571C), as dpc does
    (rev889-patterns 239, scratch for-t21/keepidx.pas).  Most of the
    places this entry gave were that.

95. **A value parameter that the routine assigns is kept in memory.**
    set_end_pc (cc.a88k 0x22346A) walks up from its parameter: `movea.l
    (4,SP),A0; bra; ...; cmpa.l (104,A5),A0; beq; movea.l (8,A0),A0;
    cmpa.w #0,A0; bne', no frame at all, so no local copy either.  dpc
    works in the parameter's slot, `movea.l (8,A6),A0' before each use
    and `move.l (8,A0),(8,A6)' to assign.  140 of our routines for
    cc.a88k store into a parameter's slot so; the images do it in 16 of
    them, the larger ones (add_tn, lir_$build_operand), and keep a
    register in the other 124.  A parameter in a register passed on by
    reference is stored in its own slot first, as a local is (entry 93):
    mrh_$alloc, `move.w D2,(12,A6)' at 0x0896D6.  Test: scratch
    for-t21/valasg.pas.

96. **`in' with a constant set of up to four elements is a compare
    chain.**  The images load the value once and compare it with each
    element, not in the order of any source: ascending with the last
    two exchanged.  `t^.kind in [80..82]' is `move.w (2,A0),D0; cmpi.w
    #80; beq then; cmpi.w #82; beq then; cmpi.w #81; bne else'
    (do_coerce, cc.a88k 0x04C1F8); [105, 107, 108, 167] is compared as
    105, 107, 167, 108 (number_coff_syms 0x0A84D0), [6, 7, 8, 12] as 6,
    7, 12, 8 (assign 0x09230A), [12, 23, 24, 40] as 12, 23, 40, 24
    (test_ne_zero 0x04FD5E, a loop's test).
    - Conditions that are one such chain and end in `bne': of three
      elements 68 of 86 in cc.a88k and 89 of 111 in cc.m68k have that
      order, of four 63 of 67 and 69 of 76.  The others are in the order
      of some `or else' chain.  With two, the larger comes first in 190
      of 299 and 272 of 381.
    - Of some 1100 `btst' on a constant set in the two images none has
      fewer than four elements.  Those with four are one set, [0, 24,
      32, 33] (nineteen, cc.m68k: prvcc 0x108BD8), and one other,
      [23, 24, 35, 36] (print_top_node, cc.a88k 0x085924); [1, 2, 34,
      35] and [9, 10, 12, 32] are chains.  Five and more are `btst'.
    - The nineteen are every use of that set, in final, instr_reorder
      and outbin: a named constant, which is tested by its bits whatever
      its size (domain-pascal's lead's reading, 2026-12-19).
      print_top_node's is not explained: two ranges in our source, and a
      boolean argument, not a branch.
    - Where the test is one term of a longer condition, descending order
      is frequent ([108, 107, 105], [33, 32, 24], [145 .. 147, 205] as
      205, 147, 146, 145), so the branch to the true side may reverse
      it; weaker evidence.
    - With every element below 32 the type of the value decides.  A type
      within 0..31 (a five or four bit field, a small enumeration) is
      tested in a longword constant however few the elements, with no
      range check: 738 of the 749 such tests of one to four elements in
      the two images.  A wider type gets the chain: [6, 7, 8, 12] on a
      tree's rlen in eight places, [0, 17, 18] on an operator (delay),
      [1, 2, 4] on a size.  The other eleven have the check (`moveq
      #31,D1; cmp.w D0,D1; bcs'): [27 .. 30] in three places of each
      image, [0, 6, 10, 11], [1, 2, 15, 16], deltest's [6, 8, 13, 16];
      perhaps named constants, as [0, 24, 32, 33] is.
    dpc `d276578' makes the chain, with two differences: a set with its
    elements below 32 is always the longword, and where the value is
    read through a pointer of a `with' element it still tests memory
    (`with st[top]: e do if e.node^.kind in [80..82]', do_coerce).  Our
    187 `or else' chains in this order are sets again; the 111 in other
    orders are the original's (as sets 94 of their routines move away
    from the images and 3 nearer).  Tests: scratch for-t21/setin.pas,
    smallset96c.pas.

97. **Arithmetic on `ord' of a character or a byte, stored in a byte, is
    done in bytes.**  `c := chr(ord(c) + 32)' with c in a register is
    `addi.b #32,D2' (cc.a88k 0x07E388; `subi.b #32' at 0x05329C and
    0x06E896), and a byte field's value one up, stored in another byte,
    `addq.b #1,D0; move.b D0,(44,A2)' (0x24AFD8, `subq.b' at 0x26E418).
    About thirty places in cc.a88k.  dpc widens, `clr.w D0; move.b
    (A0),D0; addi.w #32,D0; move.b D0,(A0)'.  Test: scratch
    for-t21/bytearith.pas.
    **Fixed in 9a5fd4d**.

98. **A `for' loop over an array reached through a pointer steps the
    scaled index, not a pointer.**  `for i := 1 to 10 do n^.eval_opnd[i]
    := nil' is `moveq #9,D0; moveq #4,D1; clr.l (30,A0,D1.l); addq.l
    #4,D1; dbf' (add_be_eval, cc.a88k 0x05C26C).  Elements of 12 or 40
    bytes go the same way: `addi.l #12,D3', each pass `lea (0,A0,D3.l),
    A2' where several fields are used (mmt_$allocate_ltss_to_refs
    0x254D90), `(-12,A1,D3.l)' where one is (0x256920).  The index
    itself goes when nothing else uses it.
    - A pointer is stepped, as dpc does everywhere, where the array is at
      a fixed address, module data or the frame: `addq.l #4,A0' with
      `(-4,A0)' (errorlst 0x0498A0), `lea (64,A2),A2' with `(848,A2)'
      (expr_op 0x04D38C).
    - Counted over the loops closed by `dbf' in cc.a88k: 401 step a
      scaled index and 78 a pointer, practically all of these at fixed
      addresses.  dpc on our sources: 95 an index, 204 a pointer.
    - The same with a longword index: bound `subq.l #1; bmi', the scaled
      index stepped, `dbf; clr.w; subq.l #1; bcc' at the end
      (find_fge_operand 0x2407FA).  dpc scales the index anew each pass;
      399 of our loops for cc.a88k keep a longword index, 218 of the
      image's.
    - Some loops are not reduced: each pass has `clr.l D2; move.w D1,D2;
      lsl.l #2,D2; cmpa.l (70,A1,D2.l),A0' (add_predecessor 0x2A8D38,
      killvisited 0x2A92D4).  dpc steps a pointer.  Those two have an
      unsigned word index, but that is not the rule: resetserial
      0x2B28C4 has one and is reduced, and 58 loops with a signed index
      are not (genkill 0x2AF4C4, findlooptail 0x2A7612).
    Test: scratch for-t21/uloop.pas.
    What decides it (domain-pascal's lead's reading, 2026-12-19): the
    optimizer's own strengthreduce ors variable numbers into `excluded'
    and never clears it (opt_strength +32: in cc.m68k only 0x0EBBC6
    writes it and 0x0EA73E reads it), so a loop's form depends on the
    routines before it in the compilation.  Numbers start at 1 in each
    routine, in the block's variable order (init_opt_info_for_vars,
    il_utl_$classify_variable); every numbered parameter and uplevel
    variable is excluded.  That Pascal Rev 8.89 ran the same code as
    cc 6.9 is assumed.

99. **`with' over an element in a `for' loop.**  `for k := 1 to n do with
    p^.arg[k]: q do ...': the images have `lea (0,A0,D3.l),A2' and the
    fields at the array's offset plus their own, `(35,A2)' for an
    operand's +3 (mmt_$allocate_ltss_to_refs, cc.a88k 0x254CCA), D3
    stepped by the element's size from that size (gap 98).  dpc puts the
    array's base in the `lea' and steps from one, `lea (44,A0,D0.l),A3'
    with `(-9,A3)'; outside a loop it has the image's form.  Some 120
    places in our sources for cc.a88k.  Test: scratch
    for-t21/keepidx.pas, fillw.

100. **An unsigned word index with a longword limit counts in a word.**
    `for i := 1 to rshft(len + 1, 1)' with `i: 0..65535' and `len' a
    longword: the images compute the limit as a longword, test its low
    word and count that, `lsr.l #1,D1; tst.w D1; beq; subq.w #1,D1;
    ... dbf' (get_const_rep, cc.m68k 0x0AAB8A; calculate_crc 0x071292).
    dpc counts in a longword, `subq.l #1,D1; bmi; ... dbf; clr.w;
    subq.l #1; bcc'.  With a signed word index dpc narrows the limit as
    the images do (`move.w D2,D0; subq.w #1; bmi', emit_constant
    0x09A4BA).
    - The same where the lower limit is computed: `for j := entry + 1 to
      last', all of them unsigned words: `move.w entry,D0; addq.w #1,D0;
      cmp.w last,D0; bhi; move.w last,D6; sub.w D0,D6' (check_dominators,
      cc.a88k 0x2A90E6).  dpc does it in longwords.
    Test: scratch for-t21/looplim.pas.

101. **A shared tail that starts after the pushes.**  Arms that end in the
    same call with the same pushes before it often share only the call in
    the images, where dpc shares all that is equal.
    - print_opmod_use, cc.m68k 0x07F4D0 .. 0x07F622: six case arms each
      keep `pea (A2); jsr prtcats; lea (10,SP),SP; move.w D3,-(SP); pea
      (A2)' and share the `bsr print_rlen'.  In the same routine the arms
      that end in `jsr prtint' (0x07F5B0, 0x07F5BE and others to
      0x07F64C) share all of that from the first `pea (A2)' on.
    - search_walk, 0x07E31A .. 0x07E3C4: eight arms `move.l (x,A2),
      -(SP); pea (A2)', sharing from `movea.l A3,A1; bsr' on.
    Counted: a `bra' whose instruction before it is the same `pea' as the
    one before its target: 210 in cc.m68k and 179 in cc.a88k; in dpc's
    code for our sources 71 and 52.  Other instructions come out about
    alike.  Of `pea (An)' in cc.m68k, before a `bsr' 68 stay apart and 50
    are shared, before a `jsr' 36 and 107; nearly every routine has only
    one of the two.  What decides is not known.
    Scripts: scratch tailm.py (images), tailo.py (dpc), peaj.py.
    **Fixed in 9a5fd4d**: one jump-merging pass, the one of jmp_br_resolve
    (one instruction alike is enough, the code before the label first,
    then the last `bra').  Of the counts above cc.a88k has 153 now.

102. **A module variable that passes 32K of the data area.**  The images
    reach it by its absolute address, all of it, even its first words:
    `move.w 0x2CE7E8,(12030,A5)', `addq.l #1,0x2CE7EA', and an element
    from the address in a register, `movea.l #0x2CE7E8,A0; ... lea
    (0,A0,D0.l),A0; move.l A2,(8,A0)' (spos_$start_include_file, cc.a88k
    0x0738E8 .. 0x073960).  dpc keeps to A5, `addq.l #1,(0x2F04,A5)',
    `lea (0,A5,D0.l),A0; move.l D2,(0x2F08,A0)'.  Patterns 20 and 37.
    - Absolute: spos +12036 (108048 bytes), opt_main +156, mrh +18472,
      objio +1504 (32768), cargs +11240, unix_objmod's tables.
    - From A5: every variable that ends below 32K, mrh's 16384 bytes at
      +0 among them; but c_lex_pp's 16384 at +11092, which end at 27476,
      are absolute.  That one is not explained.
    Test: scratch for-t21/bigvar.pas.

103. **A named set constant out of PC reach.**  The images put a second
    copy of the constant in the text: final.pas has [0, 24, 32, 33] at
    0x108BE8, for its users up to 0x110010, and again at 0x110CA6, for
    those from 0x110CE8 on (33024 bytes from the first), each reached by
    `lea (d16,PC),A0'.  dpc keeps one copy in a unit and loads its
    address from the data area where it is too far, `movea.l (-4,A5),
    A0' (damn_the_040s_hide_anyway and eight others, all in final).
    **Fixed in 9a5fd4d**.

104. **A leaf function's pointer result passes through the frame.**
    dpc stores the result in a frame slot and loads it into A0 at the
    end, `move.l (136,A5),(-8,A6); movea.l (-8,A6),A0', which also costs
    the routine its frame (73); the images form it in A0, `movea.l
    (136,A5),A0; rts' (konst's fp_rel_to_0_ccs_from_dd 0x240C3A,
    underlying_spill_location 0x22C804, lnktbl_first_name cc.m68k
    0x04552C, utils_ins_$operands_instruction in 18 units).  Of our
    leaves 13 in cc.m68k and cc.a88k do so where the image does not; two
    do in both (gspace_$mark).  Of the routines with calls 68 and 24 of
    ours do so alone, 8 and 5 in both.  Test: scratch for-t21/ptrres.pas,
    f1 .. f4.
    **Fixed in 9a5fd4d**.

105. **A one-element set of a wider value is built in memory.**  As in 96
    the value's type decides.  `[x]' into a set of 32 is `clr.l Dn; bset
    Dx,Dn' where x lies within 0..31, or is `y & 31' with y unsigned
    (bv_$set's `lr^.id & 31', 0x224DCE).  With any other x, `y & 31' of
    an integer32 too, the image checks and builds it in the frame: `clr.l
    (-56,A6); moveq #31,D5; sub.w D2,D5; bcs; lsr.w #3,D5; lea
    (-56,A6),A4; bset D2,(0,A4,D5.w)', then loads the longword
    (lir_$reinitialize 0x248780, which has both forms).  48 places, in 24
    routines, and some of sets of 16 (begin_unwind_scope).  dpc does so
    only for sets above 32.  Test: scratch for-t21/ptrres.pas, bc1, bc2.
    **Fixed in 9a5fd4d**, but for entry 110.

106. **A program's routines.**  (a) Wrong code: one whose address is
    passed, `run(addr(again))', is called from another unit and must load
    A5 (do_lex_for_listings, cc.m68k 0x05A380; the program's other
    routines do not).  dpc leaves it out and the routine writes by the
    caller's A5.  (b) The program cc reaches other units' variables
    absolutely (`st 0x1449F4', do_cmd_defs 0x05A182), as Rev 8.89's
    modules do; dpc goes through cells below A5, `movea.l (-60,A5),A0;
    st (A0)', 243 places in c_main.  Tests: scratch for-t21/progaddr.pas,
    progext.pas.
    **(a) fixed in 9a5fd4d; (b) in 9a74b0c1**, by an option a unit,
    --extern-cells=NAME,... (none named: no cells).  The images' cells
    are the .rwdi relocations against externals: PAS_$OUTPUT and
    PAS_$INPUT, which dpc keeps by itself, and UID variables in iosub,
    objio and objutil.  tools/cc_unit_options.txt lists the four units.

107. **No frame for a leaf that reads its parent's variables.**  Entry 73
    said such a leaf keeps one; it does not.  Nested leaves that save no
    register and have no local in memory: 5 in cc.a88k and 3 in cc.m68k,
    none with a frame (cpbyte cc.m68k 0x0D3BAC, `movea.l A1,A0; move.b
    (4,SP),D0'; enter_token 0x2535C8).  Test: scratch for-t21/ptrres.pas,
    put.
    **Fixed in 9a5fd4d**.

108. **A pointer kept in a data register.**  Where A0 and A1 are taken
    the images save A2 and use it; dpc puts the pointer in a data
    register and copies it to an address register at each use, `move.l
    (8,SP),D0; ... movea.l D0,A1' (bb_is_in_loop 0x238B9A,
    fix_instr_prev_ptrs 0x273CB2, special_p 0x22E778).  Leaves that bring
    a pointer back from a data register with A2..A4 unused: none in
    cc.m68k against 25 of ours, 22 in cc.a88k against 79.  Test: scratch
    for-t21/regclass.pas.
    **Fixed in 93cb63e**, the port of the image's own allocation: such
    leaves are 3 and 34 of ours now.

109. **A variable's address loaded before a loop.**  Inside a loop the
    images reach another unit's variable through its address, loaded
    ahead of the loop: `movea.l #0x169D30,A0; ... movea.l (92,A0),A1'
    (resetserial, cc.m68k 0x0E56E8), `movea.l #0x169DF0,A3' for il_180
    (block_entry_proc); 27 sites of the one address, 18 of the other.
    Outside loops they are absolute.  dpc is absolute in both, for a
    variable and for a record's field.  The displacement says that +0xC0
    of il.pas is a record (docs/questions.md 89).  Test: scratch
    for-t21/ilrec.pas.
    The address of a variable itself also: check_clobbered_registers
    (cc.a88k 0x274152) loads #lir_4090 and #lir_3f90 into A1 and A2
    after the loop's own setup; dpc loads them at each use.  Its frame
    has no room for pointers of the source.

110. **`y & 31' of an unsigned longword is not checked.**  Entry 105's
    rule: the member is within the set when y is unsigned.  dpc 9a5fd4d
    has it for a word y, not for a 0..16#7FFFFFFF one, which it checks
    and builds in the frame as an integer32's.  The images: `and.w D0,D3;
    ...; clr.l D4; bset D3,D4' (opt_reachdef's bset and bclr, cc.m68k and
    cc.a88k).  Test: scratch for-t21/and31.pas, by_long.
    **Fixed in 93cb63e**.

111. **A dead branch left by the jump merging.**  Where the first arm of a
    `case' is the same as a later one its code goes, but its `bra' stays
    after the table's own: `bra.s 10f; bra.s 8f' (get_constant_size,
    exact before; token_$constant_byte_size; after a `bra.w' in
    find_driver_for_tst).  No label leads to it.  New in dpc 9a5fd4d.
    Test: scratch for-t21/deadbra.pas.
    **Fixed in 93cb63e**.

112. **The value of an `and then' or `or else' expression.**  The images
    branch on every operand but the last, whose value goes into the
    result; the false exit's `clr.b' comes after it and the true exit's
    `st' last, each only when reached:
    `<a false: next>; ...; move.b (6,A2),D3; not.b D3; bra J; clr.b D3;
    bra J; st D3; J:' for `((k = 122) and then not s) or else ((k = 129)
    and then not t^.s)' (scl_cmp, cc.m68k 0x4BB6A, four of them).
    A call as the last operand leaves its D0: `bmi S; ...; bsr; bra J;
    S: st D0; J:' (assert_contains_symbolically_opaque_addressing
    0x93A48, find_next_exception_handler cc.a88k 0x69988).  dpc tests the
    last operand too, then `st; bra; clr.b'.  That order is in the images
    as well (28 sites in cc.m68k, 53 in cc.a88k) and is an
    `if c then v := true else v := false'.  The expression's: an `st'
    after the last value at 5 and 7 sites, after the `clr.b' at 17 and
    26; a value followed by the `clr.b' alone at 91 and 76, which an `if'
    with an assignment in each arm gives too.  Test: scratch
    for-t21/shortval.pas.
    **Fixed in 93cb63e**.

113. **A signed field within one byte.**  A packed field of a subrange
    with negative values, read as an integer: `move.b (-12,A2),D0;
    asr.b #3,D0; ext.w D0' for a -16..15 at the top of the byte
    (cc.m68k 0x045B3E, 0x045B52, 0x045BC2, 0x045C04, 0x04AE36, 0x04AFA2,
    0x05EC8C, 0x0A5210; cc.a88k as many); at the bottom of the byte
    `lsl.b #4; asr.b #4; ext.w; ext.l' (cc.a88k 0x230A8C); three bits at
    the top into a longword `asr.b #5; ext.w; ext.l' (0x231140).  dpc
    masks the field out as an unsigned one and extends it in the word:
    `move.w #0xf8,D0; and.b; lsr.w #3; lsl.w #8; lsl.w #3; asr.w #8;
    asr.w #3' (a best effort by its own warning, "its sign extension is
    not catalogued").  Compiles, and the code is right; it differs.
    Test: scratch for-t21/signfield.pas.
    **Fixed in 93cb63e**.

114. **`in' with an integer on a set of 256 is checked.**  The member's
    declared type decides, as in 70 and 105: an integer gets `move.w
    #255,D5; sub.w D0,D5; bcs; ...; lsr.w #3,D5; lea (-32,A0,D3.l),A0;
    tst.w D0; btst D0,(0,A0,D5.w)' with `bls' or `bhi' after it
    (liveanalysis, cc.m68k 0x0D88A8), one of a 0..255 the same without
    `bcs' and `tst', with `beq' or `bne' (build_ud_chains, 0x0E2970).
    So also for `[v]' added to or taken from such a set (checked in
    reviseuses 0x0DE556, bare in walk_tree 0x0E2C7A).  Tests and stores
    in the two images: 63 checked, 45 bare, each routine as its
    variable is declared here; the bare ones with a set of 512 are two
    more.  dpc checks neither ("unguarded", after an SR10 binary).  The
    code is right where the member is in range.  Test: scratch
    for-t21/inwide.pas.
    **Fixed in 93cb63e**.

115. **A pointer function's value shares A0 with the local it comes
    from.**  With no call after it the value is in A0 from the start,
    and so is a local or parameter that becomes it: skip_reg_list
    (cc.m68k 0x0FBC4C) is `movea.l (4,SP),A0; movea.l (8,A0),A0;
    cmpi.w #191,(2,A0); beq; rts'.  dpc puts the value in A1 and ends
    `movea.l A0,A1; movea.l A1,A0' (a best effort by its own warning, "a
    pointer result variable held in a register that no call follows").
    The same in cspe 0x0F467E, csetotree 0x0FC70C, skip_zero_disps
    0x0F87FC, def_drop_tnames 0x045622 and findlooptail 0x0DA406; from
    cells, with one load into A0 per arm, templabel 0x0F9BC8 and
    find_conflict 0x0A4D48.  In a search the `return' is then only the
    branch: `cmpa.l A2,A1; beq <end>; ...; suba.l A0,A0; <end>:'
    (find_ac_dsect 0x07CE7A, make_abs_addr_con 0x07C5C6), where dpc has
    `bne; movea.l A0,A1; bra'.  Test: scratch for-t21/resultreg.pas.
    **Fixed in 9ef223d**.

116. **A loop entered with its test's flags known.**  `k := n; while k >
    0 do ...': the images branch past the loop with the opposite
    condition (`move.l D0,D4; ble <end>; 1: ...; subq.l #1,D4; tst.l D4;
    bgt 1b'; initialize_not_killed_array, cc.a88k 0x22C90A), dpc jumps
    to the closing branch behind its test (`bra.s 3f; ...; tst.l D4; 3:
    bgt 1b').  After a `move' into the tested data register cc.a88k has
    15 such loops and none entered by a `bra' (21D52E, 21F3A6, 2252F2,
    22534E, 22535A, 2258B2, 24332A, 2684CE ...: the closing branches).
    After an `add' the `bra' to the test stays (0x2252F8).  A loop
    entered at its closing branch does not occur; ours have 18.  Test:
    scratch for-t21/whileentry.pas.
    **Fixed in a1ff2e9a**.

117. **Equal loops at the ends of two arms are one.**  The images'
    cross-jumping carries a loop along: pool_strings (cc.m68k 0x06DADE)
    has the arms' `for' loops over the same offsets once, 0x06DB7E and
    0x06DB9A branching to the `subq.w #1,D2' at 0x06DBB6 before it;
    cc_walk_it's loops from 2 and from 1 share body and `dbf' (0x0664EE
    `bra' to the loop's top 0x0664FE).  A branch back into the tail
    itself counts as equal when both targets are at the same place in
    it.  About 30 places in each image, the longword loops of string
    fills and set unions among them (c_syntax 0x06579C, 0x065A82,
    0x065D3A; final 0x0FD896).  dpc's stops at the loop.  Test: scratch
    for-t21/looptail.pas.
    **Fixed in a1ff2e9a**.

118. **A counted loop without `dbf'.**  Where something stands between
    the count's `subq' and its branch the images close a `for' with
    `cmpi.w #-1; bne': an address stepped for the index (dfree, cc.m68k
    0x0EF5A0 `subq.w #1,D1; addq.l #8,A0; cmpi.w #-1,D1; bne';
    reverse_iteration_numbers, cc.a88k 0x25804C), the count in memory
    (0x0D612E), or the 1 in a register (propagate_up_cost, 0x23A9AA
    `sub.w D2,D0').  dpc always has `dbf'.  Everywhere else the
    images have `dbf' too (1100 and 1700 of them); low priority.

119. **A small unsigned subrange is widened by `ext.l' in a comparison.**
    `i > last' with `i: 0..1023' and `last' a longword: the images have
    `clr.l D0; move.w D1,D0; cmp.l D2,D0' (bv_$or, cc.a88k 0x224FAA, and
    eleven more routines of bv; spill_find_next), with `bls' where
    `last' is unsigned (0..16#7FFFFFFF) and `ble' where it is an
    integer32 (0x225710).  dpc has `move.w D1,D0; ext.l D0' and `ble' in
    both, `clr.l' only from 0..65535.  Over both images: of the words
    widened for a longword comparison the sign-extended ones are
    integers here, the zero-extended ones unsigned subranges.  As a
    value (`f := r^.n') dpc does zero-extend.  Test: scratch
    for-t21/subwiden.pas.
    **Fixed in 9ef223d**.

120. **`ord' of an enumeration is widened by `ext.l'.**  `n := ord(p^.kind)'
    into a longword: the images have `clr.l D0; move.w (2,A0),D0'
    (exs_$end_exception_handler_enquiry, cc.a88k 0x69D1A;
    print_variable, cc.m68k 0x81772 and cc.a88k 0x83152).  dpc has
    `move.w; ext.l'.  No enumeration of ours is widened signed in the
    images; the words at +2 that are, are integers.  As entry 119, for
    an unsigned subrange.  Test: scratch for-t21/ordwiden.pas.
    **Fixed in 9ef223d**.

121. **`d0_return' on a routine pointer type.**  Refused ("only
    `val_param' is").  PDS_$CREATE_SYMBOLS_SECTIONS stores the section
    its function parameter makes from D0 (cc.a88k 0x72A34 `jsr (A0);
    addq.w #4,SP; move.l D0,(1054,A2)'), and the function it is given,
    add_symbols_section of debug_sym_dmp (0xA9EA0), returns a pointer
    with d0_return (`move.l A0,D0' before the epilogue); the same for
    obj_alloc (0xA9E5A), the object file's allocator.  Until the type
    can say so, both are declared with an integer32 result.  Test:
    scratch for-t21/d0proctype.pas.
    **Fixed in a1ff2e9a**: the types and both functions have it now.

122. **A pointer field used again later is overwritten by the next load.**
    OPT_VEC_$PROCESS_LOOP (cc.m68k 0x0967C0, cc.a88k the same) has
    `link #0', so no local and no `with', and tests s^.br_cond^ twice,
    s^.br_target^ twice, then s^.br_cond^.opnd[1]^: `movea.l
    (56,A2),A0; ...; movea.l (48,A2),A1; ...; movea.l (40,A0),A1': the
    first pointer stays in A0 for its later use, the next goes to A1.
    dpc loads the second into A0 and then the first again (`movea.l
    (56,A2),A0; movea.l (40,A0),A0').  The same for a word: `move.w
    (26,A1),D0; btst #14,D0; beq; btst #9,D0', where dpc loads pointer
    and word twice.  Also lr_value_same_on_loop_exit (cc.a88k 0x228836:
    `movea.l D1,A0' kept, (48,A0) and (12,A0) into A1).  No store and no
    call stands between.  Test: scratch for-t21/fieldagain.pas.
    **Fixed in 071ae644** (opt_vec_$process_loop 0.822 to 0.917).

123. **`chr' of a word parameter passed by address.**  even_buffer of
    gen_debug (cc.a88k 0x7B17A, link #-4: no local) passes `chr(pad)' to
    a univ array of 500 characters as `pea (11,A6)', the low byte of its
    own parameter.  dpc refuses: "a 500-byte expression passed by address
    is not supported yet".  Until then the source keeps a local.  Test:
    scratch for-t21/chrparam.pas.
    **Fixed in 071ae644**; even_buffer has no local now (0.568 to 0.857).

124. **A byte widened for a set test is reused by the next compare.**
    alias_$ind_for_captured_lvalue (cc.a88k, link #-28) tests a byte
    field of its frame record with `clr.w d0; move.b (-6,A6),d0; btst
    d0,d1', then compares the field in memory (`cmpi.b #14,(-6,A6)').
    dpc 071ae644 compares the widened copy (`cmpi.b #0xe,d0'); a1ff2e9a
    did as the image (identical, now 0.897).  domain-pascal-8l3v6: from
    its rule that an else part keeps what its test loaded, which holds
    for a plain load but not for this copy.
    **Fixed in 1d79f9ca** (identical again).
125. **A routine nested in an internal one reserves two longwords.**  An
    internal routine and a nested one each reserve a longword at the top
    of the frame; one nested in an internal routine has both.  Of the
    nested routines with no locals and no `with', all 9 inside internal
    ones have 4 bytes more than dpc's (exs's set_bit and its siblings in
    exception_info, cc.a88k 0x068DF4, `link #-8'; cargs's option_error,
    `link #-8' around one `bsr'), and 31 of the 35 inside public ones
    agree (cplong in assign_opt, `link #-4').  With locals: 28 of 44
    inside internal ones are 4 short, 17 of 153 inside public ones.
    dpc gives 4 in both cases.  Test: scratch for-t21/nest.pas, in_priv.
    domain-pascal-gvhlo.  **Fixed in 33905102**.  It uncovered a longword
    too many of ours in address_exposed (a `with'), extend (the order),
    no_enforce_parens_and_ucs_eq_1 and fill_not_killed_sets.
126. **A set kept across a call goes in the frame.**  `g(a) + g(b)' with
    set results: the image stores the first result in the frame and
    applies the operator from there, `move.l D0,(-12,A6); ...; bsr;
    or.l (-12,A6),D0' (getphase, cc.a88k 0x0A1544; ok_node, add_sdn,
    add_disp_node, add_pn).  dpc does so for integers, but keeps a set
    in a saved register, `move.l D0,D2 ... or.l D0,D2', and the frame is
    4 smaller.  A call's result combined after another call, all types:
    the frame 55 times and a register 4 in cc.m68k, 78 and 13 in
    cc.a88k.  Test: scratch for-t21/setcall.pas.
    domain-pascal-4kg78.  **Fixed in 9a74b0c1.**
127. **A `for's count through the frame.**  `for w := 1 to n do' with a
    variable limit: some loops put the count in the frame before the
    test and load it again after, `subq.w #1,D0; move.w D0,(-10,A6);
    bmi; move.w (-10,A6),D3' (genkill, cc.a88k link #-12; dumprd, dbs,
    generate_ltss, mmt_$insert_intra_bb_seq).  In the routines we have,
    cc.a88k does so at 123 loops and keeps a register at 499; dpc does
    it once.  The rule is not found: loops of the same shape (the
    count's registers, a call in the body or none, word or longword) do
    both.  Not a local of the source.  Sites: scratch
    for-t21/forcount-sites.txt.
    The rule (domain-pascal-0hax9): through the frame when the limit is
    itself in static storage, a variable or an element of an array, and
    not through a pointer; one slot of a size in a routine.  **Fixed in
    9a74b0c1**, but for two (domain-pascal-uopni): open_inlib_list's
    limit, a word at (0x20C,A5), stays in a register (link #-4), and in
    ra_$advance_one_clock_tick (cc.a88k) the count shares (-20,A6) with
    a call's result passed by reference.
    Another unit's variable mostly does not count as static storage: with
    an absolute limit the count stays in a register at 4 places in
    cc.a88k and 9 in cc.m68k (preprocess, output_misc_sections), and at
    dmp_$memory_usage's heap_count, which the count's pattern missed.
    Against it: mmt_count (0x48C428), which mmt_utils reaches absolutely, goes through the frame at all 18 of its
    loops there.  It is mmt's (0x48C368..0x48C543; mmt_utils' own data
    begins at 0x48C544), and mmt's 15 loops use the frame too.  And five
    loops in cc.a88k keep the count of a limit in the unit's own data in
    a register: get_reloc_symndx (two), unix_obj_gen, open_inlib_list,
    build_my_name_string.  No rule yet covers both.
    Counts: scratch for-t21/cntabs.txt.
128. **An expression that does not change is computed before the loop.**
    The images compute it once, ahead of the loop, when every pass
    evaluates it: collect_exit_blocks (cc.a88k) has `mark - 1' of its
    first test in D1 (`move.l D0,D1; ...; subq.l #1,D1' before the
    branch into the loop) and `mark - 2', behind a condition, inside;
    `until i > words - 1' has the subtraction before the loop
    (bv_$copy 0x224E84 and its siblings), and
    bv_$initialize_lifetimes_bit_vectors keeps `words * 4', `* 8' and
    `* 12' in (-32,A6), (-36,A6) and (-40,A6).  `n - 1' behind a
    condition stays in the loop (scan_paths_back_to_jbi_definitions).
    dpc computes all of them at every pass.  Not locals of the source:
    collect_exit_blocks's frame agrees without one.  Test: scratch
    for-t21/hoist.pas.  domain-pascal-jyr37.

129. **A widened call result stays in D1 over the multiply.**
    new_seq_num (cc.a88k, `fu_of(opc) + (...) * 4'): the image widens
    fu_of's word into D1 (`clr.l D1; ...; move.w D0,D1') and still has
    it there after `jsr M$MIS$LLL'.  dpc puts it in the frame, link
    #-12 for the image's #-8.  Not a rule for every value: in
    ticks_to_most_remote_consumer a difference made in D0 goes through
    (-60,A6) over the same call, in the image as in dpc.  One site
    known; what decides it is not.  Older than gap 126's fix.  Test:
    scratch for-t21/calltmp.pas (G1, G4).  domain-pascal-i53pk.

130. **A call's result kept across the next call, more forms.**  Gap 126's
    fix covers `g(a) + g(b)' and `g(a) * g(b)'.  Two sites in cc.a88k
    also go through the frame, where dpc uses a register:
    `bb_interval(tail) = bb_interval(head)', pointers compared
    (hal_$find_hammocks, `move.l A0,(-28,A6)' at 0x2388A6, `cmpa.l
    (-28,A6),A0' at 0x2388B2; dpc has A4); and `number_of_inputs(x) +
    rclass + number_of_outputs(y)', a sum with a word parameter
    (pass_1_isc_call, (-32,A6) at 0xBA090 and 0xBA0A0; dpc has D5).
    Both frames are 4 short in ours for it.  domain-pascal-x0mid.

131. **One temporary slot for values of different kinds.**  A longword
    made for a parameter by reference and a real a call returns into
    share (-68,A6) in lst_$display_literal (cc.a88k: `move.l D0,(-68,A6);
    pea (-68,A6)' in one arm of a case, `pea (-68,A6)' before `jsr' and
    the copy after it in another).  dpc gives each its own, (-68,A6) and
    (-72,A6), and the frame is 4 larger.

132. **A loop's pass counter with constant bounds.**  From 90820136 on dpc
    keeps a longword for the passes of every `for' over a longword
    index (domain-pascal-uo2zd).  With a variable bound the images agree
    (cc_mentioned and utils_$excise_instruction_if_unconsumed are exact
    with it).  With two literal bounds they keep a word: init_sched (k
    and fu only, link #-16; dpc -20), pfm_cleanup_check (differ and k,
    -16; dpc -20) and four more, each loop closed by a plain `dbf'.
    What was exact before is 4 too large.  No clear case against here;
    under Rev 8.7.127 /lib/swtlib's copy_page_nz (0 to 255) has the
    longword, so it may go by revision.  domain-pascal-veh9d.
    **Fixed in e508d47a**: init_sched, pfm_cleanup_check, addarg and
    six more are nearer, and
    tr_utils_$relative_instr_position differs in registers only.
    The wide counter had hidden a missing result local in
    number_of_rightmost_ones and number_of_leftmost_ones.

133. **An inner call's arguments left on the stack before `unlk'** (wrong
    code).  `f := h(g(v), t)' as a routine's last statement: dpc leaves
    out every pop, as `unlk' restores the stack, but g's argument then
    lies between h's first and second.  The image pops it
    (assert_def_dominates_use, opt_reachdef.pas: `bsr
    basic_block_of_def; addq.w #4,sp; pea (a0); jsr dom').  As a
    procedure statement dpc's code is right.  Found by running the
    program: every counted loop stopped it at -opt 3.  Reported
    2026-12-24 (99547d64).  Fixed in 8e05e791.
