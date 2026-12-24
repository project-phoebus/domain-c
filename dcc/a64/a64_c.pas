{ a64_c - what a64_gen has to ask the C front end: the trees do not say
  whether a routine's heading ends in an ellipsis, nor what a structure
  has in it.  Another front end brings its own unit with these names. }
module a64_c;

%include 'lang/lang/source/globals.ins.pas';
%include 'lang/c_compiler/source/c_objtype.ins.pas';

define a64_$heading, a64_$param_type, a64_$structure, a64_$target;

{ a64_$heading - what is known of routine block b's arguments: 0 nothing
  (no heading, or one without a list), 1 all of them, 2 an ellipsis
  ends them. }

function a64_$heading(
    b: il_$node_ptr_t): integer; options(val_param);
var
  p: c_parlist_ptr_t;
begin
  a64_$heading := 0;
  p := c_blk_ptr_t(b)^.params;
  if p <> nil then begin
    a64_$heading := 1;
    if (p^.count > 0) and then (p^.types[p^.count]^.kind = label_ob) then
      a64_$heading := 2;
  end;
end;

{ a64_$param_type - the type of parameter i in the heading of b, or nil. }

function a64_$param_type(
    b: il_$node_ptr_t;
    i: integer): il_$node_ptr_t; options(val_param);
var
  p: c_parlist_ptr_t;
begin
  a64_$param_type := nil;
  p := c_blk_ptr_t(b)^.params;
  if (p <> nil) and then (i <= p^.count) and then (p^.types[i]^.kind <> label_ob) then
    a64_$param_type := il_$node_ptr_t(p^.types[i]);
end;

{ bare - t without the names given to it. }

function bare(
    t: c_type_ptr_t): c_type_ptr_t; options(val_param); internal;
begin
  while t^.kind in [type_name, param_name] do
    if t^.kind = type_name then
      t := c_sym_ptr_t(t)^.td_type
    else
      t := t^.wrap_type;
  bare := t;
end;

{ members - the longest run of real numbers of one length that t is: n of
  them, len bytes each; false when there is anything else in it.  A
  union's members lie on each other. }

function members(
    t: c_type_ptr_t;
    var len: integer32;
    out n: integer32): boolean; options(val_param); internal;
var
  f: c_field_ptr_t;
  l, k: integer32;
begin
  members := false;
  n := 0;
  t := bare(t);
  case t^.kind of
    real_type: begin
      if t^.len = ord(rlen_r4) then l := 4 else l := 8;
      if (len <> 0) and then (len <> l) then
        return;
      len := l;
      n := 1;
    end;
    array_type, char_array_type: begin
      if not members(t^.arr_elem, len, k) or else (t^.arr_elsize = 0) then
        return;
      n := k * (t^.arr_size div t^.arr_elsize);
    end;
    record_type: begin
      f := t^.su_fields;
      if f = nil then
        return;
      while f <> nil do begin
        if (f^.kind <> field_name) or else not members(f^.ftype, len, k) then
          return;
        k := k + f^.offset div len;
        if k > n then
          n := k;
        f := f^.next;
      end;
    end;
    otherwise
      return;
  end;
  members := true;
end;

{ a64_$structure - how an argument of type t passes (the format's 2.2): 0
  it is no structure, 8 as its bytes, 9 as n singles, 10 as n doubles. }

function a64_$structure(
    t: il_$node_ptr_t;
    out n: integer): integer; options(val_param);
var
  s: c_type_ptr_t;
  len, k: integer32;
begin
  a64_$structure := 0;
  n := 0;
  if t = nil then
    return;
  s := bare(c_type_ptr_t(t));
  if s^.kind <> record_type then
    return;
  a64_$structure := 8;
  len := 0;
  if members(s, len, k) and then (k >= 1) and then (k <= 4) and then (k * len = s^.su_size) then begin
    n := k;
    if len = 4 then
      a64_$structure := 9
    else
      a64_$structure := 10;
  end;
end;

{ a64_$target - what a pointer of type t points to; nil when t is none. }

function a64_$target(
    t: il_$node_ptr_t): il_$node_ptr_t; options(val_param);
var
  s: c_type_ptr_t;
begin
  a64_$target := nil;
  if t = nil then
    return;
  s := bare(c_type_ptr_t(t));
  if s^.kind = ptr_type then
    a64_$target := il_$node_ptr_t(s^.ptr_to);
end;
