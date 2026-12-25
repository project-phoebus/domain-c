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
  end;
  args_t = array [1..64] of arg_t;
  { The registers and the stack given out so far. }
  regs_t = record
    x, v: integer;
    stack: integer32;
  end;

const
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
  n_data: static integer32 := 0;
  data_node: static array [1..max_data] of np;

function a64_$heading(b: np): integer; options(val_param); extern;
function a64_$param_type(b: np; i: integer): np; options(val_param); extern;
function a64_$noted(n: np; i: integer): np; options(val_param); extern;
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

{ imm - constant v into w register r. }

procedure imm(r: integer; v: integer32); options(val_param); internal;
begin
  s('	mov	w~'); n(r); s(', #~'); n(v & 16#FFFF); eol;
  if (rshft(v, 16) & 16#FFFF) <> 0 then begin
    s('	movk	w~'); n(r); s(', #~'); n(rshft(v, 16) & 16#FFFF); l(', lsl #16~');
  end;
end;

{ near - x register r := register `from' (29, or 31 for SP) plus off. }

procedure near(r, from: integer; off: integer32); options(val_param); internal;
var
  a: integer32;
begin
  a := abs(off);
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
  if out_max + slot > 4080 then begin
    near(17, 31, out_max + slot);
    c(chr(9)); s(op); c(chr(9)); c(reg); n(r); l(', [x17]~');
  end
  else begin
    c(chr(9)); s(op); c(chr(9)); c(reg); n(r); s(', [sp, #~'); n(out_max + slot); l(']~');
  end;
end;

{ frame_addr - x register r := the address of displacement disp from A6. }

procedure frame_addr(r: integer; disp: integer32); options(val_param); internal;
begin
  if in_block and then (disp >= 8) then begin
    temp_op('ldr~', 'x', r, block_slot);
    if disp <> 8 then
      near(r, r, disp - 8);
  end
  else
    near(r, 29, disp - a6_off);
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

{ cell_start, cell_end - before and after the contents of a cell (3.3),
  which cell_end loads into w register r. }

function cell_start: integer32; internal;
var
  k: integer32;
begin
  k := new_label;
  l('	.pushsection ".data","aw",@progbits~');
  l('	.p2align 2~');
  lab(k); l(':~');
  cell_start := k;
end;

procedure cell_end(r: integer; k: integer32); options(val_param); internal;
begin
  l('	.popsection~');
  s('	adrp	x~'); n(r); s(', ~'); lab(k); eol;
  s('	ldr	w~'); n(r); s(', [x~'); n(r); s(', :lo12:~'); lab(k); l(']~');
end;

{ cell - the longword that leads to symbol p (3.3); its address's contents
  into w register r. }

procedure cell(r: integer; p: np); options(val_param); internal;
var
  k: integer32;
begin
  k := cell_start;
  s('	.word	~'); name(p); eol;
  cell_end(r, k);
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

{ data_addr - x register r := the unit's data section sect plus off; one
  that is not pure through a cell (3.3). }

procedure data_addr(r: integer; sect: np; off: integer32); options(val_param); internal;
var
  k: integer32;
begin
  if is_pure(sect) then begin
    s('	adrp	x~'); n(r); s(', ~'); data_label(sect); eol;
    s('	add	x~'); n(r); s(', x~'); n(r); s(', :lo12:~'); data_label(sect); eol;
  end
  else begin
    k := cell_start;
    s('	.word	~'); data_label(sect); eol;
    cell_end(r, k);
  end;
  if off <> 0 then
    near(r, r, off);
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

{ ---- evaluation ---- }

procedure val(p: np; k: integer); options(val_param); internal; forward;
procedure adr(p: np); options(val_param); internal; forward;
procedure call(p: np); options(val_param); internal; forward;

{ ld, st - class k at [x`a'] into or from register 0 (w, s or d; w `r'). }

procedure ld(k, r, a: integer); options(val_param); internal;
begin
  case k of
    rlen_byte: s('	ldrb	w~');
    rlen_word: s('	ldrh	w~');
    rlen_long, rlen_addr: s('	ldr	w~');
    rlen_r4: s('	ldr	s~');
    rlen_r8: s('	ldr	d~');
    otherwise nope('a load of class~', k);
  end;
  n(r); s(', [x~'); n(a); l(']~');
end;

procedure st(k, r, a: integer); options(val_param); internal;
begin
  case k of
    rlen_byte: s('	strb	w~');
    rlen_word: s('	strh	w~');
    rlen_long, rlen_addr: s('	str	w~');
    rlen_r4: s('	str	s~');
    rlen_r8: s('	str	d~');
    otherwise nope('a store of class~', k);
  end;
  n(r); s(', [x~'); n(a); l(']~');
end;

{ keep, back - the value of class k in register 0 to and from the frame. }

procedure keep(k: integer; slot: integer32); options(val_param); internal;
begin
  case k of
    rlen_r4: temp_op('str~', 's', 0, slot);
    rlen_r8: temp_op('str~', 'd', 0, slot);
    otherwise temp_op('str~', 'x', 0, slot);
  end;
end;

procedure back(k, r: integer; slot: integer32); options(val_param); internal;
begin
  case k of
    rlen_r4: temp_op('ldr~', 's', r, slot);
    rlen_r8: temp_op('ldr~', 'd', r, slot);
    otherwise temp_op('ldr~', 'x', r, slot);
  end;
end;

{ widen - w register r, a value of class k, to 32 bits. }

procedure widen(k, r: integer; signed: boolean); options(val_param); internal;
begin
  if (k <> rlen_byte) and then (k <> rlen_word) then
    return;
  if signed then s('	sxt~') else s('	uxt~');
  if k = rlen_byte then c('b') else c('h');
  s('	w~'); n(r); s(', w~'); n(r); eol;
end;

{ copy_bytes - size bytes from [x1] to [x0]; w2 and w3 lost. }

procedure copy_bytes(size: integer32); options(val_param); internal;
var
  k: integer32;
  at: integer32;
begin
  at := 0;
  if size > 256 then begin
    imm(3, size);
    k := new_label;
    lab(k); l(':~');
    l('	ldrb	w2, [x1], #1~');
    l('	strb	w2, [x0], #1~');
    l('	subs	w3, w3, #1~');
    s('	b.ne	~'); lab(k); eol;
    return;
  end;
  while size - at >= 8 do begin
    s('	ldr	x2, [x1, #~'); n(at); l(']~');
    s('	str	x2, [x0, #~'); n(at); l(']~');
    at := at + 8;
  end;
  if size - at >= 4 then begin
    s('	ldr	w2, [x1, #~'); n(at); l(']~');
    s('	str	w2, [x0, #~'); n(at); l(']~');
    at := at + 4;
  end;
  if size - at >= 2 then begin
    s('	ldrh	w2, [x1, #~'); n(at); l(']~');
    s('	strh	w2, [x0, #~'); n(at); l(']~');
    at := at + 2;
  end;
  if size - at >= 1 then begin
    s('	ldrb	w2, [x1, #~'); n(at); l(']~');
    s('	strb	w2, [x0, #~'); n(at); l(']~');
  end;
end;

{ two - the values of a and b, of classes ka and kb, in registers 0 and 1. }

procedure two(a: np; ka: integer; b: np; kb: integer); options(val_param); internal;
var
  t: integer32;
  saved: integer32;
begin
  saved := temp_now;
  val(a, ka);
  if is_int(b) and then (kb <> rlen_r4) and then (kb <> rlen_r8) then
    imm(1, b^.int_value)
  else begin
    t := temp(8);
    keep(ka, t);
    val(b, kb);
    if kb = rlen_r4 then
      l('	fmov	s1, s0~')
    else if kb = rlen_r8 then
      l('	fmov	d1, d0~')
    else
      l('	mov	x1, x0~');
    back(ka, 0, t);
  end;
  temp_now := saved;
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

{ compare - the flags of comparison p. }

procedure compare(p: np); options(val_param); internal;
var
  k: integer;
  signed: boolean;
  again, out: integer32;
begin
  k := p^.tr_w26;
  if p^.tr_op = agg_compare_top then begin
    { Byte by byte: x2 counts. }
    again := temp(8);
    adr(p^.tr_opnd[1]);
    keep(rlen_addr, again);
    adr(p^.tr_opnd[2]);
    l('	mov	x1, x0~');
    back(rlen_addr, 0, again);
    imm(2, p^.xl[5]);
    again := new_label;
    out := new_label;
    lab(again); l(':~');
    l('	ldrb	w3, [x0], #1~');
    l('	ldrb	w4, [x1], #1~');
    l('	cmp	w3, w4~');
    s('	b.ne	~'); lab(out); eol;
    l('	sub	w2, w2, #1~');
    s('	cbnz	w2, ~'); lab(again); eol;
    lab(out); l(':~');
  end
  else if p^.tr_op = f_compare_top then begin
    two(p^.tr_opnd[1], k, p^.tr_opnd[2], k);
    if k = rlen_r4 then l('	fcmp	s0, s1~') else l('	fcmp	d0, d1~');
  end
  else begin
    if (k = rlen_r4) or else (k = rlen_r8) or else (k > rlen_r8) then
      nope('a comparison of class~', k);
    signed := p^.tr_w28 >= cond_pl;
    two(p^.tr_opnd[1], k, p^.tr_opnd[2], k);
    widen(k, 0, signed);
    widen(k, 1, signed);
    l('	cmp	w0, w1~');
  end;
end;

function is_compare(p: np): boolean; options(val_param); internal;
begin
  is_compare := is_tree(p) and then (p^.tr_op in [compare_top, f_compare_top, agg_compare_top]);
end;

{ divide - w0 by w1, for a quotient or a remainder. }

procedure divide(signed, rest, known: boolean); options(val_param); internal;
var
  k: integer32;
begin
  if not known then begin
    k := new_label;
    s('	cbnz	w1, ~'); lab(k); eol;
    l('	brk	#5~');
    lab(k); l(':~');
  end;
  if signed then l('	sdiv	w2, w0, w1~') else l('	udiv	w2, w0, w1~');
  if rest then
    l('	msub	w0, w2, w1, w0~')
  else
    l('	mov	w0, w2~');
end;

{ arith - register 0 := register 0 op register 1, class k. }

procedure arith(in op: univ text_t; k: integer); options(val_param); internal;
var
  r: char;
begin
  r := 'w';
  if k = rlen_r4 then r := 's';
  if k = rlen_r8 then r := 'd';
  c(chr(9)); s(op); c(chr(9));
  c(r); s('0, ~'); c(r); s('0, ~'); c(r); l('1~');
end;

{ convert - register 0 from class k to class t, one of them real.  Only a
  longword is ever unsigned here, as in cg_tree_$needs_lib_support. }

procedure convert(k, t: integer; signed: boolean); options(val_param); internal;
begin
  if k = t then
    return;
  case k of
    rlen_r4:
      if t = rlen_r8 then l('	fcvt	d0, s0~')
      else if signed or else (t <> rlen_long) then l('	fcvtzs	w0, s0~')
      else l('	fcvtzu	w0, s0~');
    rlen_r8:
      if t = rlen_r4 then l('	fcvt	s0, d0~')
      else if signed or else (t <> rlen_long) then l('	fcvtzs	w0, d0~')
      else l('	fcvtzu	w0, d0~');
    otherwise begin
      widen(k, 0, true);
      if signed or else (k <> rlen_long) then s('	scvtf	~') else s('	ucvtf	~');
      if t = rlen_r4 then l('s0, w0~') else l('d0, w0~');
    end;
  end;
end;

{ real_const - the double p holds as class k. }

procedure real_const(p: np; k: integer); options(val_param); internal;
begin
  imm(0, p^.bits[2]);
  s('	movk	x0, #~'); n(p^.bits[1] & 16#FFFF); l(', lsl #32~');
  s('	movk	x0, #~'); n(rshft(p^.bits[1], 16) & 16#FFFF); l(', lsl #48~');
  l('	fmov	d0, x0~');
  if k = rlen_r4 then
    l('	fcvt	s0, d0~')
  else if k <> rlen_r8 then
    nope('a real constant as class~', k);
end;

{ operator - the value of tree p, of its own class, in register 0; an
  aggregate's address in x0. }

procedure operator(p: np); options(val_param); internal;
var
  k, a, b: integer;
  signed: boolean;
  x, y: np;
  w: integer32;
begin
  k := p^.tr_rlen;
  a := p^.tr_w26;
  b := p^.tr_w28;
  signed := p^.xb[15].b14;
  x := nil;
  y := nil;
  if p^.tr_count >= 1 then
    x := p^.tr_opnd[1];
  if p^.tr_count >= 2 then
    y := p^.tr_opnd[2];
  case p^.tr_op of
    nop_top, value_top:
      if k = rlen_agg then adr(x) else val(x, k);
    addr_top:
      adr(x);
    extend_top: begin
      val(x, a);
      widen(a, 0, signed);
    end;
    add_top: begin two(x, k, y, k); arith('add~', k); end;
    sub_top: begin two(x, k, y, k); arith('sub~', k); end;
    and_top, set_and_top: begin two(x, k, y, k); arith('and~', k); end;
    or_top, set_or_top: begin two(x, k, y, k); arith('orr~', k); end;
    set_diff_top: begin two(x, k, y, k); arith('bic~', k); end;
    eor_top: begin two(x, k, y, k); arith('eor~', k); end;
    neg_top: begin val(x, k); l('	neg	w0, w0~'); end;
    not_top: begin val(x, k); l('	mvn	w0, w0~'); end;
    abs_top: begin
      val(x, k);
      widen(k, 0, true);
      l('	cmp	w0, #0~');
      l('	cneg	w0, w0, mi~');
    end;
    max_top, min_top: begin
      two(x, k, y, k);
      widen(k, 0, signed);
      widen(k, 1, signed);
      l('	cmp	w0, w1~');
      if p^.tr_op = max_top then
        if signed then l('	csel	w0, w0, w1, gt~') else l('	csel	w0, w0, w1, hi~')
      else
        if signed then l('	csel	w0, w0, w1, lt~') else l('	csel	w0, w0, w1, lo~');
    end;
    mul_top: begin
      two(x, a, y, b);
      widen(a, 0, signed);
      widen(b, 1, signed);
      arith('mul~', rlen_long);
    end;
    divide_top, div_top, mod_top, signed_div_top, unsigned_div_top, signed_mod_top, unsigned_mod_top: begin
      if p^.tr_op in [signed_div_top, signed_mod_top] then signed := true;
      if p^.tr_op in [unsigned_div_top, unsigned_mod_top] then signed := false;
      two(x, a, y, b);
      widen(a, 0, signed);
      widen(b, 1, signed);
      divide(signed, p^.tr_op in [mod_top, signed_mod_top, unsigned_mod_top],
          is_int(y) and then (y^.int_value <> 0));
    end;
    lshf_top, alshf_top: begin
      two(x, a, y, b);
      widen(b, 1, false);
      arith('lsl~', rlen_long);
    end;
    rshf_top, arshf_top: begin
      two(x, a, y, b);
      widen(a, 0, p^.tr_op = arshf_top);
      widen(b, 1, false);
      if p^.tr_op = arshf_top then arith('asr~', rlen_long) else arith('lsr~', rlen_long);
    end;
    compare_top, f_compare_top, agg_compare_top: begin
      compare(p);
      s('	csetm	w0, ~');
      cond(b, p^.tr_op = f_compare_top, false);
      eol;
    end;
    unpack_top: begin
      { A field of b bits, the operand's bit y the first from the left. }
      if not is_int(y) then
        nope('a bit field at a variable place, UNPACK~', 0)
      else begin
        val(x, a);
        w := 8 * size_of_class(a) - y^.int_value - b;
        if signed then s('	sbfx	w0, w0, #~') else s('	ubfx	w0, w0, #~');
        n(w); s(', #~'); n(b); eol;
      end;
    end;
    f_add_top: begin two(x, k, y, k); arith('fadd~', k); end;
    f_sub_top: begin two(x, k, y, k); arith('fsub~', k); end;
    f_mul_top: begin two(x, k, y, k); arith('fmul~', k); end;
    f_div_top: begin two(x, k, y, k); arith('fdiv~', k); end;
    f_neg_top: begin
      val(x, k);
      if k = rlen_r4 then l('	fneg	s0, s0~') else l('	fneg	d0, d0~');
    end;
    f_extend_top: begin
      val(x, a);
      convert(a, k, signed);
    end;
    f_math_top:
      if (a = math_abs) or else (a = math_sqrt) then begin
        val(x, k);
        if a = math_abs then s('	fabs	~') else s('	fsqrt	~');
        if k = rlen_r4 then l('s0, s0~') else l('d0, d0~');
      end
      else
        nope('the function F_MATH~', a);
    index_top: begin
      two(x, rlen_addr, y, a);
      if a <> rlen_long then
        widen(rlen_word, 1, true);
      l('	add	w0, w0, w1~');
    end;
    call_top, func_call_top:
      call(p);
    otherwise
      nope('the operator~', ord(p^.tr_op));
  end;
end;

{ val - see above: the value of p as class k.  A tree used more than once
  is evaluated the first time and kept (`uc=' in the listing). }

procedure val;
var
  i: integer;
  own: integer;
  size: integer32;
  signed: boolean;
begin
  if is_int(p) or else (p^.kind = nil_ob) then begin
    if (k = rlen_r4) or else (k = rlen_r8) then begin
      imm(0, p^.int_value);
      convert(rlen_long, k, true);
    end
    else if p^.kind = nil_ob then
      imm(0, 0)
    else
      imm(0, p^.int_value);
  end
  else if (p^.kind = real_ob) or else (p^.kind = dpreal_ob) then
    real_const(p, k)
  else if is_tree(p) then begin
    own := p^.tr_rlen;
    if own = rlen_agg then
      own := rlen_addr;
    if p^.xw[8] > 1 then begin
      i := n_memo;
      while (i > 0) and then (memo_node[i] <> p) do
        i := i - 1;
      if i > 0 then
        back(own, 0, memo_slot[i])
      else
        operator(p);
      if i > 0 then
      else if n_memo = max_memo then
        nope('so many shared values as~', max_memo)
      else begin
        n_memo := n_memo + 1;
        memo_node[n_memo] := p;
        memo_slot[n_memo] := perm(8);
        keep(own, memo_slot[n_memo]);
      end;
    end
    else
      operator(p);
    if ((own = rlen_r4) or else (own = rlen_r8)) and then (k <> own) then
      convert(own, k, true);
  end
  else
    case p^.kind of
      addr_con, reloc_absolute_addr_con, db_register, sb_register, function_blk, procedure_blk,
          entry_blk:
        adr(p);
      var_name, ptr_node, disp_node, dindex_node, sym_disp_node: begin
        adr(p);
        if k <> rlen_agg then begin
          { A longer object than wanted is cut, as its lower end counts. }
          own := class_of(p, size, signed);
          if (own <> k) and then (own in [rlen_byte, rlen_word, rlen_long, rlen_addr]) and then
             (k in [rlen_byte, rlen_word, rlen_long, rlen_addr]) and then
             (p^.kind = var_name) and then (size > size_of_class(k)) then
            ld(own, 0, 0)
          else
            ld(k, 0, 0);
        end;
      end;
      otherwise
        nope('a value of kind~', ord(p^.kind));
    end;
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

{ add_disp - x0 := x0 plus displacement d, base what x0 was made from.  A
  parameter in a block has another distance from A6 than the trees think. }

procedure add_disp(base: np; d: integer32); options(val_param); internal;
begin
  if in_block and then (d >= 8) and then on_frame(base) then begin
    frame_addr(1, d);
    frame_addr(2, 0);
    l('	add	x0, x0, x1~');
    l('	sub	x0, x0, x2~');
  end
  else if d <> 0 then
    near(0, 0, d);
  { An address has 32 bits. }
  l('	mov	w0, w0~');
end;

{ adr - the address of object p in x0. }

procedure adr;
var
  t: integer32;
  saved: integer32;
  v: np;
begin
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
            frame_addr(0, p^.xl[14]);
        end;
        static_vat, xstatic_vat:
          data_addr(0, section_of(p), static_off(p));
        extern_vat, externdef_vat, xextrndef_vat:
          cell(0, p^.xp[1]);
        otherwise
          nope('a variable of allocation~', ord(p^.vr_vat));
      end;
    ptr_node:
      val(p^.xp[6], rlen_addr);
    disp_node: begin
      adr(p^.xp[6]);
      if p^.xl[8] <> 0 then
        add_disp(p^.xp[6], p^.xl[8]);
    end;
    sym_disp_node: begin
      adr(p^.xp[6]);
      v := p^.xp[8];
      case v^.vr_vat of
        local_vat, dynm_vat, param_vat, xdynm_vat:
          add_disp(p^.xp[6], v^.xl[14]);
        static_vat, xstatic_vat, externdef_vat, xextrndef_vat: begin
          if (p^.xp[6]^.kind = db_register) and then (section_of(v) <> routine^.xp[48]) then
            nope('a variable by the base of another section, at~', v^.xl[14]);
          add_disp(p^.xp[6], static_off(v));
        end;
        otherwise
          nope('SYM_DISP of allocation~', ord(v^.vr_vat));
      end;
    end;
    dindex_node: begin
      saved := temp_now;
      if p^.xl[8] <> 0 then
        nope('a DINDEX node with a displacement~', p^.xl[8]);
      if is_int(p^.xp[9]) then begin
        val(p^.xp[6], rlen_addr);
        t := lshft(p^.xp[9]^.int_value, p^.xw[20]);
        if t <> 0 then begin
          imm(1, t);
          l('	add	w0, w0, w1~');
        end;
      end
      else begin
        val(p^.xp[6], rlen_addr);
        t := temp(8);
        keep(rlen_addr, t);
        if p^.xw[21] = 4 then
          val(p^.xp[9], rlen_long)
        else begin
          val(p^.xp[9], rlen_word);
          widen(rlen_word, 0, true);
        end;
        back(rlen_addr, 1, t);
        s('	add	w0, w1, w0~');
        if p^.xw[20] <> 0 then begin
          s(', lsl #~');
          n(p^.xw[20]);
        end;
        eol;
      end;
      temp_now := saved;
    end;
    db_register:
      data_addr(0, routine^.xp[48], 0);
    sb_register:
      frame_addr(0, 0);
    addr_con: begin
      if in_data(p, v, t) then
        data_addr(0, v, t)
      else if not (ord(p^.xc[20]) in [0, 2, 3, 4, 5, 9]) then
        nope('an address constant of type~', ord(p^.xc[20]))
      else begin
        cell(0, get_name(p^.xp[2]));
        if p^.xl[3] <> 0 then
          near(0, 0, p^.xl[3]);
      end;
    end;
    reloc_absolute_addr_con:
      if in_data(p, v, t) then
        data_addr(0, v, t)
      else begin
        cell(0, get_name(p^.xp[3]));
        if p^.xl[4] <> 0 then
          near(0, 0, p^.xl[4]);
      end;
    function_blk, procedure_blk, entry_blk:
      cell(0, p^.xp[74]);
    tree_node, gen_tree_node:
      if p^.tr_rlen = rlen_agg then
        val(p, rlen_agg)
      else if (p^.tr_op = nop_top) or else (p^.tr_op = value_top) then
        adr(p^.tr_opnd[1])
      else begin
        { A value, as a structure of 2 or 4 bytes that a call gave. }
        val(p, p^.tr_rlen);
        t := perm(8);
        near(1, 31, out_max + t);
        st(p^.tr_rlen, 0, 1);
        l('	mov	x0, x1~');
      end;
    otherwise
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

{ signature - a's n1 arguments as a string of bytes (2.2) at a new label,
  the answer; 0 when each is a longword. }

function signature(var a: args_t; n1: integer): integer32; internal;
var
  i: integer;
  k: integer32;
  plain: boolean;
begin
  plain := true;
  for i := 1 to n1 do
    if a[i].kind <> 1 then
      plain := false;
  if plain then
    signature := 0
  else begin
    k := new_label;
    signature := k;
    l('	.pushsection ".rodata","a",@progbits~');
    lab(k); l(':~');
    for i := 1 to n1 do begin
      s('	.byte	~');
      n(a[i].kind);
      if a[i].kind = 8 then begin
        s(', ~'); n(a[i].size div 256); s(', ~'); n(a[i].size mod 256);
      end
      else if a[i].kind > 8 then begin
        s(', ~'); n(a[i].n);
      end;
      eol;
    end;
    l('	.byte	0~');
    l('	.popsection~');
  end;
end;

{ call_cell - a cell for calls (3.1), for a procedure variable (3.2) when
  p is nil; x16 its address. }

procedure call_cell(p: np; flags: integer; sig: integer32; count: integer); options(val_param); internal;
var
  k: integer32;
begin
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
  s('	.hword	~'); n(flags); s(', ~');
  if sig = 0 then n(count) else c('0');
  eol;
  l('	.popsection~');
  s('	adrp	x16, ~'); lab(k); eol;
  s('	add	x16, x16, :lo12:~'); lab(k); eol;
end;

{ words - the registers an aggregate of size bytes takes. }

function words(size: integer32): integer; options(val_param); internal;
begin
  if size > 16 then words := 1 else words := (size + 7) div 8;
end;

{ pass - argument a to its registers, or to the stack (4). }

procedure pass(var a: arg_t; var r: regs_t); internal;
var
  k, w: integer;
begin
  case a.kind of
    1, 2, 3, 4, 5:
      if r.x < 8 then begin
        temp_op('ldr~', 'x', r.x, a.slot);
        r.x := r.x + 1;
        return;
      end
      else
        temp_op('ldr~', 'x', 11, a.slot);
    6:
      if r.v < 8 then begin
        temp_op('ldr~', 's', r.v, a.slot);
        r.v := r.v + 1;
        return;
      end
      else
        temp_op('ldr~', 'w', 11, a.slot);
    7:
      if r.v < 8 then begin
        temp_op('ldr~', 'd', r.v, a.slot);
        r.v := r.v + 1;
        return;
      end
      else
        temp_op('ldr~', 'x', 11, a.slot);
    8: begin
      w := words(a.size);
      if r.x + w > 8 then
        r.x := 8;
      for k := 0 to w - 1 do begin
        if a.size > 16 then
          near(11, 31, out_max + a.slot)
        else
          temp_op('ldr~', 'x', 11, a.slot + 8 * k);
        if r.x < 8 then begin
          s('	mov	x~'); n(r.x); l(', x11~');
          r.x := r.x + 1;
        end
        else begin
          s('	str	x11, [sp, #~'); n(r.stack); l(']~');
          r.stack := r.stack + 8;
        end;
      end;
      return;
    end;
    9, 10: begin
      if r.v + a.n > 8 then begin
        r.v := 8;
        for k := 0 to (integer(a.size) + 7) div 8 - 1 do begin
          temp_op('ldr~', 'x', 11, a.slot + 8 * k);
          s('	str	x11, [sp, #~'); n(r.stack); l(']~');
          r.stack := r.stack + 8;
        end;
      end
      else
        for k := 0 to a.n - 1 do begin
          if a.kind = 9 then
            temp_op('ldr~', 's', r.v, a.slot + 4 * k)
          else
            temp_op('ldr~', 'd', r.v, a.slot + 8 * k);
          r.v := r.v + 1;
        end;
      return;
    end;
  end;
  s('	str	x11, [sp, #~'); n(r.stack); l(']~');
  r.stack := r.stack + 8;
end;

{ call - the call of tree p: its value in register 0, an aggregate's
  address in x0.  The arguments are evaluated last first, as Apollo's
  back end does. }

procedure call;
var
  a: args_t;
  r: regs_t;
  callee, desig, g, v, v_known: np;
  i, j, count, first: integer;
  cls, heading, k: integer;
  size, sz, target, hidden, blk, pos, sig: integer32;
  cc, by_address, variable, here, to_block, to_regs, signed, twice: boolean;
  flags, kind, nr: integer;
begin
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
  end;
  count := p^.tr_count - 1 + first;
  if count > 64 then begin
    nope('so many arguments as~', count);
    return;
  end;

  for i := p^.tr_count downto 2 do begin
    g := p^.tr_opnd[i];
    j := i - 1 + first;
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
        adr(g)
      else begin
        { A constant's or an expression's value has a place of its own. }
        k := class_of(g, sz, signed);
        if is_int(g) then
          case cls of
            7: k := rlen_byte;
            8: k := rlen_word;
            otherwise k := rlen_long;
          end;
        if k = rlen_agg then
          val(g, k)
        else begin
          val(g, k);
          pos := perm(8);
          near(1, 31, out_max + pos);
          st(k, 0, 1);
          l('	mov	x0, x1~');
        end;
      end;
      a[j].slot := temp(8);
      keep(rlen_addr, a[j].slot);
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
          v := a64_$noted(desig, i - 1);
          if v = nil then
            nope('an argument of unknown type, number~', i - 1);
        end;
        kind := a64_$structure(v, nr);
        { Without a heading C makes a longword of all but structures. }
        if (kind = 0) and then not is_int(g) and then ((k = rlen_agg) or else ((size < 4) and then
           (not (callee^.kind in [procedure_blk, function_blk, entry_blk]) or else
            (a64_$param_type(callee, i - 1) = nil)))) then
          kind := 8;
      end;
      { Without a heading C lets a longword meet a parameter that is a
        structure of 4 bytes, or the reverse; on the 68k they are the same.
        So the 4 bytes go into both halves: the format gives one no meaning. }
      twice := cc and then (v_known = nil) and then (size = 4) and then (kind in [0, 8]) and then
               (k <> rlen_r4);
      if twice and then (kind = 8) then begin
        a[j].kind := 8;
        a[j].n := nr;
        a[j].slot := temp(8);
        adr(g);
        l('	ldr	w0, [x0]~');
        l('	bfi	x0, x0, #32, #32~');
        temp_op('str~', 'x', 0, a[j].slot);
      end
      else if kind <> 0 then begin
        a[j].kind := kind;
        a[j].n := nr;
        a[j].slot := temp(size);
        adr(g);
        l('	mov	x1, x0~');
        near(0, 31, out_max + a[j].slot);
        copy_bytes(size);
      end
      else if size <= 4 then begin
        a[j].slot := temp(8);
        case size of
          1: begin
            if signed then a[j].kind := 4 else a[j].kind := 5;
            val(g, rlen_byte);
            widen(rlen_byte, 0, signed);
            keep(rlen_long, a[j].slot);
          end;
          2: begin
            if signed then a[j].kind := 2 else a[j].kind := 3;
            val(g, rlen_word);
            widen(rlen_word, 0, signed);
            keep(rlen_long, a[j].slot);
          end;
          4:
            if k = rlen_r4 then begin
              a[j].kind := 6;
              val(g, rlen_r4);
              keep(rlen_r4, a[j].slot);
            end
            else begin
              a[j].kind := 1;
              if k = rlen_agg then begin
                adr(g);
                l('	ldr	w0, [x0]~');
              end
              else
                val(g, rlen_long);
              if twice then begin
                l('	bfi	x0, x0, #32, #32~');
                temp_op('str~', 'x', 0, a[j].slot);
              end
              else
                keep(rlen_long, a[j].slot);
            end;
          otherwise
            nope('an argument of size~', size);
        end;
      end
      else if (size = 8) and then (k = rlen_r8) then begin
        a[j].kind := 7;
        a[j].slot := temp(8);
        val(g, rlen_r8);
        keep(rlen_r8, a[j].slot);
      end
      else begin
        if k <> rlen_agg then
          nope('a scalar argument of size~', size);
        a[j].kind := 8;
        a[j].slot := temp(size);
        adr(g);
        l('	mov	x1, x0~');
        near(0, 31, out_max + a[j].slot);
        copy_bytes(size);
      end;
    end;
  end;
  if first = 1 then begin
    a[1].kind := 1;
    a[1].size := 4;
    a[1].slot := temp(8);
    near(0, 31, out_max + hidden);
    keep(rlen_addr, a[1].slot);
  end;

  { Which way the arguments go (4.3). }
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
  to_block := heading <> 1;
  to_regs := heading <> 2;
  if here then begin
    to_block := takes_block(callee);
    to_regs := not to_block;
  end;

  target := 0;
  if variable then begin
    target := temp(8);
    if callee^.kind in [procedure_blk, function_blk, entry_blk] then
      nope('a call of a routine parameter~', 0)
    else
      adr(callee);
    keep(rlen_addr, target);
  end;
  if to_block then begin
    size := 0;
    for i := 1 to count do
      case a[i].kind of
        2, 3, 4, 5: size := size + 2;
        1, 6: size := size + 4;
        7: size := size + 8;
        otherwise size := size + up(a[i].size, 2);
      end;
    blk := temp(size);
    pos := 0;
    for i := 1 to count do begin
      near(0, 31, out_max + blk + pos);
      case a[i].kind of
        2, 3: begin
          temp_op('ldr~', 'x', 1, a[i].slot);
          l('	strh	w1, [x0]~');
          pos := pos + 2;
        end;
        4, 5: begin
          temp_op('ldr~', 'x', 1, a[i].slot);
          l('	strb	w1, [x0]~');
          pos := pos + 2;
        end;
        1: begin
          temp_op('ldr~', 'x', 1, a[i].slot);
          l('	str	w1, [x0]~');
          pos := pos + 4;
        end;
        6: begin
          temp_op('ldr~', 'w', 1, a[i].slot);
          l('	str	w1, [x0]~');
          pos := pos + 4;
        end;
        7: begin
          temp_op('ldr~', 'x', 1, a[i].slot);
          l('	str	x1, [x0]~');
          pos := pos + 8;
        end;
        otherwise begin
          near(1, 31, out_max + a[i].slot);
          copy_bytes(a[i].size);
          pos := pos + up(a[i].size, 2);
        end;
      end;
    end;
  end;
  r.x := 0;
  r.v := 0;
  r.stack := 0;
  if to_regs then
    for i := 1 to count do
      pass(a[i], r)
  else if first = 1 then
    pass(a[1], r);
  if r.stack > out_now then
    out_now := r.stack;
  if to_block then begin
    near(9, 31, out_max + blk);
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
    temp_op('ldr~', 'x', 17, target);
    imm(11, 16#3C3FF040);
    l('	blr	x11~');
  end
  else begin
    call_cell(callee^.xp[74], flags, sig, count);
    l('	ldr	w17, [x16]~');
    l('	blr	x17~');
  end;

  if first = 1 then begin
    near(0, 31, out_max + hidden);
    if p^.tr_rlen = rlen_r8 then
      l('	ldr	d0, [x0]~');
  end
  else if (p^.tr_rlen <> rlen_null) and then (p^.tr_rlen <> rlen_r4) then
    l('	mov	w0, w0~');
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
  k, op: integer;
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
  val(src, k);
  if negate then l('	neg	w0, w0~');
  if invert then l('	mvn	w0, w0~');
  slot := temp(8);
  keep(k, slot);
  adr(dst);
  back(k, 1, slot);
  counter(k, op);
end;

procedure assign(t: np); options(val_param); internal;
var
  k: integer;
  slot, w: integer32;
  dst, src: np;
  signed: boolean;
begin
  if counted(t) then
    return;
  k := t^.xw[26];
  dst := t^.xp[16];
  src := t^.xp[17];
  signed := t^.xb[29].b14;
  slot := temp(8);
  case t^.asg_op of
    scalar_aop, fp_aop: begin
      val(src, k);
      keep(k, slot);
      adr(dst);
      l('	mov	x1, x0~');
      back(k, 0, slot);
      st(k, 0, 1);
    end;
    agg_aop: begin
      if t^.asg_w56 <> 0 then
        nope('an aggregate filled up by~', t^.asg_w56);
      adr(src);
      keep(rlen_addr, slot);
      adr(dst);
      back(rlen_addr, 1, slot);
      copy_bytes(t^.xl[12]);
    end;
    add_to_aop, sub_from_aop, and_to_aop, or_to_aop, eor_to_aop, mul_to_aop, lshft_to_aop,
        rshft_to_aop, f_add_to_aop, f_sub_from_aop, f_mul_to_aop, f_div_by_aop, set_and_to_aop,
        set_or_to_aop, set_diff_from_aop, div_by_aop: begin
      adr(dst);
      keep(rlen_addr, slot);
      if t^.asg_op in [lshft_to_aop, rshft_to_aop, div_by_aop] then begin
        val(src, t^.asg_w56);
        widen(t^.asg_w56, 0, signed);
      end
      else
        val(src, k);
      if k = rlen_r4 then
        l('	fmov	s1, s0~')
      else if k = rlen_r8 then
        l('	fmov	d1, d0~')
      else
        l('	mov	w1, w0~');
      back(rlen_addr, 0, slot);
      ld(k, 0, 0);
      case t^.asg_op of
        add_to_aop: arith('add~', k);
        sub_from_aop: arith('sub~', k);
        and_to_aop, set_and_to_aop: arith('and~', k);
        or_to_aop, set_or_to_aop: arith('orr~', k);
        eor_to_aop: arith('eor~', k);
        set_diff_from_aop: arith('bic~', k);
        mul_to_aop: arith('mul~', k);
        lshft_to_aop: arith('lsl~', k);
        rshft_to_aop: begin
          widen(k, 0, signed);
          if signed then arith('asr~', k) else arith('lsr~', k);
        end;
        div_by_aop: begin
          widen(k, 0, signed);
          divide(signed, false, is_int(src) and then (src^.int_value <> 0));
        end;
        f_add_to_aop: arith('fadd~', k);
        f_sub_from_aop: arith('fsub~', k);
        f_mul_to_aop: arith('fmul~', k);
        f_div_by_aop: arith('fdiv~', k);
      end;
      temp_op('ldr~', 'x', 1, slot);
      st(k, 0, 1);
    end;
    pack_aop, field_aop: begin
      val(src, k);
      keep(rlen_long, slot);
      adr(dst);
      l('	mov	x2, x0~');
      back(rlen_long, 1, slot);
      ld(k, 0, 2);
      w := 8 * size_of_class(k) - t^.asg_w54 - t^.asg_w56;
      s('	bfi	w0, w1, #~'); n(w); s(', #~'); n(t^.asg_w56); eol;
      st(k, 0, 2);
    end;
    otherwise
      nope('the assignment~', ord(t^.asg_op));
  end;
end;

procedure statement(t: np); options(val_param); internal;
var
  i: integer;
  p: np;
  when_true: boolean;
begin
  temp_now := 0;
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
          val(p, p^.tr_rlen);
      end;
    assign_node:
      assign(t);
    branch_node: begin
      s('	b	~'); node_label(t^.xp[12]); eol;
    end;
    cbranch_node: begin
      p := t^.xp[14];
      when_true := t^.xb[30].b15;
      if is_compare(p) then begin
        compare(p);
        s('	b.~');
        cond(p^.tr_w28, p^.tr_op = f_compare_top, not when_true);
      end
      else begin
        val(p, rlen_byte);
        l('	tst	w0, #0xff~');
        if when_true then s('	b.ne~') else s('	b.eq~');
      end;
      { The branch over a jump: a conditional one reaches 1 MB only. }
      c(chr(9)); node_label(t^.xp[12]); eol;
    end;
    return_node: begin
      if t^.xp[12] <> nil then begin
        ret_class := t^.xw[26];
        val(t^.xp[12], ret_class);
      end;
      s('	b	.Lend.~'); n(rtn_no); eol;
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
  i, k, w, x, v: integer;
  spill, copy, at: integer32;
  aggregates: boolean;
begin
  d := addr(disp);
  aggregates := false;
  for i := 1 to count do
    if a[i].kind >= 8 then
      aggregates := true;
  if aggregates then begin
    { Copying takes registers: all are put away first. }
    spill := temp(128);
    copy := temp(16);
    for i := 0 to 7 do begin
      temp_op('str~', 'x', i, spill + 8 * i);
      temp_op('str~', 'd', i, spill + 64 + 8 * i);
    end;
  end;
  x := 0;
  v := 0;
  at := 16;
  for i := 1 to count do
    if a[i].kind = 8 then begin
      w := words(a[i].size);
      if x + w > 8 then
        x := 8;
      for k := 0 to w - 1 do begin
        if x < 8 then begin
          temp_op('ldr~', 'x', 11, spill + 8 * x);
          x := x + 1;
        end
        else begin
          near(17, 29, at);
          l('	ldr	x11, [x17]~');
          at := at + 8;
        end;
        if a[i].size <= 16 then
          temp_op('str~', 'x', 11, copy + 8 * k);
      end;
      if a[i].size <= 16 then
        near(1, 31, out_max + copy)
      else
        l('	mov	w1, w11~');
      frame_addr(0, d^[i]);
      copy_bytes(a[i].size);
    end
    else if a[i].kind > 8 then begin
      frame_addr(0, d^[i]);
      if v + a[i].n > 8 then begin
        v := 8;
        near(1, 29, at);
        copy_bytes(a[i].size);
        at := at + up(a[i].size, 8);
      end
      else
        for k := 0 to a[i].n - 1 do begin
          if a[i].kind = 9 then begin
            temp_op('ldr~', 'w', 11, spill + 68 + 8 * v);
            s('	str	w11, [x0, #~'); n(4 * k); l(']~');
          end
          else begin
            temp_op('ldr~', 'x', 11, spill + 64 + 8 * v);
            s('	str	x11, [x0, #~'); n(8 * k); l(']~');
          end;
          v := v + 1;
        end;
    end
    else begin
      frame_addr(12, d^[i]);
      if (a[i].kind = 6) or else (a[i].kind = 7) then begin
        if v < 8 then begin
          if aggregates then begin
            near(17, 31, out_max + spill + 64 + 8 * v);
            l('	ldr	d16, [x17]~');
          end
          else begin
            s('	fmov	d16, d~'); n(v); eol;
          end;
          v := v + 1;
        end
        else begin
          if a[i].kind = 6 then near(17, 29, at + 4) else near(17, 29, at);
          if a[i].kind = 6 then l('	ldr	s16, [x17]~') else l('	ldr	d16, [x17]~');
          at := at + 8;
        end;
        if a[i].kind = 6 then l('	str	s16, [x12]~') else l('	str	d16, [x12]~');
      end
      else begin
        if x < 8 then begin
          if aggregates then
            temp_op('ldr~', 'x', 11, spill + 8 * x)
          else begin
            s('	mov	x11, x~'); n(x); eol;
          end;
          x := x + 1;
        end
        else begin
          near(17, 29, at);
          l('	ldr	x11, [x17]~');
          at := at + 8;
        end;
        case a[i].kind of
          1: l('	str	w11, [x12]~');
          2, 3: l('	strh	w11, [x12]~');
          otherwise l('	strb	w11, [x12]~');
        end;
      end;
    end;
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
