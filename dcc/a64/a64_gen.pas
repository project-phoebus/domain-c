{ a64_gen - aarch64 code for Domain/OS (SAU31) from the compiler's trees,
  as assembler text.  The format is the source repository's
  docs/sau31-native-format.md; section numbers here are that page's.

  Not Apollo's.  It takes the place of run_backend (runbackend.pas) when
  $DCC_TARGET is aarch64_be, and reads the trees as list_tree prints them
  with -TREE AF.  It knows nodes, not languages: a64_c.pas answers what a
  tree does not say.

  - No optimizer: every variable is in the frame, every tree is evaluated
    into w0, s0 or d0, operands that must wait are kept in the frame.
  - The frame keeps the m68k's displacements.  A6 below is the address
    the m68k's A6 would have, x29 less a constant (or, for a routine with
    its arguments in a block, the block's address less 8).  So the trees'
    displacements are used as they are.
  - A routine is walked twice: first to measure its frame, then to write.
  - What it cannot do is reported (nope) and leaves no output.
  - A value narrower than 32 bits has undefined upper bits in w0; what
    needs them extends it. }
module a64_gen;

%include 'lang/lang/source/globals.ins.pas';
%include '/sys/ins/base.ins.pas';
%include '/sys/ins/vfmt.ins.pas';
%include '/sys/ins/ev.ins.pas';

define run_backend;

type
  text_t = array [1..200] of char;
  np = il_$node_ptr_t;
  texp_t = record                       { type_exp's answer }
    base: np;                           { +0 }
    node: univ_ptr;
    low, high: integer32;               { +8, +12 }
    size: integer32;                    { +16 }
    bytes: integer32;
    flags: integer32;
  end;
  arg_t = record
    slot: integer32;                    { where it is kept }
    size: integer32;                    { its bytes }
    kind: integer;                      { its byte in a signature (2.2) }
    n: integer;                         { 9, 10: so many real numbers }
    reg: integer;                       { its first register, -1 if none }
    pos: integer32;                     { its place in a block (4.3) }
    g: np;                              { a call's: the tree, }
    how: integer;                       { how_, the class and the widening }
    k, ext: integer;                    { of its value; }
    twice: boolean;                     { in both halves of the register; }
    done: boolean;                      { evaluated, and in its slot }
  end;
  args_t = array [1..64] of arg_t;
  { The registers and the stack given out so far. }
  regs_t = record
    x, v: integer;
  end;
  { An address before it is needed in a register: register base, or on_, plus
    off. }
  place_t = record
    base: integer;
    off: integer32;
    sect: np;                           { on_data: the section }
  end;
  cell_t = record                       { a cell that was written }
    key: np;
    kind, flags, count: integer;
    sig, where: integer32;
  end;

const
  on_a6 = -2;                           { a displacement from A6 }
  on_data = -1;                         { in a pure section }
  on_x29 = 29;
  on_sp = 31;
  ext_none = 0;
  ext_signed = 1;
  ext_unsigned = 2;
  how_address = 1;                      { the object's address }
  how_constant = 2;                     { that of a copy of the value }
  how_scalar = 3;
  how_word = 4;                         { 4 bytes of an aggregate }
  how_copy = 5;                         { an aggregate }
  max_cells = 4000;
  max_sigs = 1000;
  max_memo = 400;
  max_data = 20000;

var
  writing: static boolean := false;     { the second walk }
  failed: static boolean := false;
  line: static text_t;
  line_len: static integer := 0;
  routine: static np := nil;
  rtn_no: static integer32 := 0;
  next_label: static integer32 := 0;
  temp_now, temp_max: static integer32 := 0;
  temp_area, perm_now: static integer32 := 0;
  save_slot: static integer32 := 0;
  ret_class: static integer := 0;
  out_max, out_now: static integer32 := 0;  { arguments on the stack }
  low_disp: static integer32 := 0;      { the lowest local }
  parm_end: static integer32 := 8;      { past the last parameter }
  frame: static integer32 := 0;
  a6_off: static integer32 := 0;        { x29 - A6 }
  in_block: static boolean := false;    { arguments in a block (4.3) }
  block_slot: static integer32 := 0;
  more_names: static ev_$string_ptr_t := nil;  { $DCC_BLOCK }
  more_len: static integer := 0;
  n_start: static integer := 0;         { data sections written }
  saves_all: static boolean := false;   { 6.4 }
  n_memo: static integer := 0;
  memo_node: static array [1..max_memo] of np;
  memo_slot: static array [1..max_memo] of integer32;
  line_count: static integer32 := 0;    { lines so far, in either walk }
  { Register `known_r' has the longword (4) or doubleword (8) that is in the
    frame at known_base, known_off, if line_count is still known_line. }
  known_r, known_size, known_base: static integer := 0;
  known_off, known_line: static integer32 := -1;
  half_loose: static boolean := false;  { a call's x0 was not cut to 32 bits }
  { The routine calls alloca, found in the first walk: SP moves, and the frame
    is reached from x29. }
  sp_moves: static boolean := false;
  skipped: static np := nil;            { a branch that was reversed }
  n_cells: static integer := 0;
  cells: static array [1..max_cells] of cell_t;
  n_sigs: static integer := 0;
  sig_text: static array [1..max_sigs] of string;
  sig_label: static array [1..max_sigs] of integer32;
  n_data: static integer32 := 0;
  data_node: static array [1..max_data] of np;

function a64_$heading(b: np): integer; options(val_param); extern;
function a64_$param_type(b: np; i: integer): np; options(val_param); extern;
function a64_$noted(n: np; i: integer; param: boolean): np; options(val_param); extern;
function a64_$structure(t: np; out n: integer): integer; options(val_param); extern;
procedure run_backend_m68k(
    in lang: univ integer;
    do_lex: runbackend_$lex_proc_t;
    in ln: univ integer;
    in hook: univ runbackend_$lex_proc_t); options(val_param); extern;
{ The run time's: a line of assembler text; its end, kept or thrown away. }
procedure a64_$line(in s: univ text_t; len: integer); options(val_param); extern;
procedure a64_$close(keep: boolean); options(val_param); extern;
procedure pgm_$set_severity(in s: integer32); extern;

{ ---- the text ---- }

{ s - text to a `~'. }

procedure s(in t: univ text_t); internal;
var
  i: integer;
begin
  i := 1;
  while t[i] <> '~' do begin
    if line_len < 200 then begin
      line_len := line_len + 1;
      line[line_len] := t[i];
    end;
    i := i + 1;
  end;
end;

procedure c(ch: char); options(val_param); internal;
begin
  if line_len < 200 then begin
    line_len := line_len + 1;
    line[line_len] := ch;
  end;
end;

procedure n(v: integer32); options(val_param); internal;
var
  d: array [1..12] of char;
  k: integer;
  r: integer32;
begin
  if v < 0 then
    c('-');
  k := 0;
  repeat
    r := abs(v mod 10);
    k := k + 1;
    d[k] := chr(ord('0') + r);
    v := v div 10;
  until v = 0;
  while k > 0 do begin
    c(d[k]);
    k := k - 1;
  end;
end;

procedure h(v: integer32; digits: integer); options(val_param); internal;
var
  k: integer;
  d: integer32;
begin
  for k := digits - 1 downto 0 do begin
    d := rshft(v, 4 * k) & 15;
    if d < 10 then
      c(chr(ord('0') + d))
    else
      c(chr(ord('a') + d - 10));
  end;
end;

procedure eol; internal;
begin
  if writing and then not failed then
    a64_$line(line, line_len);
  line_count := line_count + 1;
  line_len := 0;
end;

procedure l(in t: univ text_t); internal;
begin
  s(t);
  eol;
end;

{ nope - what this back end cannot do. }

procedure nope(in what: univ text_t; k: integer32); options(val_param); internal;
var
  i: integer;
  name: text_t;
begin
  if not failed then begin
    i := 1;
    while (i < 200) and then (what[i] <> '~') do begin
      name[i] := what[i];
      i := i + 1;
    end;
    if routine <> nil then
      vfmt_$write('aarch64 back end: %a: cannot do %a %ld%.', routine^.xp[74]^.idnt_name,
          routine^.xp[74]^.idnt_len, name, i - 1, k)
    else
      vfmt_$write5('aarch64 back end: cannot do %a %ld%.', name, i - 1, k, 0, 0);
  end;
  failed := true;
end;

{ ---- names, places ---- }

function up(v: integer32; m: integer32): integer32; options(val_param); internal;
begin
  up := (v + m - 1) & (-m);
end;

function new_label: integer32; internal;
begin
  next_label := next_label + 1;
  new_label := next_label;
end;

procedure lab(k: integer32); options(val_param); internal;
begin
  s('.Ldcc.~');
  n(k);
end;

procedure name(p: np); options(val_param); internal;
var
  i: integer;
begin
  c('"');
  for i := 1 to p^.idnt_len do
    c(p^.idnt_name[i]);
  c('"');
end;

{ entry_name - the native entry of routine b (2.3). }

procedure entry_name(b: np); options(val_param); internal;
var
  i: integer;
  p: np;
begin
  p := b^.xp[74];
  c('"');
  for i := 1 to p^.idnt_len do
    c(p^.idnt_name[i]);
  s('.entry"~');
end;

procedure node_label(p: np); options(val_param); internal;
begin
  s('.Lr~');
  n(rtn_no);
  c('.');
  h(integer32(p), 8);
end;

{ temp - bytes of the frame, for the rest of the statement at least. }

function temp(bytes: integer32): integer32; options(val_param); internal;
begin
  temp := temp_now;
  temp_now := temp_now + up(bytes, 8);
  if temp_now > temp_max then
    temp_max := temp_now;
end;

{ perm - bytes of the frame for the rest of the routine: behind the
  temporaries, whose extent the first walk found. }

function perm(bytes: integer32): integer32; options(val_param); internal;
begin
  perm := temp_area + perm_now;
  perm_now := perm_now + up(bytes, 8);
end;

{ get_name - the identifier of routine, variable or common block p. }

function get_name(p: np): np; options(val_param); internal;
begin
  case p^.kind of
    program_blk, procedure_blk, function_blk, entry_blk: get_name := p^.xp[74];
    var_name, common_block_name: get_name := p^.xp[1];
    id_ob: get_name := p;
    otherwise begin
      nope('the name of kind~', ord(p^.kind));
      get_name := idntk(id_ob, '?', 1);
    end;
  end;
end;

{ is_mask - v can be the constant of a w register's and, orr or eor: a run of
  ones, turned, repeated every 2, 4, 8, 16 or 32 bits. }

function is_mask(v: integer32): boolean; options(val_param); internal;
var
  size, i: integer;
  b, low: integer32;
begin
  is_mask := false;
  if (v = 0) or else (v = -1) then
    return;
  size := 32;
  repeat
    { As it repeats at half the size, the run is looked for there. }
    i := size div 2;
    b := lshft(1, i) - 1;
    if i = 16 then b := 16#FFFF;
    if (v & b) <> (rshft(v, i) & b) then
      exit;
    size := i;
  until size = 2;
  { The changes from bit to bit, around the element: two. }
  low := 0;
  for i := 0 to size - 1 do
    if (rshft(v, i) & 1) <> (rshft(v, (i + 1) mod size) & 1) then
      low := low + 1;
  is_mask := low = 2;
end;

{ imm - constant v into w register r. }

procedure imm(r: integer; v: integer32); options(val_param); internal;
var
  high, low: integer32;
begin
  high := rshft(v, 16) & 16#FFFF;
  low := v & 16#FFFF;
  if (high = 0) or else (low = 0) or else (high = 16#FFFF) or else
     (low = 16#FFFF) or else is_mask(v) then begin
    s('	mov	w~'); n(r); s(', #~'); n(v); eol;
  end
  else begin
    s('	mov	w~'); n(r); s(', #~'); n(low); eol;
    s('	movk	w~'); n(r); s(', #~'); n(high); l(', lsl #16~');
  end;
end;

{ near - x register r := register `from' (29, or 31 for SP) plus off. }

procedure near(r, from: integer; off: integer32); options(val_param); internal;
var
  a: integer32;
begin
  a := abs(off);
  if (a = 0) and then (r = from) then
    return;
  if a < 4096 then begin
    if off < 0 then s('	sub	x~') else s('	add	x~');
    n(r);
    if from = 31 then s(', sp, #~') else begin s(', x~'); n(from); s(', #~'); end;
    n(a);
    eol;
  end
  else begin
    imm(16, a);
    if off < 0 then s('	sub	x~') else s('	add	x~');
    n(r);
    if from = 31 then s(', sp, ~') else begin s(', x~'); n(from); s(', ~'); end;
    l('w16, uxtw~');
  end;
end;

{ temp_op - `op reg, [sp, #slot]'. }

procedure temp_op(in op: univ text_t; reg: char; r: integer; slot: integer32); options(val_param); internal;
begin
  if sp_moves then begin
    near(17, 29, out_max + slot - (frame - 16));
    c(chr(9)); s(op); c(chr(9)); c(reg); n(r); l(', [x17]~');
  end
  else if out_max + slot > 4080 then begin
    near(17, 31, out_max + slot);
    c(chr(9)); s(op); c(chr(9)); c(reg); n(r); l(', [x17]~');
  end
  else begin
    c(chr(9)); s(op); c(chr(9)); c(reg); n(r); s(', [sp, #~'); n(out_max + slot); l(']~');
  end;
end;

{ same_name - identifier p is t, which ends in a tilde. }

function same_name(p: np; in t: univ text_t): boolean; options(val_param); internal;
var
  i: integer;
begin
  same_name := false;
  for i := 1 to p^.idnt_len do
    if p^.idnt_name[i] <> t[i] then
      return;
  same_name := t[p^.idnt_len + 1] = '~';
end;

{ old_cell - the label of a cell like this that the unit has, or 0;
  new_cell - notes it as written at label k. }

function old_cell(kind: integer; key: np; flags, count: integer; sig: integer32): integer32;
    options(val_param); internal;
var
  i: integer;
begin
  old_cell := 0;
  if writing then
    for i := 1 to n_cells do
      if (cells[i].key = key) and then (cells[i].kind = kind) and then
         (cells[i].flags = flags) and then
         (cells[i].count = count) and then (cells[i].sig = sig) then
        old_cell := cells[i].where;
end;

procedure new_cell(kind: integer; key: np; flags, count: integer; sig, k: integer32);
    options(val_param); internal;
begin
  if writing and then (n_cells < max_cells) then begin
    n_cells := n_cells + 1;
    cells[n_cells].kind := kind;
    cells[n_cells].key := key;
    cells[n_cells].flags := flags;
    cells[n_cells].count := count;
    cells[n_cells].sig := sig;
    cells[n_cells].where := k;
  end;
end;

procedure cell_start(k: integer32); options(val_param); internal;
begin
  l('	.pushsection ".data","aw",@progbits~');
  l('	.p2align 2~');
  lab(k); l(':~');
end;

{ load_cell - the contents of cell k into w register r. }

procedure load_cell(r: integer; k: integer32); options(val_param); internal;
begin
  s('	adrp	x~'); n(r); s(', ~'); lab(k); eol;
  s('	ldr	w~'); n(r); s(', [x~'); n(r); s(', :lo12:~'); lab(k); l(']~');
end;

{ cell_of - the longword that leads to symbol p (3.3): its label; cell -
  its contents into w register r. }

function cell_of(p: np): integer32; options(val_param); internal;
var
  k: integer32;
begin
  k := old_cell(1, p, 0, 0, 0);
  if k = 0 then begin
    k := new_label;
    cell_start(k);
    s('	.word	~'); name(p); eol;
    l('	.popsection~');
    new_cell(1, p, 0, 0, 0, k);
  end;
  cell_of := k;
end;

procedure cell(r: integer; p: np); options(val_param); internal;
begin
  load_cell(r, cell_of(p));
end;

{ ---- the unit's sections (#section) ---- }

{ is_named - code or data section sect is not the unit's own, .text or
  .data. }

function is_named(sect: np): boolean; options(val_param); internal;
var
  p: np;
begin
  p := sect^.xp[2];
  is_named := not same_name(p, '.text~') and then not same_name(p, '.data~');
end;

{ is_pure - data section sect is pure (10.2): at a fixed distance from the
  text.  Capitals and small letters count as the same. }

function is_pure(sect: np): boolean; options(val_param); internal;
var
  p: np;
  t: string;
  i, k: integer;
  ch: char;
begin
  p := sect^.xp[2];
  is_pure := true;
  if not is_named(sect) or else same_name(p, 'data$~') or else same_name(p, 'DATA$~') then
    return;
  t := '_pure_data$';
  k := p^.idnt_len - 11;
  if k >= 0 then begin
    for i := 1 to 11 do begin
      ch := p^.idnt_name[k + i];
      if (ch >= 'A') and then (ch <= 'Z') then
        ch := chr(ord(ch) + 32);
      if ch <> t[i] then
        is_pure := false;
    end;
  end
  else
    is_pure := false;
end;

{ section_name - .DCC.NAME, or .DCC for the unit's own: what follows the
  kind of section in an output section's name. }

procedure section_name(sect: np); options(val_param); internal;
var
  i: integer;
begin
  s('.DCC~');
  if is_named(sect) then begin
    c('.');
    for i := 1 to sect^.xp[2]^.idnt_len do
      c(sect^.xp[2]^.idnt_name[i]);
  end;
end;

{ data_label - the label from which displacements in data section sect
  count. }

procedure data_label(sect: np); options(val_param); internal;
var
  i: integer;
begin
  if is_named(sect) then begin
    s('".Ldcc.data.~');
    for i := 1 to sect^.xp[2]^.idnt_len do
      c(sect^.xp[2]^.idnt_name[i]);
    c('"');
  end
  else
    s('.Ldcc.data~');
end;

{ data_cell - w register r := the start of data section sect, which is not
  pure, from its cell (3.3). }

procedure data_cell(r: integer; sect: np); options(val_param); internal;
var
  k: integer32;
begin
  k := old_cell(2, sect, 0, 0, 0);
  if k = 0 then begin
    k := new_label;
    cell_start(k);
    s('	.word	~'); data_label(sect); eol;
    l('	.popsection~');
    new_cell(2, sect, 0, 0, 0, k);
  end;
  load_cell(r, k);
end;

{ x_part - a section's variables of the x kinds lie behind the others.
  The displacements count from the section's label, which has the section's
  xl[4] (0 or less) before it. }

function x_part(sect: np): integer32; options(val_param); internal;
begin
  x_part := sect^.xl[5];
end;

{ section_of - the data section of the unit's variable v. }

function section_of(v: np): np; options(val_param); internal;
begin
  section_of := v^.xp[5]^.xp[48];
end;

{ static_off - where the unit's variable v is in its section. }

function static_off(v: np): integer32; options(val_param); internal;
begin
  if (v^.vr_vat = xstatic_vat) or else (v^.vr_vat = xextrndef_vat) then
    static_off := v^.xl[14] + x_part(section_of(v))
  else
    static_off := v^.xl[14];
end;

{ in_data - address constant p, relative or absolute (without -PIC), is of
  the unit's own data: then sect is the section and off the displacement
  there. }

function in_data(p: np; out sect: np; out off: integer32): boolean; options(val_param); internal;
var
  v: np;
  k: integer;
begin
  in_data := false;
  if p^.kind = addr_con then begin
    k := ord(p^.xc[20]);
    v := p^.xp[2];
    off := p^.xl[3];
  end
  else begin
    k := p^.xw[10];
    v := p^.xp[3];
    off := p^.xl[4];
  end;
  if v^.kind = data_section then begin
    sect := v;
    if k = 1 then
      off := off + x_part(sect);
    in_data := true;
  end
  else if v^.kind = var_name then
    if (v^.vr_vat = static_vat) or else (v^.vr_vat = xstatic_vat) then begin
      { One that had no size yet, or was declared extern first. }
      sect := section_of(v);
      if (k <> 1) and then (k <> 10) then
        off := off + static_off(v)
      else if k = 1 then
        off := off + x_part(sect);
      in_data := true;
    end;
end;

{ ---- types ---- }

function size_of_class(k: integer): integer32; options(val_param); internal;
begin
  case k of
    rlen_byte: size_of_class := 1;
    rlen_word: size_of_class := 2;
    rlen_long, rlen_addr, rlen_r4: size_of_class := 4;
    rlen_r8, rlen_c8: size_of_class := 8;
    rlen_c16: size_of_class := 16;
    otherwise size_of_class := 0;
  end;
end;

function is_int(p: np): boolean; options(val_param); internal;
begin
  is_int := p^.kind in [blogical_ob..char_ob, char16_ob, binteger_ob];
end;

function is_tree(p: np): boolean; options(val_param); internal;
begin
  is_tree := (p^.kind = tree_node) or else (p^.kind = gen_tree_node) or else (p^.kind = cmp_tree_node);
end;

{ class_of - the register class of p's own value; its size too. }

function class_of(p: np; out size: integer32; out signed: boolean): integer; options(val_param); internal;
var
  t: texp_t;
begin
  signed := false;
  if is_tree(p) and then (p^.tr_rlen <> rlen_agg) then begin
    class_of := p^.tr_rlen;
    size := size_of_class(p^.tr_rlen);
    signed := p^.xb[15].b14;
    return;
  end;
  if p^.kind = real_ob then begin
    class_of := rlen_r4;
    size := 4;
    return;
  end;
  if p^.kind = dpreal_ob then begin
    class_of := rlen_r8;
    size := 8;
    return;
  end;
  if is_int(p) then begin
    class_of := rlen_long;
    size := 4;
    signed := true;
    return;
  end;
  if (p^.kind = addr_con) or else (p^.kind = reloc_absolute_addr_con) then begin
    { type_exp gives the type of what is at the address }
    class_of := rlen_addr;
    size := 4;
    return;
  end;
  type_exp(p, addr(t));
  size := t.size;
  signed := t.low < 0;
  class_of := rlen_agg;
  if t.base <> nil then
    case t.base^.kind of
      real_type:
        if t.size = 4 then class_of := rlen_r4 else class_of := rlen_r8;
      record_type, array_type, char_array_type, char_string_con_type, varying_type, set_type:
        ;
      ptr_type, univ_ptr_type:
        class_of := rlen_addr;
      otherwise
        case t.size of
          1: class_of := rlen_byte;
          2: class_of := rlen_word;
          4: class_of := rlen_long;
          otherwise ;
        end;
    end;
end;

{ ---- registers and places ---- }

{ rg - register r for class k: w, s or d.  31 is the zero register.  Real
  numbers' 8 to 15 are 16 to 23, as a callee has to keep d8 to d15. }

procedure rg(k, r: integer); options(val_param); internal;
begin
  if (k = rlen_r4) or else (k = rlen_r8) then begin
    if k = rlen_r4 then c('s') else c('d');
    if r > 7 then n(r + 8) else n(r);
  end
  else if r = 31 then
    s('wzr~')
  else begin
    c('w');
    n(r);
  end;
end;

{ op2, op3 - `op r, ra' and `op r, ra, rb' of class k; opi - with a constant. }

procedure op2(in op: univ text_t; k, r, ra: integer); options(val_param); internal;
begin
  c(chr(9)); s(op); c(chr(9)); rg(k, r); s(', ~'); rg(k, ra); eol;
end;

procedure op3(in op: univ text_t; k, r, ra, rb: integer); options(val_param); internal;
begin
  c(chr(9)); s(op); c(chr(9)); rg(k, r); s(', ~'); rg(k, ra); s(', ~'); rg(k, rb); eol;
end;

procedure opi(in op: univ text_t; r, ra: integer; v: integer32); options(val_param); internal;
begin
  c(chr(9)); s(op); s('	w~'); n(r); s(', w~'); n(ra); s(', #~'); n(v); eol;
end;

{ shift_by, shift - w register r shifted by the constant v, or by register
  r + 1: to the left (ext_none), or to the right as ext says how r was
  widened.  The 68020 takes a count modulo 64, and a longword is empty (or
  all sign) from 32 on; so the variable ones are done in the x registers. }

procedure shift_by(ext, r: integer; v: integer32); options(val_param); internal;
begin
  v := v & 63;
  if v = 0 then
    return;
  if ext = ext_signed then begin
    if v > 31 then
      v := 31;
    opi('asr~', r, r, v);
  end
  else if v > 31 then
    imm(r, 0)
  else if ext = ext_unsigned then
    opi('lsr~', r, r, v)
  else
    opi('lsl~', r, r, v);
end;

procedure shift(ext, r: integer); options(val_param); internal;

  procedure x_regs(in op: univ text_t);
  begin
    c(chr(9)); s(op); s('	x~'); n(r); s(', x~'); n(r); s(', x~'); n(r + 1); eol;
  end;

begin
  case ext of
    ext_signed: begin
      s('	sxtw	x~'); n(r); s(', w~'); n(r); eol;
      x_regs('asr~');
    end;
    ext_unsigned: begin
      op2('mov~', rlen_long, r, r);
      x_regs('lsr~');
    end;
    otherwise
      x_regs('lsl~');
  end;
  { The upper half is empty, as in any w register. }
  if ext <> ext_unsigned then
    op2('mov~', rlen_long, r, r);
end;

procedure move(k, r, ra: integer); options(val_param); internal;
begin
  if r <> ra then
    if (k = rlen_r4) or else (k = rlen_r8) then
      op2('fmov~', k, r, ra)
    else begin
      s('	mov	x~'); n(r); s(', x~'); n(ra); eol;
    end;
end;

{ add_const - w register r := ra + v. }

procedure add_const(r, ra: integer; v: integer32); options(val_param); internal;
var
  a: integer32;
begin
  a := abs(v);
  if (v = 0) and then (r = ra) then
    return;
  if (a >= 0) and then (a < 4096) then
    if v < 0 then opi('sub~', r, ra, a) else opi('add~', r, ra, a)
  else begin
    imm(16, v);
    op3('add~', rlen_long, r, ra, 16);
  end;
end;

{ power_of - the n for which v is 2 ** n, or -1. }

function power_of(v: integer32): integer; options(val_param); internal;
var
  i: integer;
begin
  power_of := -1;
  for i := 0 to 30 do
    if v = lshft(1, i) then
      power_of := i;
end;

{ reach - m as one load or store of size bytes can have it; x16 and x17
  lost. }

procedure reach(var m: place_t; size: integer32); internal;
var
  o: integer32;
begin
  if m.base = on_a6 then begin
    o := m.off - a6_off;
    { x29 is frame - 16 above SP. }
    if not sp_moves and then (frame - 16 + o >= 0) and then
       ((frame - 16 + o) mod size = 0) then begin
      m.base := on_sp;
      m.off := frame - 16 + o;
    end
    else begin
      m.base := on_x29;
      m.off := o;
    end;
  end;
  if m.base = on_data then begin
    s('	adrp	x17, ~'); data_label(m.sect); if m.off >= 0 then c('+'); n(m.off); eol;
    if (m.off - m.sect^.xl[4]) mod size = 0 then
      return;
    s('	add	x17, x17, :lo12:~'); data_label(m.sect); if m.off >= 0 then c('+'); n(m.off); eol;
    m.base := 17;
    m.off := 0;
  end;
  if (m.off >= 0) and then (m.off mod size = 0) and then (m.off div size < 4096) then
    return;
  if (m.off >= -256) and then (m.off < 256) then
    return;
  near(17, m.base, m.off);
  m.base := 17;
  m.off := 0;
end;

{ mem - the operand that reach made. }

procedure mem(var m: place_t); internal;
begin
  if m.base = on_data then begin
    s('[x17, :lo12:~'); data_label(m.sect); if m.off >= 0 then c('+'); n(m.off);
  end
  else begin
    if m.base = on_sp then s('[sp~') else begin s('[x~'); n(m.base); end;
    if m.off <> 0 then begin
      s(', #~'); n(m.off);
    end;
  end;
  c(']');
end;

{ is_known - register r has what is at m already; note_known - it has now. }

function is_known(r, size: integer; var m: place_t): boolean; options(val_param); internal;
begin
  is_known := (known_line = line_count) and then (known_r = r) and then (known_size = size) and then
              (known_base = m.base) and then (known_off = m.off);
end;

procedure note_known(r, size: integer; var m: place_t); options(val_param); internal;
begin
  if ((m.base = on_sp) or else (m.base = on_x29)) and then (r <> 31) then begin
    known_r := r;
    known_size := size;
    known_base := m.base;
    known_off := m.off;
    known_line := line_count;
  end;
end;

{ ld, st - register r, class k, from or to place m; widened to 32 bits when
  ext says so.  ldx, stx - all 64 bits of x register r. }

procedure ld(k, r: integer; m: place_t; ext: integer); options(val_param); internal;
var
  whole: boolean;
begin
  reach(m, size_of_class(k));
  whole := (k = rlen_long) or else (k = rlen_addr);
  if whole and then is_known(r, 4, m) then
    return;
  case k of
    rlen_byte: if ext = ext_signed then s('	ldrsb	~') else s('	ldrb	~');
    rlen_word: if ext = ext_signed then s('	ldrsh	~') else s('	ldrh	~');
    rlen_long, rlen_addr, rlen_r4, rlen_r8: s('	ldr	~');
    otherwise nope('a load of class~', k);
  end;
  rg(k, r); s(', ~'); mem(m); eol;
  if whole then
    note_known(r, 4, m);
end;

procedure st(k, r: integer; m: place_t); options(val_param); internal;
begin
  reach(m, size_of_class(k));
  case k of
    rlen_byte: s('	strb	~');
    rlen_word: s('	strh	~');
    rlen_long, rlen_addr, rlen_r4, rlen_r8: s('	str	~');
    otherwise nope('a store of class~', k);
  end;
  rg(k, r); s(', ~'); mem(m); eol;
  if ((k = rlen_long) or else (k = rlen_addr)) and then not half_loose then
    note_known(r, 4, m);
end;

procedure ldx(r: integer; m: place_t); options(val_param); internal;
begin
  reach(m, 8);
  if is_known(r, 8, m) then
    return;
  s('	ldr	x~'); n(r); s(', ~'); mem(m); eol;
  note_known(r, 8, m);
end;

procedure stx(r: integer; m: place_t); options(val_param); internal;
begin
  reach(m, 8);
  s('	str	x~'); n(r); s(', ~'); mem(m); eol;
  note_known(r, 8, m);
end;

{ slot_place - a temporary; keep, back - the value of class k in register r
  to and from one, all 64 bits of an x register. }

function slot_place(slot: integer32): place_t; options(val_param); internal;
var
  m: place_t;
begin
  m.base := on_sp;
  m.off := out_max + slot;
  m.sect := nil;
  if sp_moves then begin
    m.base := on_x29;
    m.off := m.off - (frame - 16);
  end;
  slot_place := m;
end;

procedure keep(k, r: integer; slot: integer32); options(val_param); internal;
begin
  if (k = rlen_r4) or else (k = rlen_r8) then
    st(k, r, slot_place(slot))
  else
    stx(r, slot_place(slot));
end;

procedure back(k, r: integer; slot: integer32); options(val_param); internal;
begin
  if (k = rlen_r4) or else (k = rlen_r8) then
    ld(k, r, slot_place(slot), ext_none)
  else
    ldx(r, slot_place(slot));
end;

{ frame_place - displacement disp from A6; r may be lost. }

procedure frame_place(disp: integer32; r: integer; out m: place_t); options(val_param); internal;
begin
  m.sect := nil;
  if in_block and then (disp >= 8) then begin
    ldx(r, slot_place(block_slot));
    m.base := r;
    m.off := disp - 8;
  end
  else begin
    m.base := on_a6;
    m.off := disp;
  end;
end;

procedure data_place(sect: np; off: integer32; r: integer; out m: place_t);
    options(val_param); internal;
begin
  if is_pure(sect) then begin
    m.base := on_data;
    m.sect := sect;
    m.off := off;
  end
  else begin
    data_cell(r, sect);
    m.base := r;
    m.sect := nil;
    m.off := off;
  end;
end;

{ address - x register r := the address of place m; 32 bits. }

procedure address(m: place_t; r: integer); options(val_param); internal;
begin
  if m.base = on_a6 then
    near(r, 29, m.off - a6_off)
  else if m.base = on_data then begin
    s('	adrp	x~'); n(r); s(', ~'); data_label(m.sect); if m.off >= 0 then c('+'); n(m.off); eol;
    s('	add	x~'); n(r); s(', x~'); n(r); s(', :lo12:~'); data_label(m.sect);
    if m.off >= 0 then c('+'); n(m.off); eol;
  end
  else if (m.base = on_sp) or else (m.base = on_x29) then
    near(r, m.base, m.off)
  else
    add_const(r, m.base, m.off);
end;

{ widen - w register r, a value of class k, to 32 bits. }

procedure widen(k, r, ext: integer); options(val_param); internal;
begin
  if ext <> ext_none then
    if k = rlen_byte then begin
      if ext = ext_signed then op2('sxtb~', rlen_long, r, r) else op2('uxtb~', rlen_long, r, r);
    end
    else if k = rlen_word then begin
      if ext = ext_signed then op2('sxth~', rlen_long, r, r) else op2('uxth~', rlen_long, r, r);
    end;
end;

{ widened - constant v of class k likewise. }

function widened(v: integer32; k, ext: integer): integer32; options(val_param); internal;
var
  m: integer32;
begin
  widened := v;
  if (k <> rlen_byte) and then (k <> rlen_word) then
    return;
  if ext = ext_none then
    return;
  if k = rlen_byte then m := 16#80 else m := 16#8000;
  v := v & (2 * m - 1);
  if (ext = ext_signed) and then (v >= m) then
    v := v - 2 * m;
  widened := v;
end;

function ext_of(signed: boolean): integer; options(val_param); internal;
begin
  if signed then ext_of := ext_signed else ext_of := ext_unsigned;
end;

{ copy_bytes - size bytes from place f to place t; x registers r to r + 3
  lost. }

procedure copy_bytes(t, f: place_t; size: integer32; r: integer); options(val_param); internal;
var
  k, at: integer32;
  pairs: boolean;

  procedure settle(var m: place_t; r: integer);
  begin
    if m.base = on_a6 then begin
      m.off := m.off - a6_off;
      m.base := on_x29;
      if not sp_moves and then (m.off < -200) and then (frame - 16 + m.off >= 0) and then
         (frame - 16 + m.off < 400) then begin
        m.off := frame - 16 + m.off;
        m.base := on_sp;
      end;
    end;
    if (m.base = on_data) or else (m.off < -200) or else (m.off >= 400) then begin
      address(m, r);
      m.base := r;
      m.off := 0;
    end;
  end;

begin
  at := 0;
  if size > 96 then begin
    address(f, r + 3);
    address(t, r + 2);
    imm(r + 1, size div 8);
    k := new_label;
    lab(k); l(':~');
    s('	ldr	x~'); n(r); s(', [x~'); n(r + 3); l('], #8~');
    s('	str	x~'); n(r); s(', [x~'); n(r + 2); l('], #8~');
    s('	subs	w~'); n(r + 1); s(', w~'); n(r + 1); l(', #1~');
    s('	b.ne	~'); lab(k); eol;
    f.base := r + 3;
    f.off := 0;
    t.base := r + 2;
    t.off := 0;
    size := size mod 8;
  end
  else if size > 8 then begin
    settle(f, r + 3);
    settle(t, r + 2);
  end;
  pairs := (f.off mod 8 = 0) and then (t.off mod 8 = 0) and then (f.base <> on_data) and then
           (t.base <> on_data);
  while pairs and then (size - at >= 16) do begin
    s('	ldp	x~'); n(r); s(', x~'); n(r + 1); s(', ~'); mem(f); eol;
    s('	stp	x~'); n(r); s(', x~'); n(r + 1); s(', ~'); mem(t); eol;
    f.off := f.off + 16;
    t.off := t.off + 16;
    at := at + 16;
  end;
  while size - at >= 8 do begin
    ldx(r, f);
    stx(r, t);
    f.off := f.off + 8;
    t.off := t.off + 8;
    at := at + 8;
  end;
  if size - at >= 4 then begin
    ld(rlen_long, r, f, ext_none);
    st(rlen_long, r, t);
    f.off := f.off + 4;
    t.off := t.off + 4;
    at := at + 4;
  end;
  if size - at >= 2 then begin
    ld(rlen_word, r, f, ext_none);
    st(rlen_word, r, t);
    f.off := f.off + 2;
    t.off := t.off + 2;
    at := at + 2;
  end;
  if size - at >= 1 then begin
    ld(rlen_byte, r, f, ext_none);
    st(rlen_byte, r, t);
  end;
end;

{ ---- evaluation ----

  A value goes to a register r that the caller names, w, s or d by its class;
  its evaluation may change registers r and above up to 15 and x16, x17, and
  none below.  A call changes them all: what is needed after one is kept in
  the frame (`calls').  Variables are never in a register from one statement
  to the next. }

procedure val(p: np; k, r: integer); options(val_param); internal; forward;
procedure valx(p: np; k, ext, r: integer); options(val_param); internal; forward;
procedure where(p: np; r: integer; out m: place_t); options(val_param); internal; forward;
procedure call(p: np; r: integer; loose: boolean); options(val_param); internal; forward;
procedure pointed(p: np; r: integer; out m: place_t); options(val_param); internal; forward;

{ memo_of - the number of shared value p, once it was evaluated; else 0. }

function memo_of(p: np): integer; options(val_param); internal;
var
  i: integer;
begin
  i := n_memo;
  while (i > 0) and then (memo_node[i] <> p) do
    i := i - 1;
  memo_of := i;
end;

{ calls - there is a call to make for p. }

function calls(p: np): boolean; options(val_param); internal;
var
  i: integer;
begin
  calls := false;
  if is_tree(p) then begin
    if (p^.xw[8] > 1) and then (memo_of(p) > 0) then
      return;
    if (p^.tr_op = call_top) or else (p^.tr_op = func_call_top) then begin
      calls := true;
      return;
    end;
    for i := 1 to p^.tr_count do
      if calls(p^.tr_opnd[i]) then begin
        calls := true;
        return;
      end;
  end
  else
    case p^.kind of
      ptr_node, disp_node, sym_disp_node: calls := calls(p^.xp[6]);
      dindex_node: calls := calls(p^.xp[6]) or else calls(p^.xp[9]);
      otherwise ;
    end;
end;

{ still - p is an object at an address that nothing changes. }

function still(p: np): boolean; options(val_param); internal;
begin
  while (p^.kind = disp_node) or else (p^.kind = sym_disp_node) do
    p := p^.xp[6];
  still := (p^.kind in [db_register, sb_register, addr_con, reloc_absolute_addr_con, function_blk,
               procedure_blk, entry_blk]) or else
           ((p^.kind = var_name) and then (p^.vr_vat <> param_vat));
end;

procedure adr(p: np; r: integer); options(val_param); internal;
var
  m: place_t;
begin
  where(p, r, m);
  address(m, r);
end;

{ two - the values of a and b, of classes ka and kb, widened as xa and xb
  say, in registers r and r + 1. }

procedure two(a: np; ka, xa: integer; b: np; kb, xb, r: integer); options(val_param); internal;
var
  t, saved: integer32;
begin
  if calls(b) or else (r > 8) then begin
    saved := temp_now;
    valx(a, ka, xa, r);
    t := temp(8);
    keep(ka, r, t);
    valx(b, kb, xb, r);
    move(kb, r + 1, r);
    back(ka, r, t);
    temp_now := saved;
  end
  else begin
    valx(a, ka, xa, r);
    valx(b, kb, xb, r + 1);
  end;
end;

{ index - m := the place that value b points to, further by value i of class
  k times 2 ** scale. }

procedure index(b, i: np; k, scale, r: integer; out m: place_t); options(val_param); internal;
var
  t, saved: integer32;
begin
  pointed(b, r, m);
  if is_int(i) then begin
    t := i^.int_value;
    if k <> rlen_long then
      t := widened(t, rlen_word, ext_signed);
    m.off := m.off + lshft(t, scale);
    return;
  end;
  if k <> rlen_long then
    k := rlen_word;
  if (m.base = on_a6) and then not calls(i) then begin
    valx(i, k, ext_signed, r);
    s('	add	w~'); n(r); s(', w29, w~'); n(r);
    m.off := m.off - a6_off;
  end
  else begin
    if m.base < 0 then begin
      address(m, r);
      m.off := 0;
    end
    else if m.base > 15 then begin
      address(m, r);
      m.off := 0;
    end;
    if calls(i) or else (r > 8) then begin
      saved := temp_now;
      t := temp(8);
      keep(rlen_addr, r, t);
      valx(i, k, ext_signed, r);
      move(k, r + 1, r);
      back(rlen_addr, r, t);
      temp_now := saved;
    end
    else
      valx(i, k, ext_signed, r + 1);
    s('	add	w~'); n(r); s(', w~'); n(r); s(', w~'); n(r + 1);
  end;
  if scale <> 0 then begin
    s(', lsl #~'); n(scale);
  end;
  eol;
  m.base := r;
  m.sect := nil;
end;

{ is_address - p is an address constant, a value and no object. }

function is_address(p: np): boolean; options(val_param); internal;
begin
  is_address := (p^.kind = addr_con) or else (p^.kind = reloc_absolute_addr_con);
end;

{ address_of_address - x register r := where address constant p is: its
  cell, as cc's `pea cell', or a copy when it has none. }

procedure address_of_address(p: np; r: integer); options(val_param); internal;
var
  sect, sym: np;
  t: integer32;
  m: place_t;
begin
  if p^.kind = addr_con then begin
    sym := p^.xp[2];
    t := p^.xl[3];
  end
  else begin
    sym := p^.xp[3];
    t := p^.xl[4];
  end;
  if (t = 0) and then not in_data(p, sect, t) then begin
    t := cell_of(get_name(sym));
    s('	adrp	x~'); n(r); s(', ~'); lab(t); eol;
    s('	add	x~'); n(r); s(', x~'); n(r); s(', :lo12:~'); lab(t); eol;
  end
  else begin
    val(p, rlen_addr, r);
    m := slot_place(perm(8));
    st(rlen_addr, r, m);
    address(m, r);
  end;
end;

{ pointed - the place that value p, an address, points to. }

procedure pointed;
var
  y: np;
  v: integer32;
begin
  if is_tree(p) and then (p^.xw[8] <= 1) and then (p^.tr_rlen in [rlen_long, rlen_addr]) then
    case p^.tr_op of
      addr_top: begin
        if is_address(p^.tr_opnd[1]) then begin
          address_of_address(p^.tr_opnd[1], r);
          m.base := r;
          m.off := 0;
          m.sect := nil;
        end
        else
          where(p^.tr_opnd[1], r, m);
        return;
      end;
      index_top: begin
        index(p^.tr_opnd[1], p^.tr_opnd[2], p^.tr_w26, 0, r, m);
        return;
      end;
      add_top, sub_top: begin
        y := p^.tr_opnd[2];
        if is_int(y) and then (abs(y^.int_value) < 4096) and then (y^.int_value > -4096) then begin
          v := y^.int_value;
          if p^.tr_op = sub_top then
            v := -v;
          pointed(p^.tr_opnd[1], r, m);
          m.off := m.off + v;
          return;
        end;
      end;
      otherwise ;
    end
  else if p^.kind in [addr_con, reloc_absolute_addr_con, db_register, sb_register, function_blk,
                      procedure_blk, entry_blk] then begin
    where(p, r, m);
    return;
  end;
  val(p, rlen_addr, r);
  m.base := r;
  m.off := 0;
  m.sect := nil;
end;

{ cond - condition code k (il.ins.pas's cond_) as aarch64's; for real
  numbers the ones that are false when unordered. }

procedure cond(k: integer; real_op, inverse: boolean); options(val_param); internal;
begin
  if inverse then
    if odd(k) then k := k - 1 else k := k + 1;
  { After fcmp an ordered `less' is mi and `less or equal' ls; their
    complements are taken from those. }
  if real_op then
    case k of
      cond_lt, cond_cs:
        if inverse then s('lt~') else s('mi~');
      cond_le, cond_ls:
        if inverse then s('le~') else s('ls~');
      cond_ge, cond_cc:
        if inverse then s('pl~') else s('ge~');
      cond_gt, cond_hi:
        if inverse then s('hi~') else s('gt~');
      cond_eq: s('eq~');
      cond_ne: s('ne~');
      otherwise nope('a real comparison~', k);
    end
  else
    case k of
      cond_hi: s('hi~');
      cond_ls: s('ls~');
      cond_cc: s('hs~');
      cond_cs: s('lo~');
      cond_ne: s('ne~');
      cond_eq: s('eq~');
      cond_pl: s('pl~');
      cond_mi: s('mi~');
      cond_ge: s('ge~');
      cond_lt: s('lt~');
      cond_gt: s('gt~');
      cond_le: s('le~');
      otherwise nope('a condition~', k);
    end;
end;

{ compare - the flags of comparison p; or true when they are those of
  comparing w register r with 0 for equality, which is left to do. }

function compare(p: np; r: integer): boolean; options(val_param); internal;
var
  k, x: integer;
  again, out, v: integer32;
  a, b: np;
  same: boolean;
begin
  compare := false;
  k := p^.tr_w26;
  a := p^.tr_opnd[1];
  b := p^.tr_opnd[2];
  if p^.tr_op = agg_compare_top then begin
    { Byte by byte: the third register counts. }
    if r > 11 then
      nope('a comparison so deep as~', r);
    if calls(b) then begin
      again := temp(8);
      adr(a, r);
      keep(rlen_addr, r, again);
      adr(b, r + 1);
      back(rlen_addr, r, again);
    end
    else begin
      adr(a, r);
      adr(b, r + 1);
    end;
    imm(r + 2, p^.xl[5]);
    again := new_label;
    out := new_label;
    lab(again); l(':~');
    s('	ldrb	w~'); n(r + 3); s(', [x~'); n(r); l('], #1~');
    s('	ldrb	w~'); n(r + 4); s(', [x~'); n(r + 1); l('], #1~');
    s('	cmp	w~'); n(r + 3); s(', w~'); n(r + 4); eol;
    s('	b.ne	~'); lab(out); eol;
    opi('sub~', r + 2, r + 2, 1);
    s('	cbnz	w~'); n(r + 2); s(', ~'); lab(again); eol;
    lab(out); l(':~');
  end
  else if p^.tr_op = f_compare_top then begin
    two(a, k, ext_none, b, k, ext_none, r);
    op2('fcmp~', k, r, r + 1);
  end
  else begin
    if (k = rlen_r4) or else (k = rlen_r8) or else (k > rlen_r8) then
      nope('a comparison of class~', k);
    x := ext_of(p^.tr_w28 >= cond_pl);
    if is_int(b) or else (b^.kind = nil_ob) then begin
      v := 0;
      if b^.kind <> nil_ob then
        v := widened(b^.int_value, k, x);
      if (v > -4096) and then (v < 4096) then begin
        valx(a, k, x, r);
        if (v = 0) and then ((p^.tr_w28 = cond_eq) or else (p^.tr_w28 = cond_ne)) then
          compare := true
        else begin
          same := known_line = line_count;
          if v < 0 then s('	cmn	w~') else s('	cmp	w~');
          n(r); s(', #~'); n(abs(v)); eol;
          if same then
            known_line := line_count;
        end;
        return;
      end;
    end;
    two(a, k, x, b, k, x, r);
    op2('cmp~', rlen_long, r, r + 1);
  end;
end;

function is_compare(p: np): boolean; options(val_param); internal;
begin
  is_compare := is_tree(p) and then (p^.tr_op in [compare_top, f_compare_top, agg_compare_top]);
end;

{ divide - w register r by r + 1, for a quotient or a remainder; r + 2 lost. }

procedure divide(signed, rest, known: boolean; r: integer); options(val_param); internal;
var
  k: integer32;
  q: integer;
begin
  if not known then begin
    k := new_label;
    s('	cbnz	w~'); n(r + 1); s(', ~'); lab(k); eol;
    l('	brk	#5~');
    lab(k); l(':~');
  end;
  if rest then q := r + 2 else q := r;
  if signed then op3('sdiv~', rlen_long, q, r, r + 1) else op3('udiv~', rlen_long, q, r, r + 1);
  if rest then begin
    s('	msub	w~'); n(r); s(', w~'); n(q); s(', w~'); n(r + 1); s(', w~'); n(r); eol;
  end;
end;

{ convert - register r from class k to class t, one of them real.  Only a
  longword is ever unsigned here, as in cg_tree_$needs_lib_support. }

procedure convert(k, t: integer; signed: boolean; r: integer); options(val_param); internal;
begin
  if k = t then
    return;
  if (k = rlen_r4) or else (k = rlen_r8) then begin
    if (t = rlen_r4) or else (t = rlen_r8) then
      s('	fcvt	~')
    else if signed or else (t <> rlen_long) then
      s('	fcvtzs	~')
    else
      s('	fcvtzu	~');
  end
  else begin
    widen(k, r, ext_signed);
    if signed or else (k <> rlen_long) then s('	scvtf	~') else s('	ucvtf	~');
  end;
  rg(t, r); s(', ~'); rg(k, r); eol;
end;

{ real_const - the double p holds as class k in register r. }

procedure real_const(p: np; k, r: integer); options(val_param); internal;
var
  i: integer;
  part: array [0..3] of integer32;
  begun: boolean;
begin
  part[0] := p^.bits[2] & 16#FFFF;
  part[1] := rshft(p^.bits[2], 16) & 16#FFFF;
  part[2] := p^.bits[1] & 16#FFFF;
  part[3] := rshft(p^.bits[1], 16) & 16#FFFF;
  begun := false;
  for i := 0 to 3 do
    if part[i] <> 0 then begin
      if begun then s('	movk	x~') else s('	movz	x~');
      n(r); s(', #~'); n(part[i]);
      if i > 0 then begin s(', lsl #~'); n(16 * i); end;
      eol;
      begun := true;
    end;
  s('	fmov	~'); rg(rlen_r8, r);
  if begun then begin s(', x~'); n(r); end else s(', xzr~');
  eol;
  if k = rlen_r4 then
    convert(rlen_r8, rlen_r4, true, r)
  else if k <> rlen_r8 then
    nope('a real constant as class~', k);
end;

{ with_const - register r := value x of class k op constant v, when one
  instruction can do that. }

function with_const(op: il_$top_t; x: np; k: integer; v: integer32; r: integer): boolean;
    options(val_param);
    internal;
var
  a: integer32;
begin
  with_const := false;
  a := abs(v);
  case op of
    add_top, sub_top: begin
      if (a < 0) or else (a >= 4096) then
        return;
      val(x, k, r);
      if op = sub_top then
        v := -v;
      if v < 0 then opi('sub~', r, r, a) else if v > 0 then opi('add~', r, r, a);
    end;
    and_top, or_top, eor_top, set_and_top, set_or_top: begin
      if not is_mask(v) then
        return;
      val(x, k, r);
      if (op = and_top) or else (op = set_and_top) then s('	and	w~')
      else if op = eor_top then s('	eor	w~')
      else s('	orr	w~');
      n(r); s(', w~'); n(r); s(', #0x~'); h(v, 8); eol;
    end;
    otherwise
      return;
  end;
  with_const := true;
end;

{ operator - the value of tree p, of its own class, in register r; an
  aggregate's address in x register r.  loose: the upper half of a call's x0
  does not matter. }

procedure operator(p: np; r: integer; loose: boolean); options(val_param); internal;
var
  k, a, b, sx: integer;
  signed, rest: boolean;
  x, y, z: np;
  w, v: integer32;
  m: place_t;

  procedure plain(in op: univ text_t);
  begin
    two(x, k, ext_none, y, k, ext_none, r);
    op3(op, k, r, r, r + 1);
  end;

begin
  k := p^.tr_rlen;
  a := p^.tr_w26;
  b := p^.tr_w28;
  signed := p^.xb[15].b14;
  sx := ext_of(signed);
  x := nil;
  y := nil;
  if p^.tr_count >= 1 then
    x := p^.tr_opnd[1];
  if p^.tr_count >= 2 then
    y := p^.tr_opnd[2];
  case p^.tr_op of
    nop_top, value_top:
      if k = rlen_agg then
        adr(x, r)
      else if loose and then is_tree(x) and then (x^.xw[8] <= 1) and then (x^.tr_rlen = k) then
        operator(x, r, true)
      else
        val(x, k, r);
    addr_top:
      if is_address(x) then address_of_address(x, r) else adr(x, r);
    extend_top:
      valx(x, a, sx, r);
    add_top, sub_top, and_top, or_top, eor_top, set_and_top, set_or_top: begin
      if (p^.tr_op <> sub_top) and then is_int(x) then begin
        z := x;
        x := y;
        y := z;
      end;
      if is_int(y) then
        if with_const(p^.tr_op, x, k, y^.int_value, r) then
          return;
      case p^.tr_op of
        add_top: plain('add~');
        sub_top: plain('sub~');
        and_top, set_and_top: plain('and~');
        or_top, set_or_top: plain('orr~');
        eor_top: plain('eor~');
      end;
    end;
    set_diff_top: plain('bic~');
    neg_top: begin val(x, k, r); op2('neg~', k, r, r); end;
    not_top: begin val(x, k, r); op2('mvn~', k, r, r); end;
    abs_top: begin
      valx(x, k, ext_signed, r);
      s('	cmp	w~'); n(r); l(', #0~');
      s('	cneg	w~'); n(r); s(', w~'); n(r); l(', mi~');
    end;
    max_top, min_top: begin
      two(x, k, sx, y, k, sx, r);
      op2('cmp~', rlen_long, r, r + 1);
      s('	csel	w~'); n(r); s(', w~'); n(r); s(', w~'); n(r + 1);
      if p^.tr_op = max_top then
        if signed then l(', gt~') else l(', hi~')
      else
        if signed then l(', lt~') else l(', lo~');
    end;
    mul_top: begin
      if is_int(y) then begin
        w := power_of(widened(y^.int_value, b, sx));
        if w >= 0 then begin
          valx(x, a, sx, r);
          if w > 0 then opi('lsl~', r, r, w);
          return;
        end;
      end;
      two(x, a, sx, y, b, sx, r);
      op3('mul~', rlen_long, r, r, r + 1);
    end;
    divide_top, div_top, mod_top, signed_div_top, unsigned_div_top, signed_mod_top, unsigned_mod_top: begin
      if p^.tr_op in [signed_div_top, signed_mod_top] then signed := true;
      if p^.tr_op in [unsigned_div_top, unsigned_mod_top] then signed := false;
      sx := ext_of(signed);
      rest := p^.tr_op in [mod_top, signed_mod_top, unsigned_mod_top];
      if is_int(y) and then not signed then begin
        v := widened(y^.int_value, b, sx);
        w := power_of(v);
        if w >= 0 then begin
          valx(x, a, sx, r);
          if not rest then begin
            if w > 0 then opi('lsr~', r, r, w);
          end
          else if w = 0 then
            imm(r, 0)
          else
            opi('and~', r, r, v - 1);
          return;
        end;
      end;
      two(x, a, sx, y, b, sx, r);
      divide(signed, rest, is_int(y) and then (y^.int_value <> 0), r);
    end;
    lshf_top, alshf_top, rshf_top, arshf_top: begin
      sx := ext_none;
      if p^.tr_op = rshf_top then sx := ext_unsigned;
      if p^.tr_op = arshf_top then sx := ext_signed;
      if is_int(y) then begin
        valx(x, a, sx, r);
        shift_by(sx, r, y^.int_value);
      end
      else begin
        two(x, a, sx, y, b, ext_none, r);
        shift(sx, r);
      end;
    end;
    compare_top, f_compare_top, agg_compare_top: begin
      if compare(p, r) then begin
        s('	cmp	w~'); n(r); l(', #0~');
      end;
      s('	csetm	w~'); n(r); s(', ~');
      cond(b, p^.tr_op = f_compare_top, false);
      eol;
    end;
    unpack_top: begin
      { A field of b bits, the operand's bit y the first from the left. }
      if not is_int(y) then
        nope('a bit field at a variable place, UNPACK~', 0)
      else begin
        val(x, a, r);
        w := 8 * size_of_class(a) - y^.int_value - b;
        if signed then s('	sbfx	w~') else s('	ubfx	w~');
        n(r); s(', w~'); n(r); s(', #~'); n(w); s(', #~'); n(b); eol;
      end;
    end;
    f_add_top: plain('fadd~');
    f_sub_top: plain('fsub~');
    f_mul_top: plain('fmul~');
    f_div_top: plain('fdiv~');
    f_neg_top: begin val(x, k, r); op2('fneg~', k, r, r); end;
    f_extend_top: begin
      val(x, a, r);
      convert(a, k, signed, r);
    end;
    f_math_top:
      if (a = math_abs) or else (a = math_sqrt) then begin
        val(x, k, r);
        if a = math_abs then op2('fabs~', k, r, r) else op2('fsqrt~', k, r, r);
      end
      else
        nope('the function F_MATH~', a);
    index_top: begin
      index(x, y, a, 0, r, m);
      address(m, r);
    end;
    call_top, func_call_top:
      call(p, r, loose);
    otherwise
      nope('the operator~', ord(p^.tr_op));
  end;
end;

{ evaluate - the value of p as class k, widened as ext says.  A tree used
  more than once is evaluated the first time and kept (`uc=' in the
  listing). }

procedure evaluate(p: np; k, ext, r: integer; loose: boolean); options(val_param); internal;
var
  i: integer;
  own: integer;
  size: integer32;
  signed: boolean;
  m: place_t;
begin
  if is_int(p) or else (p^.kind = nil_ob) then begin
    if p^.kind = nil_ob then
      i := 0
    else
      i := 1;
    size := 0;
    if i = 1 then
      size := p^.int_value;
    if (k = rlen_r4) or else (k = rlen_r8) then begin
      imm(r, size);
      convert(rlen_long, k, true, r);
    end
    else
      imm(r, widened(size, k, ext));
  end
  else if (p^.kind = real_ob) or else (p^.kind = dpreal_ob) then
    real_const(p, k, r)
  else if is_tree(p) then begin
    own := p^.tr_rlen;
    if own = rlen_agg then
      own := rlen_addr;
    if p^.xw[8] > 1 then begin
      i := memo_of(p);
      if i > 0 then
        back(own, r, memo_slot[i])
      else begin
        operator(p, r, false);
        if n_memo = max_memo then
          nope('so many shared values as~', max_memo)
        else begin
          n_memo := n_memo + 1;
          memo_node[n_memo] := p;
          memo_slot[n_memo] := perm(8);
          keep(own, r, memo_slot[n_memo]);
        end;
      end;
    end
    else
      operator(p, r, loose);
    if ((own = rlen_r4) or else (own = rlen_r8)) and then (k <> own) then
      convert(own, k, true, r);
    widen(k, r, ext);
  end
  else
    case p^.kind of
      addr_con, reloc_absolute_addr_con, db_register, sb_register, function_blk, procedure_blk,
          entry_blk:
        adr(p, r);
      var_name, ptr_node, disp_node, dindex_node, sym_disp_node: begin
        where(p, r, m);
        if k = rlen_agg then
          address(m, r)
        else begin
          if phase_voldecl in getphase(p) then
            known_line := -1;
          { A longer object than wanted is cut, as its lower end counts. }
          own := class_of(p, size, signed);
          if (own <> k) and then (own in [rlen_byte, rlen_word, rlen_long, rlen_addr]) and then
             (k in [rlen_byte, rlen_word, rlen_long, rlen_addr]) and then
             (p^.kind = var_name) and then (size > size_of_class(k)) then begin
            ld(own, r, m, ext_none);
            widen(k, r, ext);
          end
          else
            ld(k, r, m, ext);
        end;
      end;
      otherwise
        nope('a value of kind~', ord(p^.kind));
    end;
end;

procedure val;
begin
  evaluate(p, k, ext_none, r, false);
end;

procedure valx;
begin
  evaluate(p, k, ext, r, false);
end;

{ on_frame - an address made from the frame's register. }

function on_frame(p: np): boolean; options(val_param); internal;
begin
  while (p^.kind in [disp_node, dindex_node, sym_disp_node, ptr_node]) or else
        (is_tree(p) and then (p^.tr_op = index_top)) do
    if is_tree(p) then
      p := p^.tr_opnd[1]
    else
      p := p^.xp[6];
  on_frame := p^.kind = sb_register;
end;

{ add_disp - place m, made of `base', plus displacement d.  A parameter in a
  block has another distance from A6 than the trees think. }

procedure add_disp(base: np; d: integer32; r: integer; var m: place_t);
    options(val_param); internal;
begin
  if in_block and then (d >= 8) and then on_frame(base) then begin
    if base^.kind = sb_register then
      frame_place(d, r, m)
    else begin
      address(m, r);
      ldx(r + 1, slot_place(block_slot));
      s('	add	x~'); n(r); s(', x~'); n(r); s(', x~'); n(r + 1); eol;
      s('	sub	x~'); n(r); s(', x~'); n(r); l(', x29~');
      m.base := r;
      m.off := d - 8 + a6_off;
      m.sect := nil;
    end;
  end
  else
    m.off := m.off + d;
end;

{ where - the place of object p. }

procedure where;
var
  v, sect: np;
  t: integer32;
  k: integer;
begin
  m.base := r;
  m.off := 0;
  m.sect := nil;
  case p^.kind of
    var_name:
      case p^.vr_vat of
        local_vat, dynm_vat, param_vat, xdynm_vat: begin
          { Those of an inner block lie in the same frame. }
          v := p^.xp[5];
          while v^.kind = inner_blk do
            v := v^.xp[2];
          if v <> routine then
            nope('a variable of an enclosing routine, level~', p^.xp[5]^.slevel)
          else
            frame_place(p^.xl[14], r, m);
        end;
        static_vat, xstatic_vat:
          data_place(section_of(p), static_off(p), r, m);
        extern_vat, externdef_vat, xextrndef_vat:
          cell(r, p^.xp[1]);
        otherwise
          nope('a variable of allocation~', ord(p^.vr_vat));
      end;
    ptr_node:
      pointed(p^.xp[6], r, m);
    disp_node: begin
      where(p^.xp[6], r, m);
      if p^.xl[8] <> 0 then
        add_disp(p^.xp[6], p^.xl[8], r, m);
    end;
    sym_disp_node: begin
      where(p^.xp[6], r, m);
      v := p^.xp[8];
      case v^.vr_vat of
        local_vat, dynm_vat, param_vat, xdynm_vat:
          add_disp(p^.xp[6], v^.xl[14], r, m);
        static_vat, xstatic_vat, externdef_vat, xextrndef_vat: begin
          if (p^.xp[6]^.kind = db_register) and then (section_of(v) <> routine^.xp[48]) then
            nope('a variable by the base of another section, at~', v^.xl[14]);
          add_disp(p^.xp[6], static_off(v), r, m);
        end;
        otherwise
          nope('SYM_DISP of allocation~', ord(v^.vr_vat));
      end;
    end;
    dindex_node: begin
      if p^.xl[8] <> 0 then
        nope('a DINDEX node with a displacement~', p^.xl[8]);
      if p^.xw[21] = 4 then
        index(p^.xp[6], p^.xp[9], rlen_long, p^.xw[20], r, m)
      else
        index(p^.xp[6], p^.xp[9], rlen_word, p^.xw[20], r, m);
    end;
    db_register:
      data_place(routine^.xp[48], 0, r, m);
    sb_register: begin
      m.base := on_a6;
      m.off := 0;
    end;
    addr_con: begin
      if in_data(p, sect, t) then
        data_place(sect, t, r, m)
      else if not (ord(p^.xc[20]) in [0, 2, 3, 4, 5, 9]) then
        nope('an address constant of type~', ord(p^.xc[20]))
      else begin
        cell(r, get_name(p^.xp[2]));
        m.off := p^.xl[3];
      end;
    end;
    reloc_absolute_addr_con:
      if in_data(p, sect, t) then
        data_place(sect, t, r, m)
      else begin
        cell(r, get_name(p^.xp[3]));
        m.off := p^.xl[4];
      end;
    function_blk, procedure_blk, entry_blk:
      cell(r, p^.xp[74]);
    tree_node, gen_tree_node:
      if p^.tr_rlen = rlen_agg then
        val(p, rlen_agg, r)
      else if (p^.tr_op = nop_top) or else (p^.tr_op = value_top) then
        where(p^.tr_opnd[1], r, m)
      else begin
        { A value, as a structure of 2 or 4 bytes that a call gave. }
        val(p, p^.tr_rlen, r);
        m := slot_place(perm(8));
        st(p^.tr_rlen, r, m);
      end;
    otherwise
      if is_int(p) or else (p^.kind in [real_ob, dpreal_ob, nil_ob]) then begin
        { A constant for a parameter `&x': a copy of its kind's size. }
        case p^.kind of
          blogical_ob, ubinteger_ob, binteger_ob, char_ob: k := rlen_byte;
          slogical_ob, usinteger_ob, sinteger_ob: k := rlen_word;
          real_ob: k := rlen_r4;
          dpreal_ob: k := rlen_r8;
          otherwise k := rlen_long;
        end;
        val(p, k, r);
        m := slot_place(perm(8));
        st(k, r, m);
      end
      else
        nope('the address of kind~', ord(p^.kind));
  end;
end;
{ ---- calls ---- }

{ lists_last - a routine that takes the address of its last parameter for
  a list, though its heading does not say so (4.3).  $DCC_BLOCK, names with
  commas between them, has further ones. }

function lists_last(b: np): boolean; options(val_param); internal;
var
  p: np;
  i, k: integer;
  same: boolean;
begin
  p := b^.xp[74];
  lists_last := true;
  if same_name(p, 'glb_print~') or else same_name(p, 'glb_print_st~')
      or else same_name(p, 'drml_printf~') or else same_name(p, 'rpc_$printf~')
      or else same_name(p, 'strlog~')
      or else same_name(p, 'execl~') or else same_name(p, 'execle~')
      or else same_name(p, 'execlp~') or else same_name(p, 'invokel~')
      or else same_name(p, 'invokele~') or else same_name(p, 'invokelp~')
      or else same_name(p, 'regcmp~') or else same_name(p, 'regex~')
      or else same_name(p, 'ftn_$cs_concat~') then
    return;
  i := 1;
  while i <= more_len do begin
    k := 0;
    same := true;
    while (i <= more_len) and then (more_names^[i] <> ',') do begin
      k := k + 1;
      if (k > p^.idnt_len) or else (p^.idnt_name[k] <> more_names^[i]) then
        same := false;
      i := i + 1;
    end;
    if same and then (k = p^.idnt_len) then
      return;
    i := i + 1;
  end;
  lists_last := false;
end;

{ takes_block - routine b, defined here, reads its arguments from a block
  (4.3): an ellipsis, or <varargs.h>'s last parameter. }

function takes_block(b: np): boolean; options(val_param); internal;
var
  v: np;
begin
  takes_block := true;
  if (a64_$heading(b) = 2) or else lists_last(b) then
    return;
  v := b^.xp[4];
  while v <> nil do begin
    if (v^.kind = var_name) and then (var_$is_formal_parameter in v^.vr_attr) and then
       same_name(v^.xp[1], 'va_alist~') then
      return;
    v := v^.xp[4];
  end;
  takes_block := false;
end;

{ is_abnormal - a call of b can return twice (6.4). }

function is_abnormal(b: np): boolean; options(val_param); internal;
var
  p: np;
begin
  p := b^.xp[74];
  is_abnormal := b^.blk_atts.abnorm
      or else same_name(p, 'setjmp~') or else same_name(p, '_setjmp~')
      or else same_name(p, 'sigsetjmp~') or else same_name(p, 'vfork~')
      or else same_name(p, 'pfm_$cleanup~') or else same_name(p, 'pfm_$nl_mark~');
end;

{ signature - the label of a's n1 arguments as a string of bytes (2.2); 0
  when each is a longword. }

function signature(var a: args_t; n1: integer): integer32; internal;
var
  i, len: integer;
  k: integer32;
  plain: boolean;
  text: string;

  procedure byte(v: integer32); options(val_param);
  begin
    if len < 78 then begin
      len := len + 1;
      text[len] := chr(v);
    end
    else
      len := 80;
  end;

begin
  plain := true;
  len := 0;
  text := '';
  for i := 1 to n1 do begin
    if a[i].kind <> 1 then
      plain := false;
    byte(a[i].kind);
    if a[i].kind = 8 then begin
      byte(a[i].size div 256);
      byte(a[i].size mod 256);
    end
    else if a[i].kind > 8 then
      byte(a[i].n);
  end;
  signature := 0;
  if plain then
    return;
  if len = 80 then begin
    nope('a signature so long as~', n1);
    return;
  end;
  byte(0);
  if len < 80 then
    text[80] := chr(len);
  if writing then
    for i := 1 to n_sigs do
      if sig_text[i] = text then begin
        signature := sig_label[i];
        return;
      end;
  k := new_label;
  signature := k;
  if writing and then (n_sigs < max_sigs) then begin
    n_sigs := n_sigs + 1;
    sig_text[n_sigs] := text;
    sig_label[n_sigs] := k;
  end;
  l('	.pushsection ".rodata","a",@progbits~');
  lab(k); l(':~');
  s('	.byte	~');
  for i := 1 to len do begin
    if i > 1 then c(',');
    n(ord(text[i]));
  end;
  eol;
  l('	.popsection~');
end;

{ call_cell - x16 := the address of a cell for calls (3.1), for a procedure
  variable (3.2) when p is nil. }

procedure call_cell(p: np; flags: integer; sig: integer32; count: integer); options(val_param); internal;
var
  k: integer32;
begin
  if sig <> 0 then
    count := 0;
  k := old_cell(3, p, flags, count, sig);
  if k = 0 then begin
    k := new_label;
    if p <> nil then
      l('	.pushsection ".cells","aw",@progbits~')
    else
      l('	.pushsection ".data","aw",@progbits~');
    l('	.p2align 2~');
    lab(k); l(':~');
    if p <> nil then begin
      l('	.word	0x3c3ff020~');
      s('	.word	~'); name(p); eol;
    end
    else
      l('	.word	0, 0~');
    s('	.word	~');
    if sig = 0 then c('0') else lab(sig);
    eol;
    s('	.hword	~'); n(flags); s(', ~'); n(count); eol;
    l('	.popsection~');
    new_cell(3, p, flags, count, sig, k);
  end;
  s('	adrp	x16, ~'); lab(k); eol;
  s('	add	x16, x16, :lo12:~'); lab(k); eol;
end;

{ words - the registers an aggregate of size bytes takes. }

function words(size: integer32): integer; options(val_param); internal;
begin
  if size > 16 then words := 1 else words := (size + 7) div 8;
end;

{ takes - counts argument a's registers in r (4).  In a.reg the first, or -1
  when it goes to the stack. }

procedure takes(var a: arg_t; var r: regs_t); internal;
var
  w: integer;
begin
  a.reg := -1;
  case a.kind of
    1, 2, 3, 4, 5:
      if r.x < 8 then begin
        a.reg := r.x;
        r.x := r.x + 1;
      end;
    6, 7:
      if r.v < 8 then begin
        a.reg := r.v;
        r.v := r.v + 1;
      end;
    8: begin
      w := words(a.size);
      if r.x + w > 8 then
        r.x := 8
      else begin
        a.reg := r.x;
        r.x := r.x + w;
      end;
    end;
    9, 10:
      if r.v + a.n > 8 then
        r.v := 8
      else begin
        a.reg := r.v;
        r.v := r.v + a.n;
      end;
  end;
end;

{ pass - argument a from its slot to its registers, or to the stack. }

procedure pass(var a: arg_t; var stack: integer32); internal;
var
  k, w: integer;

  procedure on_stack(r: integer);
  begin
    s('	str	x~'); n(r); s(', [sp, #~'); n(stack); l(']~');
    stack := stack + 8;
  end;

begin
  case a.kind of
    1, 2, 3, 4, 5:
      if a.reg >= 0 then
        back(rlen_long, a.reg, a.slot)
      else begin
        back(rlen_long, 11, a.slot);
        on_stack(11);
      end;
    6:
      if a.reg >= 0 then
        back(rlen_r4, a.reg, a.slot)
      else begin
        ld(rlen_long, 11, slot_place(a.slot), ext_none);
        on_stack(11);
      end;
    7:
      if a.reg >= 0 then
        back(rlen_r8, a.reg, a.slot)
      else begin
        back(rlen_long, 11, a.slot);
        on_stack(11);
      end;
    8:
      if a.size > 16 then
        if a.reg >= 0 then
          address(slot_place(a.slot), a.reg)
        else begin
          address(slot_place(a.slot), 11);
          on_stack(11);
        end
      else
        for k := 0 to words(a.size) - 1 do
          if a.reg >= 0 then
            back(rlen_long, a.reg + k, a.slot + 8 * k)
          else begin
            back(rlen_long, 11, a.slot + 8 * k);
            on_stack(11);
          end;
    9, 10:
      if a.reg >= 0 then
        for k := 0 to a.n - 1 do
          if a.kind = 9 then
            back(rlen_r4, a.reg + k, a.slot + 4 * k)
          else
            back(rlen_r8, a.reg + k, a.slot + 8 * k)
      else
        for k := 0 to (integer(a.size) + 7) div 8 - 1 do begin
          back(rlen_long, 11, a.slot + 8 * k);
          on_stack(11);
        end;
  end;
end;

{ class_of_kind - the class in which an argument of a kind up to 7 is stored
  in a block. }

function class_of_kind(kind: integer): integer; options(val_param); internal;
begin
  case kind of
    2, 3: class_of_kind := rlen_word;
    4, 5: class_of_kind := rlen_byte;
    6: class_of_kind := rlen_r4;
    7: class_of_kind := rlen_r8;
    otherwise class_of_kind := rlen_long;
  end;
end;

{ argument - argument a, not one that is copied, in register r. }

procedure argument(var a: arg_t; r: integer); internal;
var
  m: place_t;
  v: integer32;
begin
  if a.twice and then (a.how = how_scalar) and then is_int(a.g) then begin
    v := a.g^.int_value;
    if (v = 0) or else (v = -1) or else is_mask(v) then begin
      if v = 0 then begin
        s('	mov	w~'); n(r); s(', #0~');
      end
      else begin
        s('	mov	x~'); n(r); s(', #0x~'); h(v, 8); h(v, 8);
      end;
      eol;
      return;
    end;
  end;
  case a.how of
    how_address:
      adr(a.g, r);
    how_constant: begin
      { A constant's or an expression's value has a place of its own. }
      val(a.g, a.k, r);
      if a.k <> rlen_agg then begin
        m := slot_place(perm(8));
        st(a.k, r, m);
        address(m, r);
      end;
    end;
    how_scalar:
      valx(a.g, a.k, a.ext, r);
    how_word: begin
      where(a.g, r, m);
      ld(rlen_long, r, m, ext_none);
    end;
  end;
  if a.twice then begin
    s('	bfi	x~'); n(r); s(', x~'); n(r); l(', #32, #32~');
  end;
end;

{ fixed - argument a is the same before and after any call. }

function fixed(var a: arg_t): boolean; internal;
begin
  case a.how of
    how_address: fixed := still(a.g);
    how_constant, how_scalar: fixed := is_int(a.g) or else (a.g^.kind = nil_ob) or else
        (a.g^.kind = addr_con) or else (a.g^.kind = reloc_absolute_addr_con);
    otherwise fixed := false;
  end;
end;

{ is_alloca - tree p calls alloca, C's, which the unit does not define. }

function is_alloca(p: np): boolean; options(val_param); internal;
var
  f: np;
begin
  is_alloca := false;
  f := p^.tr_opnd[1];
  if (f^.kind = cc_call) and then (p^.tr_count = 2) and then (p^.tr_rlen <= rlen_addr) then begin
    f := f^.xp[4];
    if f^.kind in [procedure_blk, function_blk, entry_blk] then
      if (f^.blk_atts.bat = extern_bat) or else (f^.blk_atts.bat = forward_bat) then
        is_alloca := same_name(f^.xp[74], 'alloca~');
  end;
end;

{ make_room - alloca(size) in register r: SP goes down by the size, up to a
  multiple of 16.  The room is above the arguments of later calls, and ends
  with the routine, as its frame does.  No bytes give 0. }

procedure make_room(size: np; r: integer); options(val_param); internal;
var
  k: integer;
  sz, none: integer32;
  signed: boolean;
begin
  sp_moves := true;
  k := class_of(size, sz, signed);
  valx(size, k, ext_of(signed), 0);
  none := new_label;
  s('	cbz	w0, ~'); lab(none); eol;
  l('	add	w0, w0, #15~');
  l('	and	w0, w0, #0xfffffff0~');
  l('	sub	sp, sp, w0, uxtw~');
  near(0, 31, out_max);
  lab(none); l(':~');
  if r <> 0 then
    op2('mov~', rlen_long, r, 0);
end;

{ call - the call of tree p: its value in register r, an aggregate's
  address in x register r.  The arguments are evaluated last first, as
  Apollo's back end does, up to the last one with a call in it; what is left
  goes straight to its register. }

procedure call;
var
  a: args_t;
  regs: regs_t;
  callee, desig, g, v, v_known, listed: np;
  te: texp_t;
  i, j, count, first, low, t: integer;
  cls, heading, k: integer;
  size, sz, target, hidden, blk, pos, sig, stack: integer32;
  cc, by_address, variable, here, to_block, to_regs, signed, direct, done_two: boolean;
  flags, kind, nr: integer;
  m, f: place_t;
begin
  if is_alloca(p) then begin
    make_room(p^.tr_opnd[2], r);
    return;
  end;
  callee := p^.tr_opnd[1];
  desig := callee;
  cc := false;
  case callee^.kind of
    disp_node, ptr_node:
      desig := callee^.xp[7];
    pf_call: begin
      desig := callee^.xp[5];
      callee := callee^.xp[4];
    end;
    cc_call: begin
      cc := true;
      callee := callee^.xp[4];
    end;
    otherwise ;
  end;
  variable := not (callee^.kind in [procedure_blk, function_blk, entry_blk]);
  if not variable then
    variable := callee^.blk_atts.bat = param_bat;
  if (callee^.kind = lib_dsc) or else (callee^.kind = fortran_symbol) then
    nope('a call of kind~', ord(callee^.kind));

  { A result by a hidden address comes first (4.2). }
  first := 0;
  hidden := 0;
  if (p^.tr_rlen >= rlen_r8) and then (p^.tr_rlen <> rlen_cs) then begin
    first := 1;
    if p^.tr_rlen = rlen_r8 then size := 8 else size := p^.xl[5];
    hidden := perm(size);
    a[1].kind := 1;
    a[1].size := 4;
    a[1].n := 0;
    a[1].twice := false;
  end;
  count := p^.tr_count - 1 + first;
  if count > 64 then begin
    nope('so many arguments as~', count);
    return;
  end;

  { What each argument is. }
  for i := p^.tr_count downto 2 do begin
    g := p^.tr_opnd[i];
    j := i - 1 + first;
    a[j].g := g;
    a[j].twice := false;
    a[j].ext := ext_none;
    a[j].n := 0;
    a[j].k := rlen_long;
    by_address := false;
    cls := 0;
    if cc then
      size := desig^.xw[10 + 2 * (i - 2)]
    else begin
      cls := 9;
      case desig^.kind of
        entry_blk, function_blk, procedure_blk:
          if desig^.blk_atts.call <> call_c_std then
            cls := desig^.blk_parm_class[i - 1]
          else if is_int(g) then
            case g^.kind of
              blogical_ob, ubinteger_ob, binteger_ob, char_ob: cls := 7;
              slogical_ob, usinteger_ob, sinteger_ob, uinteger_ob, integer_ob: cls := 8;
              otherwise ;
            end;
        func__type, proc__type:
          cls := desig^.rt_parm_class[i - 1];
        otherwise
          { std_$call through a variable: nothing is known of the arguments,
            each is an address. }
          case g^.kind of
            blogical_ob, ubinteger_ob, binteger_ob, char_ob: cls := 7;
            slogical_ob, usinteger_ob, sinteger_ob: cls := 8;
            otherwise ;
          end;
      end;
      case cls of
        0: size := 1;
        1: size := 2;
        2, 3, 4, 5: size := 4;
        6: begin
          if (desig^.kind = func__type) or else (desig^.kind = proc__type) then
            v := desig^.xp[1]
          else
            v := desig^.xp[3];
          for k := 3 to i do
            v := v^.xp[1];
          size := (v^.xl[7] + 7) div 8;
        end;
        otherwise by_address := true;
      end;
    end;
    if by_address then begin
      a[j].kind := 1;
      a[j].size := 4;
      if (g^.kind in [var_name, ptr_node, disp_node, dindex_node, sym_disp_node]) then
        a[j].how := how_address
      else begin
        a[j].how := how_constant;
        k := class_of(g, sz, signed);
        if is_int(g) then
          case cls of
            7: k := rlen_byte;
            8: k := rlen_word;
            otherwise k := rlen_long;
          end;
        a[j].k := k;
      end;
    end
    else begin
      a[j].size := size;
      k := class_of(g, sz, signed);
      kind := 0;
      if cc then begin
        k := desig^.xw[11 + 2 * (i - 2)];
        v := nil;
        if callee^.kind in [procedure_blk, function_blk, entry_blk] then
          v := a64_$param_type(callee, i - 1);
        v_known := v;
        if v = nil then begin
          { The front end's: a tree does not say which member it reaches. }
          v := a64_$noted(desig, i - 1, false);
          if v = nil then
            nope('an argument of unknown type, number~', i - 1);
        end;
        { Under a heading, a pointer's too, a short one has its parameter's sign. }
        listed := a64_$noted(desig, i - 1, true);
        if listed <> nil then begin
          type_exp(listed, addr(te));
          if (te.size = size) and then (size < 4) then
            signed := te.low < 0;
        end;
        kind := a64_$structure(v, nr);
        { Without a heading C makes a longword of all but structures. }
        if (kind = 0) and then not is_int(g) and then ((k = rlen_agg) or else
           ((size < 4) and then (listed = nil) and then
           (not (callee^.kind in [procedure_blk, function_blk, entry_blk]) or else
            (a64_$param_type(callee, i - 1) = nil)))) then
          kind := 8;
      end;
      { Without a heading C lets a longword meet a parameter that is a
        structure of 4 bytes, or the reverse; on the 68k they are the same.
        So the 4 bytes go into both halves: the format gives one no meaning. }
      a[j].twice := cc and then (v_known = nil) and then (size = 4) and then
                    (kind in [0, 8]) and then
                    (k <> rlen_r4);
      if kind <> 0 then begin
        a[j].kind := kind;
        a[j].n := nr;
        if a[j].twice then a[j].how := how_word else a[j].how := how_copy;
      end
      else if size <= 4 then begin
        a[j].how := how_scalar;
        a[j].ext := ext_of(signed);
        case size of
          1: begin
            if signed then a[j].kind := 4 else a[j].kind := 5;
            a[j].k := rlen_byte;
          end;
          2: begin
            if signed then a[j].kind := 2 else a[j].kind := 3;
            a[j].k := rlen_word;
          end;
          4:
            if k = rlen_r4 then begin
              a[j].kind := 6;
              a[j].k := rlen_r4;
            end
            else begin
              a[j].kind := 1;
              if k = rlen_agg then
                a[j].how := how_word;
            end;
          otherwise
            nope('an argument of size~', size);
        end;
      end
      else if (size = 8) and then (k = rlen_r8) then begin
        a[j].kind := 7;
        a[j].how := how_scalar;
        a[j].k := rlen_r8;
      end
      else begin
        if k <> rlen_agg then
          nope('a scalar argument of size~', size);
        a[j].kind := 8;
        a[j].how := how_copy;
      end;
    end;
  end;
  if failed then
    return;

  { Which way they go (4.3). }
  heading := 1;
  here := false;
  if not variable then begin
    here := (callee^.blk_atts.bat = local_bat) and then (callee^.xp[25] <> nil);
    if is_abnormal(callee) then
      saves_all := true;
  end;
  if cc then
    if variable then
      heading := 0
    else if lists_last(callee) then
      heading := 2
    else
      heading := a64_$heading(callee);
  { Under an ellipsis the registers have them too: the routine may be defined
    without one, as sys5.3's <fcntl.h> and clib have open.  Only one that is
    known to read the block gets no more than that. }
  to_block := heading <> 1;
  to_regs := (heading <> 2) or else not lists_last(callee);
  if here then begin
    to_block := takes_block(callee);
    to_regs := not to_block;
  end;
  regs.x := 0;
  regs.v := 0;
  size := 0;
  for j := 1 to count do begin
    takes(a[j], regs);
    if not to_regs then
      a[j].reg := -1;
    a[j].pos := size;
    case a[j].kind of
      2, 3, 4, 5: size := size + 2;
      1, 6: size := size + 4;
      7: size := size + 8;
      otherwise size := size + up(a[j].size, 2);
    end;
  end;
  blk := 0;
  if to_block then
    blk := temp(size);

  low := 0;
  for j := count downto first + 1 do
    if calls(a[j].g) then
      low := j;

  { Those that wait in the frame: for a call that is still to come, for the
    stack, and copies.  When there is only the block they go there. }
  for j := count downto first + 1 do begin
    direct := to_regs and then (a[j].reg >= 0) and then (a[j].how <> how_copy) and then
              ((j < low) or else (low = 0) or else fixed(a[j]));
    a[j].done := not direct;
    if direct then
    else if a[j].how = how_copy then begin
      if to_regs then
        a[j].slot := temp(a[j].size)
      else
        a[j].slot := blk + a[j].pos;
      where(a[j].g, 0, m);
      copy_bytes(slot_place(a[j].slot), m, a[j].size, 1);
    end
    else begin
      argument(a[j], 0);
      if to_regs then begin
        a[j].slot := temp(8);
        keep(class_of_kind(a[j].kind), 0, a[j].slot);
      end
      else
        st(class_of_kind(a[j].kind), 0, slot_place(blk + a[j].pos));
    end;
  end;
  target := -1;
  if variable then
    if callee^.kind in [procedure_blk, function_blk, entry_blk] then
      nope('a call of a routine parameter~', 0)
    else if calls(callee) then begin
      target := temp(8);
      adr(callee, 0);
      keep(rlen_addr, 0, target);
    end;

  { The rest, in registers. }
  regs.x := 0;
  regs.v := 0;
  stack := 0;
  if to_regs then
    for j := 1 to count do begin
      if j <= first then
        address(slot_place(hidden), 0)
      else if a[j].done then
        pass(a[j], stack)
      else begin
        if regs.x > regs.v then t := regs.x else t := regs.v;
        argument(a[j], t);
        move(class_of_kind(a[j].kind), a[j].reg, t);
      end;
      takes(a[j], regs);
    end;
  if stack > out_now then
    out_now := stack;
  if to_block then begin
    { From the registers to the block; two longwords at a time. }
    if (first = 1) and then not to_regs then begin
      address(slot_place(hidden), 0);
      st(rlen_long, 0, slot_place(blk));
    end;
    done_two := false;
    if to_regs then
      for j := 1 to count do begin
        m := slot_place(blk + a[j].pos);
        if done_two then
          done_two := false
        else if (j > first) and then not a[j].done and then (a[j].how = how_word) then
          { A record of 4 bytes went straight to its register: both halves have it. }
          st(rlen_long, a[j].reg, m)
        else if (a[j].reg >= 0) and then (a[j].kind <= 7) then begin
          if (a[j].kind = 1) and then (j < count) and then (m.off <= 248) and then
             (m.off >= -256) and then (m.off mod 4 = 0) then
            done_two := (a[j + 1].kind = 1) and then (a[j + 1].reg >= 0);
          if done_two then begin
            s('	stp	w~'); n(a[j].reg); s(', w~'); n(a[j + 1].reg); s(', ~'); mem(m); eol;
          end
          else
            st(class_of_kind(a[j].kind), a[j].reg, m);
        end
        else begin
          { Its slot has 8 bytes of a longword, a word or a byte. }
          if (j <= first) or else not a[j].done then
            nope('an argument that has no slot, number~', j);
          f := slot_place(a[j].slot);
          sz := a[j].size;
          case a[j].kind of
            1: sz := 4;
            2, 3: sz := 2;
            4, 5: sz := 1;
            6: sz := 4;
            7: sz := 8;
            otherwise ;
          end;
          if a[j].kind <= 5 then
            f.off := f.off + 8 - sz;
          copy_bytes(m, f, sz, 11);
        end;
      end;
  end;
  if variable then
    if target < 0 then
      adr(callee, 8)
    else if sp_moves or else (out_max + target > 32760) then begin
      { Far away its load would change x16, the cell's address. }
      back(rlen_addr, 8, target);
      target := -1;
    end;
  if to_block then begin
    address(slot_place(blk), 9);
    imm(10, size);
  end;

  { The result's kind (2.1). }
  flags := 1;
  if (first = 1) or else (p^.tr_rlen = rlen_null) then
    flags := 0
  else if p^.tr_rlen = rlen_r4 then
    flags := 3
  else if p^.tr_rlen = rlen_addr then begin
    if not cc then
      flags := 2
    else if not variable and then callee^.blk_atts.a0_ptr_ret then
      flags := 2;
  end;
  sig := 0;
  if to_block then
    flags := flags + 16
  else if not here then
    sig := signature(a, count);
  if to_block then
    count := 0;
  if here then begin
    s('	bl	~');
    entry_name(callee);
    eol;
  end
  else if variable then begin
    call_cell(nil, flags, sig, count);
    if target < 0 then
      l('	mov	w17, w8~')
    else
      back(rlen_addr, 17, target);
    imm(11, 16#3C3FF040);
    l('	blr	x11~');
  end
  else begin
    call_cell(callee^.xp[74], flags, sig, count);
    l('	ldr	w17, [x16]~');
    l('	blr	x17~');
  end;

  if first = 1 then begin
    if p^.tr_rlen = rlen_r8 then
      ld(rlen_r8, r, slot_place(hidden), ext_none)
    else
      address(slot_place(hidden), r);
  end
  else if p^.tr_rlen = rlen_r4 then
    move(rlen_r4, r, 0)
  else if p^.tr_rlen <> rlen_null then
    if not loose or else (r <> 0) then
      op2('mov~', rlen_long, r, 0)
    else
      half_loose := true;
end;

{ ---- statements ---- }

{ counter - the kernel's counter for class k (8): op 0 adds, 1 clears
  bits, 2 sets them, 3 changes them; the object in x0, the operand in w1. }

procedure counter(k, op: integer); options(val_param); internal;
var
  at: integer32;
begin
  at := 16#3C3FF100 + 32 * op;
  if k = rlen_word then
    at := at + 16#100
  else if k = rlen_byte then
    at := at + 16#200;
  imm(16, at);
  l('	blr	x16~');
end;

{ counted - assignment t, if it changes a volatile object in a way that
  the counters know (4.5). }

function counted(t: np): boolean; options(val_param); internal;
var
  k, op, r: integer;
  dst, src: np;
  slot: integer32;
  negate, invert: boolean;
begin
  counted := false;
  k := t^.xw[26];
  dst := t^.xp[16];
  src := t^.xp[17];
  if not (phase_voldecl in getphase(dst)) or else
     not (k in [rlen_byte, rlen_word, rlen_long, rlen_addr]) then
    return;
  op := -1;
  negate := false;
  invert := false;
  case t^.asg_op of
    add_to_aop: op := 0;
    sub_from_aop: begin op := 0; negate := true; end;
    and_to_aop: begin op := 1; invert := true; end;
    or_to_aop: op := 2;
    eor_to_aop: op := 3;
    scalar_aop:
      { v := v op x, as --v is }
      if is_tree(src) and then (src^.tr_count = 2) and then (src^.xw[8] <= 1) and then
         (src^.tr_opnd[1] = dst) and then (src^.tr_rlen = k) then begin
        case src^.tr_op of
          add_top: op := 0;
          sub_top: begin op := 0; negate := true; end;
          and_top: begin op := 1; invert := true; end;
          or_top: op := 2;
          eor_top: op := 3;
          otherwise ;
        end;
        src := src^.tr_opnd[2];
      end;
    otherwise ;
  end;
  if op < 0 then
    return;
  counted := true;
  { The object's address after the operand, or before it when that is free of
    calls. }
  if calls(dst) or else calls(src) then
    r := 0
  else begin
    r := 1;
    adr(dst, 0);
  end;
  if is_int(src) then begin
    slot := src^.int_value;
    if negate then slot := -slot;
    if invert then slot := -1 - slot;
    imm(r, slot);
  end
  else begin
    val(src, k, r);
    if negate then op2('neg~', k, r, r);
    if invert then op2('mvn~', k, r, r);
  end;
  if r = 0 then begin
    slot := temp(8);
    keep(k, 0, slot);
    adr(dst, 0);
    back(k, 1, slot);
  end;
  counter(k, op);
end;

{ change - w or real register v := v op src, for the assignments `op='; the
  value of src, unless it is a constant that the instruction has, is in
  register v + 1 if ready, and is evaluated there if not. }

procedure change(t: np; v: integer; ready: boolean); options(val_param); internal;
var
  k, x: integer;
  src: np;
  w: integer32;

  procedure plain(in op: univ text_t);
  begin
    op3(op, k, v, v, v + 1);
  end;

begin
  k := t^.xw[26];
  src := t^.xp[17];
  x := ext_of(t^.xb[29].b14);
  if is_int(src) and then (k <> rlen_r4) and then (k <> rlen_r8) then begin
    w := src^.int_value;
    case t^.asg_op of
      add_to_aop, sub_from_aop:
        if (w > -4096) and then (w < 4096) then begin
          if t^.asg_op = sub_from_aop then w := -w;
          add_const(v, v, w);
          return;
        end;
      and_to_aop, or_to_aop, eor_to_aop, set_and_to_aop, set_or_to_aop:
        if is_mask(w) then begin
          case t^.asg_op of
            and_to_aop, set_and_to_aop: s('	and	w~');
            eor_to_aop: s('	eor	w~');
            otherwise s('	orr	w~');
          end;
          n(v); s(', w~'); n(v); s(', #0x~'); h(w, 8); eol;
          return;
        end;
      lshft_to_aop, rshft_to_aop: begin
        if t^.asg_op = rshft_to_aop then
          widen(k, v, x)
        else
          x := ext_none;
        shift_by(x, v, w);
        return;
      end;
      otherwise ;
    end;
  end;
  if not ready then
    if t^.asg_op in [lshft_to_aop, rshft_to_aop, div_by_aop] then
      valx(src, t^.asg_w56, x, v + 1)
    else
      val(src, k, v + 1);
  case t^.asg_op of
    add_to_aop: plain('add~');
    sub_from_aop: plain('sub~');
    and_to_aop, set_and_to_aop: plain('and~');
    or_to_aop, set_or_to_aop: plain('orr~');
    eor_to_aop: plain('eor~');
    set_diff_from_aop: plain('bic~');
    mul_to_aop: plain('mul~');
    lshft_to_aop: shift(ext_none, v);
    rshft_to_aop: begin
      widen(k, v, x);
      shift(x, v);
    end;
    div_by_aop: begin
      widen(k, v, x);
      divide(x = ext_signed, false, is_int(src) and then (src^.int_value <> 0), v);
    end;
    f_add_to_aop: plain('fadd~');
    f_sub_from_aop: plain('fsub~');
    f_mul_to_aop: plain('fmul~');
    f_div_by_aop: plain('fdiv~');
  end;
end;

procedure assign(t: np); options(val_param); internal;
var
  k, r: integer;
  slot, w: integer32;
  dst, src: np;
  m, f: place_t;
begin
  if counted(t) then
    return;
  k := t^.xw[26];
  dst := t^.xp[16];
  src := t^.xp[17];
  case t^.asg_op of
    scalar_aop, fp_aop: begin
      if (is_int(src) or else (src^.kind = nil_ob)) and then (k <> rlen_r4) and then
         (k <> rlen_r8) then begin
        w := 0;
        if src^.kind <> nil_ob then
          w := widened(src^.int_value, k, ext_unsigned);
        where(dst, 0, m);
        r := 31;
        if w <> 0 then begin
          r := 1;
          imm(1, w);
        end;
        st(k, r, m);
        return;
      end;
      evaluate(src, k, ext_none, 0, true);
      if calls(dst) then begin
        slot := temp(8);
        keep(k, 0, slot);
        where(dst, 0, m);
        back(k, 1, slot);
        st(k, 1, m);
      end
      else begin
        where(dst, 1, m);
        st(k, 0, m);
      end;
    end;
    agg_aop: begin
      if t^.asg_w56 <> 0 then
        nope('an aggregate filled up by~', t^.asg_w56);
      if calls(dst) then begin
        slot := temp(8);
        adr(src, 0);
        keep(rlen_addr, 0, slot);
        where(dst, 0, m);
        back(rlen_addr, 1, slot);
        f.base := 1;
        f.off := 0;
        f.sect := nil;
      end
      else begin
        where(src, 0, f);
        where(dst, 1, m);
      end;
      copy_bytes(m, f, t^.xl[12], 2);
    end;
    add_to_aop, sub_from_aop, and_to_aop, or_to_aop, eor_to_aop, mul_to_aop, lshft_to_aop,
        rshft_to_aop, f_add_to_aop, f_sub_from_aop, f_mul_to_aop, f_div_by_aop, set_and_to_aop,
        set_or_to_aop, set_diff_from_aop, div_by_aop:
      if not calls(src) then begin
        where(dst, 0, m);
        if phase_voldecl in getphase(dst) then
          known_line := -1;
        ld(k, 1, m, ext_none);
        change(t, 1, false);
        st(k, 1, m);
      end
      else begin
        slot := 0;
        if not still(dst) then begin
          slot := temp(8);
          adr(dst, 0);
          keep(rlen_addr, 0, slot);
        end;
        if t^.asg_op in [lshft_to_aop, rshft_to_aop, div_by_aop] then
          valx(src, t^.asg_w56, ext_of(t^.xb[29].b14), 2)
        else
          val(src, k, 2);
        if still(dst) then
          { Only x3 or none for the address: the operand is in register 2. }
          where(dst, 3, m)
        else begin
          back(rlen_addr, 3, slot);
          m.base := 3;
          m.off := 0;
          m.sect := nil;
        end;
        ld(k, 1, m, ext_none);
        change(t, 1, true);
        st(k, 1, m);
      end;
    pack_aop, field_aop: begin
      r := 0;
      if (is_int(src) and then (src^.int_value = 0)) and then not calls(dst) then
        r := 31
      else
        val(src, k, 0);
      if calls(dst) then begin
        slot := temp(8);
        keep(rlen_long, 0, slot);
        adr(dst, 1);
        back(rlen_long, 0, slot);
        m.base := 1;
        m.off := 0;
        m.sect := nil;
      end
      else
        where(dst, 1, m);
      ld(k, 2, m, ext_none);
      w := 8 * size_of_class(k) - t^.asg_w54 - t^.asg_w56;
      s('	bfi	w2, ~'); rg(rlen_long, r); s(', #~'); n(w); s(', #~'); n(t^.asg_w56); eol;
      st(k, 2, m);
    end;
    otherwise
      nope('the assignment~', ord(t^.asg_op));
  end;
end;

{ goes_to - control goes from statement t straight to label node `to', or
  with nil to the routine's end, without a branch. }

function goes_to(t, to_node: np): boolean; options(val_param); internal;
begin
  goes_to := false;
  t := t^.xp[2];
  while t <> nil do begin
    if t = to_node then begin
      goes_to := true;
      return;
    end;
    case t^.kind of
      label_node, block_entry_node, spine_mark: ;
      blk_end_node:
        if t^.xp[12] = routine then begin
          goes_to := to_node = nil;
          return;
        end;
      otherwise
        return;
    end;
    t := t^.xp[2];
  end;
  goes_to := to_node = nil;
end;

procedure statement(t: np); options(val_param); internal;
var
  i: integer;
  p, q, dest: np;
  when_true, zero, same: boolean;
begin
  temp_now := 0;
  half_loose := false;
  case t^.kind of
    label_node: begin
      if t^.nlgoto then
        nope('a label that a nested routine jumps to~', 0);
      node_label(t); l(':~');
    end;
    block_entry_node, blk_end_node, spine_mark:
      ;
    eval_node:
      for i := 1 to t^.xw[25] do begin
        p := t^.xp[12 + i];
        if is_tree(p) then
          evaluate(p, p^.tr_rlen, ext_none, 0, true);
      end;
    assign_node:
      assign(t);
    branch_node:
      if (t <> skipped) and then not goes_to(t, t^.xp[12]) then begin
        s('	b	~'); node_label(t^.xp[12]); eol;
      end;
    cbranch_node: begin
      p := t^.xp[14];
      when_true := t^.xb[30].b15;
      dest := t^.xp[12];
      { Over a branch: the reverse, to that one's label. }
      q := t^.xp[2];
      while (q <> nil) and then (q^.kind = spine_mark) do
        q := q^.xp[2];
      if q <> nil then
        if q^.kind = branch_node then
          if goes_to(q, dest) then begin
            skipped := q;
            dest := q^.xp[12];
            when_true := not when_true;
          end;
      { A conditional branch reaches 1 MB only. }
      if is_compare(p) then begin
        zero := compare(p, 0);
        if zero then
          if (p^.tr_w28 = cond_eq) = when_true then s('	cbz	w0, ~') else s('	cbnz	w0, ~')
        else begin
          s('	b.~');
          cond(p^.tr_w28, p^.tr_op = f_compare_top, not when_true);
          c(chr(9));
        end;
      end
      else if is_tree(p) then begin
        val(p, rlen_byte, 0);
        l('	tst	w0, #0xff~');
        if when_true then s('	b.ne	~') else s('	b.eq	~');
      end
      else begin
        valx(p, rlen_byte, ext_unsigned, 0);
        if when_true then s('	cbnz	w0, ~') else s('	cbz	w0, ~');
      end;
      node_label(dest);
      same := known_line = line_count;
      eol;
      if same then
        known_line := line_count;
    end;
    return_node: begin
      if t^.xp[12] <> nil then begin
        ret_class := t^.xw[26];
        evaluate(t^.xp[12], ret_class, ext_none, 0, true);
      end;
      if not goes_to(t, nil) then begin
        s('	b	.Lend.~'); n(rtn_no); eol;
      end;
    end;
    otherwise
      nope('the statement of kind~', ord(t^.kind));
  end;
end;

{ ---- a routine ---- }

{ get_formals - the parameters of b in the m68k's order, each with its
  displacement in slot; `count' of them.  parm_end is past the last. }

procedure get_formals(b: np; var a: args_t; var disp: univ text_t; out count: integer); internal;
type
  disps_t = array [1..64] of integer32;
  disps_ptr_t = ^disps_t;
var
  d: disps_ptr_t;
  v: np;
  i, k, kind: integer;
  size, at, pos: integer32;
  signed: boolean;
  tmp: arg_t;
begin
  d := addr(disp);
  count := 0;
  v := b^.xp[4];
  while v <> nil do begin
    if (v^.kind = var_name) and then
       ((var_$is_formal_parameter in v^.vr_attr) or else (v^.vr_vat = param_vat)) then begin
      if count = 64 then begin
        nope('more parameters than~', 64);
        return;
      end;
      count := count + 1;
      k := class_of(v, size, signed);
      if v^.vr_vat = param_vat then begin
        k := rlen_addr;
        size := 4;
      end;
      a[count].slot := v^.xl[14];
      a[count].size := size;
      case k of
        rlen_byte: if signed then a[count].kind := 4 else a[count].kind := 5;
        rlen_word: if signed then a[count].kind := 2 else a[count].kind := 3;
        rlen_long, rlen_addr: a[count].kind := 1;
        rlen_r4: a[count].kind := 6;
        rlen_r8: a[count].kind := 7;
        otherwise a[count].kind := 8;
      end;
      if v^.vr_vat <> param_vat then begin
        kind := a64_$structure(v^.xp[7], a[count].n);
        if kind <> 0 then
          a[count].kind := kind;
      end;
      i := count;
      while (i > 1) and then (a[i - 1].slot > a[i].slot) do begin
        tmp := a[i];
        a[i] := a[i - 1];
        a[i - 1] := tmp;
        i := i - 1;
      end;
    end;
    v := v^.xp[4];
  end;
  { Where each lies on the m68k's stack: a promoted one at the end of its
    longword. }
  pos := 8;
  for i := 1 to count do begin
    at := a[i].slot;
    if (a[i].kind < 8) and then (a[i].size <= 2) and then (at = pos + 4 - a[i].size) then begin
      a[i].kind := 1;
      a[i].size := 4;
    end
    else if at <> pos then
      nope('a parameter at displacement~', at);
    d^[i] := pos;
    pos := pos + up(a[i].size, 2);
  end;
  parm_end := pos;
end;

{ lowest - the lowest local displacement of the blocks of b. }

procedure lowest(b: np); options(val_param); internal;
var
  q, v: np;
begin
  low_disp := 0;
  q := b;
  repeat
    v := q^.xp[4];
    while v <> nil do begin
      if (v^.kind = var_name) and then
         ((v^.vr_vat = dynm_vat) or else (v^.vr_vat = local_vat) or else (v^.vr_vat = xdynm_vat)) and then
         not (var_$is_formal_parameter in v^.vr_attr) then
        if v^.xl[14] < low_disp then
          low_disp := v^.xl[14];
      v := v^.xp[4];
    end;
    q := q^.xp[1];
  until (q = nil) or else (q^.kind <> inner_blk);
end;

{ take_formals - the arguments from their registers to the places the
  trees know them at. }

procedure take_formals(var a: args_t; var disp: univ text_t; count: integer); internal;
type
  disps_t = array [1..64] of integer32;
  disps_ptr_t = ^disps_t;
var
  d: disps_ptr_t;
  i, k, first: integer;
  r: regs_t;
  at, slot: integer32;
  m, f, t: place_t;

  procedure from_stack(out f: place_t);
  begin
    f.base := on_x29;
    f.off := at;
    f.sect := nil;
  end;

begin
  d := addr(disp);
  r.x := 0;
  r.v := 0;
  at := 16;
  { What is in one register first: copying, below, changes others. }
  for i := 1 to count do begin
    takes(a[i], r);
    frame_place(d^[i], 12, m);
    if a[i].kind <= 7 then begin
      if a[i].reg >= 0 then
        st(class_of_kind(a[i].kind), a[i].reg, m);
    end
    else if a[i].reg >= 0 then
      if (a[i].kind = 8) and then (a[i].size <= 16) then begin
        if a[i].size mod 8 = 0 then
          for k := 0 to words(a[i].size) - 1 do begin
            t := m;
            t.off := t.off + 8 * k;
            stx(a[i].reg + k, t);
          end
        else if a[i].size = 4 then begin
          s('	lsr	x~'); n(a[i].reg); s(', x~'); n(a[i].reg); l(', #32~');
          st(rlen_long, a[i].reg, m);
        end
        else begin
          a[i].slot := temp(16);
          for k := 0 to words(a[i].size) - 1 do
            stx(a[i].reg + k, slot_place(a[i].slot + 8 * k));
        end;
      end
      else if a[i].kind >= 9 then
        for k := 0 to a[i].n - 1 do begin
          t := m;
          if a[i].kind = 9 then begin
            t.off := t.off + 4 * k;
            st(rlen_r4, a[i].reg + k, t);
          end
          else begin
            t.off := t.off + 8 * k;
            st(rlen_r8, a[i].reg + k, t);
          end;
        end
      else begin
        a[i].slot := temp(8);
        stx(a[i].reg, slot_place(a[i].slot));
      end;
  end;
  { Then those from the stack, and copies. }
  for i := 1 to count do begin
    frame_place(d^[i], 12, m);
    if a[i].reg < 0 then begin
      from_stack(f);
      at := at + 8;
      if a[i].kind <= 5 then begin
        ldx(11, f);
        st(class_of_kind(a[i].kind), 11, m);
      end
      else if a[i].kind = 6 then begin
        f.off := f.off + 4;
        ld(rlen_long, 11, f, ext_none);
        st(rlen_long, 11, m);
      end
      else if a[i].kind = 7 then begin
        ldx(11, f);
        stx(11, m);
      end
      else if (a[i].kind = 8) and then (a[i].size > 16) then begin
        ldx(11, f);
        f.base := 11;
        f.off := 0;
        copy_bytes(m, f, a[i].size, 0);
      end
      else begin
        copy_bytes(m, f, a[i].size, 0);
        at := at - 8 + up(a[i].size, 8);
      end;
    end
    else if a[i].kind = 8 then
      if a[i].size > 16 then begin
        ldx(11, slot_place(a[i].slot));
        f.base := 11;
        f.off := 0;
        f.sect := nil;
        copy_bytes(m, f, a[i].size, 0);
      end
      else if (a[i].size mod 8 <> 0) and then (a[i].size <> 4) then
        copy_bytes(m, slot_place(a[i].slot), a[i].size, 0);
  end;
  { The upper halves of the registers are the caller's leavings (4.2). }
  known_line := -1;
end;

{ saved - x19 to x28 and d8 to d15, `str' or `ldr' (6.4). }

procedure saved(in op: univ text_t); internal;
var
  i: integer;
begin
  for i := 0 to 9 do
    temp_op(op, 'x', 19 + i, save_slot + 8 * i);
  for i := 0 to 7 do
    temp_op(op, 'd', 8 + i, save_slot + 80 + 8 * i);
end;

{ body - routine b once: measured, or written. }

procedure body(b: np; var a: args_t; var disp: univ text_t; count: integer); internal;
var
  t: np;
  size: integer32;
begin
  n_memo := 0;
  perm_now := 0;
  temp_max := 0;
  temp_now := 0;
  out_now := 0;
  if in_block then
    block_slot := perm(8);
  if saves_all or else not writing then
    save_slot := perm(144);
  if writing then begin
    if is_named(b^.xp[47]) then begin
      s('	.section ".text~'); section_name(b^.xp[47]); l('","ax",@progbits~');
    end
    else
      l('	.text~');
    l('	.p2align 2~');
    if not b^.blk_atts.local_name_only then begin
      s('	.globl	~'); entry_name(b); eol;
      s('	.hidden	~'); entry_name(b); eol;
    end;
    entry_name(b); l(':~');
  end;
  l('	stp	x29, x30, [sp, #-16]!~');
  l('	mov	x29, sp~');
  size := frame - 16;
  if size > 4095 then begin
    imm(16, size);
    l('	sub	sp, sp, x16~');
  end
  else if size > 0 then begin
    s('	sub	sp, sp, #~'); n(size); eol;
  end;
  if saves_all then
    saved('str~');
  if in_block then
    temp_op('str~', 'x', 9, block_slot)
  else
    take_formals(a, disp, count);
  t := b^.xp[25];
  repeat
    statement(t);
    t := t^.xp[2];
  until failed or else (t = nil) or else ((t^.kind = blk_end_node) and then (t^.xp[12] = b));
  s('.Lend.~'); n(rtn_no); l(':~');
  if saves_all then
    saved('ldr~');
  l('	mov	sp, x29~');
  l('	ldp	x29, x30, [sp], #16~');
  l('	ret~');
end;

procedure routine_code(b: np); options(val_param); internal;
type
  disps_t = array [1..64] of integer32;
var
  a: args_t;
  disp: disps_t;
  count, flags: integer;
  sig, first_label: integer32;
begin
  routine := b;
  rtn_no := rtn_no + 1;
  if b^.blk_atts.pass_display then
    nope('a nested routine~', b^.slevel);
  in_block := takes_block(b);
  saves_all := b^.blk_atts.abnorm;
  ret_class := rlen_null;
  parm_end := 8;
  get_formals(b, a, disp, count);
  lowest(b);
  if in_block then a6_off := 0 else a6_off := up(parm_end, 16);

  { First the frame's parts, then the text. }
  writing := false;
  out_max := 0;
  temp_area := 0;
  frame := 16;
  first_label := next_label;
  sp_moves := false;
  body(b, a, disp, count);
  out_max := up(out_now, 16);
  temp_area := temp_max;
  frame := 16 + a6_off + up(-low_disp, 16) + up(out_max + temp_area + perm_now, 16);
  next_label := first_label;
  writing := true;
  body(b, a, disp, count);

  { The descriptor (2). }
  if (ret_class = rlen_null) or else (ret_class >= rlen_r8) then
    flags := 0
  else if ret_class = rlen_r4 then
    flags := 3
  else if b^.blk_atts.a0_ptr_ret then
    flags := 2
  else
    flags := 1;
  sig := 0;
  if in_block then begin
    flags := flags + 16;
    count := 0;
  end
  else
    sig := signature(a, count);
  l('	.section ".data","aw",@progbits~');
  l('	.p2align 2~');
  if not b^.blk_atts.local_name_only then begin
    s('	.globl	~'); name(b^.xp[74]); eol;
  end;
  s('	.type	~'); name(b^.xp[74]); l(', %function~');
  name(b^.xp[74]); l(':~');
  s('	.hword	0xa31f, ~'); n(flags); eol;
  s('	.word	~'); entry_name(b); eol;
  s('	.word	~');
  if sig = 0 then c('0') else lab(sig);
  eol;
  s('	.hword	0, ~');
  if sig = 0 then n(count) else c('0');
  eol;
  routine := nil;
end;

{ ---- data ---- }

{ place - where symbol v is, as an operand of .word. }

procedure place(v: np); options(val_param); internal;
begin
  if (v^.kind = var_name) and then ((v^.vr_vat = static_vat) or else (v^.vr_vat = xstatic_vat)) then begin
    data_label(section_of(v)); c('+');
    n(static_off(v));
  end
  else
    name(get_name(v));
end;

procedure pointer_const(p: np; off: integer32); options(val_param); internal;
var
  t, sect: np;
  at: integer32;
begin
  t := p;
  if is_tree(t) and then (t^.tr_op = addr_top) then
    t := t^.tr_opnd[1];
  while t^.kind = disp_node do begin
    off := off + t^.xl[8];
    t := t^.xp[6];
  end;
  if t^.kind = ptr_node then
    t := t^.xp[6];
  if is_int(t) then begin
    s('	.word	~');
    n(t^.int_value + off);
    eol;
    return;
  end;
  s('	.word	~');
  case t^.kind of
    var_name, function_blk, procedure_blk: place(t);
    addr_con:
      if in_data(t, sect, at) then begin
        data_label(sect);
        off := off + at;
      end
      else begin
        place(t^.xp[2]);
        off := off + t^.xl[3];
      end;
    reloc_absolute_addr_con:
      if in_data(t, sect, at) then begin
        data_label(sect);
        off := off + at;
      end
      else begin
        place(t^.xp[3]);
        off := off + t^.xl[4];
      end;
    otherwise nope('an address in initial data, kind~', ord(t^.kind));
  end;
  if off <> 0 then begin
    if off > 0 then c('+');
    n(off);
  end;
  eol;
end;

{ single_const - the double p as a single, rounded by the machine. }

procedure bytes_const(p: univ_ptr; count: integer32); options(val_param); internal; forward;

procedure single_const(p: np); options(val_param); internal;
var
  r: real;
begin
  r := p^.real_value;
  bytes_const(addr(r), 4);
end;

procedure bytes_const;
type
  bytes_t = array [0..100000] of char;
  bytes_ptr_t = ^bytes_t;
var
  i: integer32;
begin
  for i := 0 to count - 1 do begin
    if i mod 16 = 0 then begin
      if i > 0 then eol;
      s('	.byte	~');
    end
    else
      c(',');
    n(ord(bytes_ptr_t(p)^[i]));
  end;
  if count > 0 then
    eol;
end;

{ constant - p in initial data; its bytes. }

function constant(p: np): integer32; options(val_param); internal;
begin
  constant := 4;
  case p^.kind of
    blogical_ob, binteger_ob, ubinteger_ob, char_ob: begin
      s('	.byte	~'); n(p^.int_value & 255); eol;
      constant := 1;
    end;
    slogical_ob, sinteger_ob, integer_ob, usinteger_ob, uinteger_ob, char16_ob: begin
      s('	.hword	~'); n(p^.int_value & 16#FFFF); eol;
      constant := 2;
    end;
    llogical_ob, linteger_ob, ulinteger_ob: begin
      s('	.word	0x~'); h(p^.int_value, 8); eol;
    end;
    char_string_ob: begin
      bytes_const(addr(p^.str_chars), p^.str_len);
      constant := p^.str_len;
    end;
    dpreal_ob: begin
      bytes_const(addr(p^.real_value), 8);
      constant := 8;
    end;
    real_ob:
      single_const(p);
    set_con_ob: begin
      bytes_const(addr(p^.set_words), p^.set_len);
      constant := p^.set_len;
    end;
    rec_const_ob: begin
      if p^.xp[1] <> nil then
        nope('a record constant with an address in it~', 0);
      bytes_const(addr(p^.xl[3]), p^.xl[2]);
      constant := p^.xl[2];
    end;
    otherwise
      pointer_const(p, 0);
  end;
end;

{ initial - the data nodes chained from d (through +4), each at its
  variable's displacement plus its offset when in_module, sorted; then
  zeros up to size. }

procedure initial(d: np; low, size: integer32; in_module: boolean); options(val_param); internal;
type
  ends_t = array [1..max_data] of integer32;
var
  at: static ends_t;
  i, gap: integer32;
  p, q: np;
  o, now, r, done: integer32;
begin
  n_data := 0;
  p := d;
  while p <> nil do begin
    if p^.kind <> fdata_nlist then begin
      nope('initial data of kind~', ord(p^.kind));
      return;
    end;
    if n_data = max_data then begin
      nope('more initial values than~', max_data);
      return;
    end;
    o := p^.xl[3];
    if in_module then
      o := o + static_off(p^.xp[2]) - low;
    n_data := n_data + 1;
    data_node[n_data] := p;
    at[n_data] := o;
    p := p^.xp[1];
  end;
  gap := n_data div 2;
  while gap > 0 do begin
    for i := gap + 1 to n_data do begin
      o := at[i];
      q := data_node[i];
      r := i;
      while (r > gap) and then (at[r - gap] > o) do begin
        at[r] := at[r - gap];
        data_node[r] := data_node[r - gap];
        r := r - gap;
      end;
      at[r] := o;
      data_node[r] := q;
    end;
    gap := gap div 2;
  end;
  now := 0;
  for i := 1 to n_data do begin
    if at[i] < now then
      nope('initial values that overlap at~', at[i]);
    if at[i] > now then begin
      s('	.zero	~'); n(at[i] - now); eol;
      now := at[i];
    end;
    q := data_node[i]^.xp[4];
    if q^.kind = fdata_clist then
      while q <> nil do begin
        for r := 1 to q^.xl[3] do
          now := now + constant(q^.xp[2]);
        q := q^.xp[1];
      end
    else begin
      done := constant(q);
      now := now + done;
    end;
  end;
  if size > now then begin
    s('	.zero	~'); n(size - now); eol;
  end;
end;

{ put_section - the unit's data section p. }

procedure put_section(p: np); options(val_param); internal;
begin
  if p^.xp[7] = nil then begin
    s('	.section ".bss.moddata~'); section_name(p); l('","aw",@nobits~');
  end
  else begin
    s('	.section ".moddata~'); section_name(p); l('","aw",@progbits~');
  end;
  l('	.p2align 3~');
  n_start := n_start + 1;
  s('.Ldcc.start~'); if n_start > 1 then n(n_start); l(':~');
  s('	.set	~'); data_label(p); s(', .Ldcc.start~'); if n_start > 1 then n(n_start);
  c('+'); n(-p^.xl[4]); eol;
  initial(p^.xp[7], p^.xl[4], p^.xl[5] - p^.xl[4] + p^.xl[6], true);
end;

procedure data; internal;
var
  b: np;
  te: texp_t;
  i: integer;
  p: np;
begin
  { The unit's own section, then the named ones with something in them. }
  p := il_110;
  while p <> nil do begin
    if not is_named(p) then
      put_section(p);
    p := p^.xp[1];
  end;
  p := il_110;
  while p <> nil do begin
    if is_named(p) and then ((p^.xp[7] <> nil) or else (p^.xl[5] + p^.xl[6] > 0)) then
      put_section(p);
    p := p^.xp[1];
  end;
  { Global names in it, and those without a value (-BSS). }
  b := il_184;
  while b <> nil do begin
    p := b^.xp[4];
    while p <> nil do begin
      if p^.kind = var_name then
        if (p^.vr_vat = externdef_vat) or else (p^.vr_vat = xextrndef_vat) then begin
          s('	.globl	~'); name(p^.xp[1]); eol;
          s('	.set	~'); name(p^.xp[1]); s(', ~'); data_label(section_of(p)); c('+'); n(static_off(p)); eol;
        end
        else if (p^.vr_vat = extern_vat) and then (var_$bss in p^.vr_attr) then begin
          type_exp(p, addr(te));
          s('	.comm	~'); name(p^.xp[1]); c(','); n(te.size); l(',8~');
        end;
      p := p^.xp[4];
    end;
    b := b^.xp[1];
  end;
  { The global variables, one section each (10.2). }
  p := il_118;
  while p <> nil do begin
    if p^.xp[9] <> nil then begin
      s('	.section ".data.overlay.~');
      for i := 1 to p^.xp[1]^.idnt_len do
        c(p^.xp[1]^.idnt_name[i]);
      l('","aw",@progbits~');
      l('	.p2align 3~');
      s('	.globl	~'); name(p^.xp[1]); eol;
      name(p^.xp[1]); l(':~');
      initial(p^.xp[9], 0, p^.xl[5], false);
    end
    else if p^.xl[5] > 0 then begin
      s('	.comm	~'); name(p^.xp[1]); c(','); n(p^.xl[5]); l(',8~');
    end;
    p := p^.xp[2];
  end;
end;

{ run_backend - runbackend.pas's heading.  The m68k's back end, whose name
  the build changes, or this one. }

procedure run_backend;
var
  b, t: np;
  v: ev_$string_ptr_t;
  len: integer;
begin
  if not ev_$get_var('DCC_TARGET', 10, v, len) then begin
    run_backend_m68k(lang, do_lex, line, hook);
    return;
  end;
  if not ev_$get_var('DCC_BLOCK', 9, more_names, more_len) then
    more_len := 0;
  if (cargs_$options.tree <> 0) then
    do_lex^;
  l('// by dcc~');
  writing := true;
  l('// aarch64_be, docs/sau31-native-format.md~');
  t := il_d4;
  while (t <> nil) and then not failed do begin
    b := t^.xp[2]^.xp[12];
    routine_code(b);
    t := b^.xp[26]^.xp[2];
  end;
  writing := true;
  if not failed then
    data;
  a64_$close(not failed);
  if failed then
    pgm_$set_severity(4);
end;
