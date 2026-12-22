{ prtobj - PRTOBJ, an IL node printed into a PRTSUB line: identifiers by
  name, constants by value (integers, logicals, characters, strings,
  reals, complexes), types, variables, temporaries, address constants
  and the registers; with `full' the node's kind follows in parentheses.
  Listings, diagnostics and the dumps use it.

  Image addresses (DOMAIN C 6.9; the unit is the same in both binaries):
    cc.m68k   cc.a88k
    0x0AF478  0x0B0E58  prt_logical
    0x0AF514  0x0B0EF4  add_kind_if_full
    0x0AF55A  0x0B0F3A  prtobj_$prtobj_full
    0x0B08B0  0x0B2290  prtobj
    A5 0x2C33B0 (cc.m68k), 0x443420 (cc.a88k): runbackend's data (the
    unit has none of its own; the global routines load A5 and use
    nothing there).

  prt_logical and add_kind_if_full are nested in prtobj_$prtobj_full and
  take its frame from their dynamic link (docs/rev889-patterns.md 25):
  its s (8) and full (16).

  The nodes are read by offset (il.ins.pas's xp, xl, xw, xc); the kinds
  are numbers.

  Not known from the original: every name but the routines'; the kinds'
  names.
}
module prtobj;

%include 'lang/lang/source/globals.ins.pas';
%include 'lang/lang/source/prtobj.ins.pas';
%include 'lang/lang/source/prtsub.ins.pas';
%include 'us/us/ins/cvfp.ins.pas';

type
  { The kind's name add_kind_if_full prints, up to its `)'. }
  prtobj_kind_t = array [1..32] of char;

  prtobj_real_ptr_t = ^real;

{ prtobj_$prtobj_full - obj to the end of s.

  0x0AF55A, 0xFA4 bytes.  nil: '<NIL>'.  With -TREE ADDR (cargs_$options
  .addr, `btst #3,0x2C3665') and a node not of kind 76, its address in
  hexadecimal (prthex, 8) and ':'.  nil again: '<NULL>' (the test
  repeated).  The kinds up to 76 (`cmpi.w #76; bls') and 91, 94, 102,
  103, 104 (a set of 0..111 at 0x0B0700, tested with `btst' for the
  kinds 77..111): 75 'BAD CHAR: ', the character in quotes when
  printable and its code in '<' '>'; the others their name (+16 the
  length, +18 the characters) and '(id)'.  Else a `case' on the kind
  (a table of 162 entries from 73, 0x0AF6B0; kind 73 is in it though
  the test before takes it); the kinds not in it '<KIND ' n '>'.  Each
  path that names its kind ends with add_kind_if_full of the name (one
  `bsr', 0x0B0492); the others end at the epilogue.  The by-address
  arguments of lib_$cv_dfp_out and lib_$cv_sfp_out are pushed as three
  longwords, 20 bytes popped as 18 (docs/rev889-patterns.md 11).

  Not known from the original:
  - the form of the kind tests before the `case' (a set test is
    written; the image's constant holds only 91..104's bits); the
    or-ed compares of kinds 145..147 and 138/143 (written as
    equalities); the quote character kept in a frame byte (-42) for
    kind 92;
  - how a single (kinds 90's halves, integer32 fields in il.ins.pas)
    was passed to lib_$cv_sfp_out: a pointer transfer here. }

procedure prtobj_$prtobj_full(
    in out s: univ prtobj_$line_t;
    obj: univ_ptr;
    full: boolean);
var
  p: il_$node_ptr_t;
  kind: il_$kind_t;
  c: char;
  w: integer;
  len: integer;
  d: integer32;
  quote: char;
  buf: array [1..24] of char;
  t: il_$node_ptr_t;

  { prt_logical - '.TRUE.' or '.FALSE.' as v is not 0; with full its
    value in '<' '>' as well.

    0x0AF478, 0x8C bytes: v (8) in D2, full (the parent's (16,A2)) in
    D3; prtcats '.FALSE.' (7) or '.TRUE.' (6); with full ' <', prtint
    (v, 10), '>'. }

  procedure prt_logical(
      v: integer32); options(val_param);
  begin
    if v = 0 then
      prtcats(s, '.FALSE.', 7)
    else
      prtcats(s, '.TRUE.', 6);
    if full then begin
      prtcats(s, ' <', 2);
      prtint(s, v, 10, false);
      prtcatc(s, '>');
    end;
  end;

  { add_kind_if_full - with full, kind up to and with its ')'.

    0x0AF514, 0x46 bytes: i from 2 (`moveq #2'; the test at the loop's
    end first) until kind[i] = ')' (`cmpi.b #41'), prtcats(s, kind,
    i). }

  procedure add_kind_if_full(
      in kind_name: univ prtobj_kind_t);
  var
    i: integer32;
  begin
    if full then begin
      i := 2;
      while kind_name[i] <> ')' do
        i := i + 1;
      prtcats(s, kind_name, i);
    end;
  end;

begin
  if obj = nil then begin
    prtcats(s, '<NIL>', 5);
    return;
  end;
  if cargs_$options.addr and then (il_$node_ptr_t(obj)^.kind <> id_ob) then begin
    prthex(s, integer32(obj), 8);
    prtcatc(s, ':');
  end;
  if obj <> nil then begin
    kind := il_$node_ptr_t(obj)^.kind;
    if (kind <= id_ob) or else (kind in [varying_ob, nil_ob,
                                    const_cob..signed_cob]) then begin
      if kind <> badchar_ob then begin
        prtcats(s, il_$node_ptr_t(obj)^.idnt_name, il_$node_ptr_t(obj)^.idnt_len);
        add_kind_if_full('(id)');
      end
      else begin
        prtcats(s, 'BAD CHAR: ', 10);
        c := il_$node_ptr_t(obj)^.xc[18];
        if (c >= ' ') and then (c <= '~') then begin
          prtcatc(s, '''');
          prtcatc(s, c);
          prtcats(s, ''' ', 2);
        end;
        prtcatc(s, '<');
        prtint(s, ord(c), 10, false);
        prtcatc(s, '>');
      end;
      return;
    end;
    case kind of
      linteger_ob: begin
        prtint(s, il_$node_ptr_t(obj)^.xl[2], 10, false);
        add_kind_if_full('(long)');
      end;
      ulinteger_ob: begin
        prtint(s, il_$node_ptr_t(obj)^.xl[2], 10, false);
        add_kind_if_full('(uns long)');
      end;
      sinteger_ob: begin
        prtint(s, il_$node_ptr_t(obj)^.xl[2], 10, false);
        add_kind_if_full('(short)');
      end;
      usinteger_ob: begin
        prtint(s, il_$node_ptr_t(obj)^.xl[2], 10, false);
        add_kind_if_full('(uns short)');
      end;
      integer_ob: begin
        prtint(s, il_$node_ptr_t(obj)^.xl[2], 10, false);
        add_kind_if_full('(integer)');
      end;
      uinteger_ob: begin
        prtint(s, il_$node_ptr_t(obj)^.xl[2], 10, false);
        add_kind_if_full('(uns integer)');
      end;
      binteger_ob: begin
        prtint(s, il_$node_ptr_t(obj)^.xl[2], 10, false);
        add_kind_if_full('(byte)');
      end;
      ubinteger_ob: begin
        prtint(s, il_$node_ptr_t(obj)^.xl[2], 10, false);
        add_kind_if_full('(uns byte)');
      end;
      blogical_ob: begin
        prt_logical(il_$node_ptr_t(obj)^.xl[2]);
        add_kind_if_full('(byte logical)');
      end;
      slogical_ob: begin
        prt_logical(il_$node_ptr_t(obj)^.xl[2]);
        add_kind_if_full('(word logical)');
      end;
      llogical_ob: begin
        prt_logical(il_$node_ptr_t(obj)^.xl[2]);
        add_kind_if_full('(long logical)');
      end;
      char_ob: begin
        w := il_$node_ptr_t(obj)^.xw[5];
        if (w < 32) or else (w > 126) then begin
          prtcats(s, 'CHAR <', 6);
          prtint(s, w, 6, false);
          prtcatc(s, '>');
        end
        else begin
          prtcatc(s, '''');
          prtcatc(s, chr(w));
          prtcatc(s, '''');
        end;
        add_kind_if_full('(char)');
      end;
      char_string_ob: begin
        quote := '"';
        len := il_$node_ptr_t(obj)^.str_len;
        if il_$node_ptr_t(obj)^.str_chars[len] = chr(0) then
          len := len - 1;
        prtcatc(s, quote);
        prtcats(s, il_$node_ptr_t(obj)^.str_chars, len);
        prtcatc(s, quote);
      end;
      real_ob: begin
        lib_$cv_dfp_out(buf, il_$node_ptr_t(obj)^.real_value, 2, 14, 7, 4, 1, false);
        prtcats(s, buf, 14);
        add_kind_if_full('(real)');
      end;
      dpreal_ob: begin
        lib_$cv_dfp_out(buf, il_$node_ptr_t(obj)^.real_value, 2, 23, 16, 4, 1, false);
        prtcats(s, buf, 23);
        add_kind_if_full('(dp real)');
      end;
      complex_ob: begin
        prtcatc(s, '(');
        lib_$cv_sfp_out(buf, prtobj_real_ptr_t(addr(il_$node_ptr_t(obj)^.pair_a))^,
                        2, 14, 7, 4, 1, false);
        prtcats(s, buf, 14);
        prtcatc(s, ',');
        lib_$cv_sfp_out(buf, prtobj_real_ptr_t(addr(il_$node_ptr_t(obj)^.pair_b))^,
                        2, 14, 7, 4, 1, false);
        prtcats(s, buf, 14);
        prtcatc(s, ')');
        add_kind_if_full('(complex)');
      end;
      dpcomplex_ob: begin
        prtcatc(s, '(');
        lib_$cv_dfp_out(buf, il_$node_ptr_t(obj)^.dcx_re, 2, 23, 16, 4, 1, false);
        prtcats(s, buf, 14);
        prtcatc(s, ',');
        lib_$cv_dfp_out(buf, il_$node_ptr_t(obj)^.dcx_im, 2, 23, 16, 4, 1, false);
        prtcats(s, buf, 14);
        prtcatc(s, ')');
        add_kind_if_full('(dp complex)');
      end;
      inline_constant:
        prtobj(s, il_$node_ptr_t(obj)^.xp[2]^.xp[10]);
      namelist_constant_ob:
        prtcats(s, '<namelist descriptor>', 21);
      set_con_ob:
        prtcats(s, '<set constant>', 14);
      fortran_symbol: begin
        prtcats(s, il_$node_ptr_t(obj)^.xc[72], il_$node_ptr_t(obj)^.xw[35]);
        add_kind_if_full('(fsym)');
      end;
      common_block_name: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[1]);
        add_kind_if_full('(common)');
      end;
      const_name: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[1]);
        add_kind_if_full('(const name)');
      end;
      type_name: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[1]);
        add_kind_if_full('(type name)');
      end;
      label_name: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[1]);
        add_kind_if_full('(label)');
      end;
      var_name:
        if il_$node_ptr_t(obj)^.xp[1] <> nil then begin
          prtobj(s, il_$node_ptr_t(obj)^.xp[1]);
          add_kind_if_full('(varn)');
        end
        else begin
          prtcats(s, '<anonymous variable #', 21);
          prtint(s, il_$node_ptr_t(obj)^.xw[37], 6, false);
          prtcats(s, ', size= ', 8);
          prtint(s, il_$node_ptr_t(obj)^.xl[9], 6, false);
          prtcats(s, ' bits>', 6);
        end;
      field_name: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[2]);
        add_kind_if_full('(pfield)');
      end;
      pfield_name: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[2]);
        add_kind_if_full('(field)');
      end;
      procedure_blk: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[74]);
        add_kind_if_full('(proc)');
      end;
      function_blk: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[74]);
        add_kind_if_full('(func)');
      end;
      inner_blk: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[74]);
        add_kind_if_full('(inner_blk)');
      end;
      module_blk: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[74]);
        add_kind_if_full('(module)');
      end;
      program_blk: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[74]);
        add_kind_if_full('(program)');
      end;
      entry_blk: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[74]);
        add_kind_if_full('(fortran alternate entry)');
      end;
      blockdata_blk: begin
        prtobj(s, il_$node_ptr_t(obj)^.xp[74]);
        add_kind_if_full('(blkdata)');
      end;
      dindex_node, ptr_node, disp_node: begin
        w := ord(il_$node_ptr_t(obj)^.xp[6]^.kind);
        if w in [138, 146, 147] then
          prtcatc(s, '~');
        if il_$node_ptr_t(obj)^.xp[7] <> nil then begin
          p := il_$node_ptr_t(obj)^.xp[7];
          w := ord(p^.kind);
          if w in [122, 173, 174] then
            prtcats(s, '<*>', 3)
          else if w >= 76 then
            prtobj(s, p);
        end;
      end;
      cs_node: begin
        t := il_$node_ptr_t(obj)^.xp[5];
        prtcatc(s, '~');
        prtobj(s, t);
        add_kind_if_full('(cs_node)');
      end;
      def_const_ob: begin
        prtcatc(s, '=');
        prtint(s, il_$node_ptr_t(obj)^.xl[4], 10, false);
        add_kind_if_full('(def_const)');
      end;
      alloc_temp: begin
        prtcatc(s, 'T');
        prtcatc(s, '$');
        prtint(s, il_$node_ptr_t(obj)^.xl[1], 5, true);
        add_kind_if_full('(alloc_temp)');
      end;
      gen_tree_node, cmp_tree_node:
        if (il_$node_ptr_t(obj)^.tr_op = func_call_top)
            and then (il_$node_ptr_t(obj)^.tr_rlen = rlen_cs) then
          prtobj(s, il_$node_ptr_t(obj)^.xp[11])
        else begin
          prtcatc(s, 'T');
          prtcatc(s, '$');
          p := il_$node_ptr_t(obj)^.xp[10];
          if p^.kind = alloc_temp then
            prtint(s, p^.xl[1], 5, true)
          else
            prtint(s, integer32(p), 6, true);
        end;
      label_node: begin
        prtcatc(s, chr(rshft(ord(il_$node_ptr_t(obj)^.xc[72]), 1) & 31 + ord('A')));
        prtcatc(s, '$');
        prtint(s, il_$node_ptr_t(obj)^.xu[24], 4, true);
      end;
      lib_dsc: begin
        prtcats(s, il_$node_ptr_t(obj)^.xc[12 + 2 * il_$node_ptr_t(obj)^.lib_nparms],
                il_$node_ptr_t(obj)^.lib_name_len);
        add_kind_if_full('(lib_dsc)');
      end;
      at_lib_dsc: begin
        prtcats(s, il_$node_ptr_t(obj)^.xc[50], ord(il_$node_ptr_t(obj)^.xc[49]));
        add_kind_if_full('(at_lib_dsc)');
      end;
      addr_con: begin
        prtcats(s, '->', 2);
        d := il_$node_ptr_t(obj)^.xl[3];
        if il_$node_ptr_t(obj)^.xc[20] = chr(0) then
          prtcats(s, '/XSB/', 5)
        else if il_$node_ptr_t(obj)^.xc[20] = chr(1) then begin
          d := d + il_$node_ptr_t(obj)^.xp[2]^.xl[5];
          prtcats(s, '/DB/', 4);
        end
        else
          prtobj(s, il_$node_ptr_t(obj)^.xp[2]);
        if d <> 0 then begin
          if d > 0 then
            prtcatc(s, '+');
          prtint(s, d, 10, false);
        end;
        add_kind_if_full('(addr_con)');
      end;
      reloc_absolute_addr_con: begin
        prtcats(s, '->', 2);
        prtobj(s, il_$node_ptr_t(obj)^.xp[3]);
        d := il_$node_ptr_t(obj)^.xl[4];
        if d <> 0 then begin
          if d > 0 then
            prtcatc(s, '+');
          prtint(s, d, 10, false);
        end;
        add_kind_if_full('(reloc_abs_addr_con)');
      end;
      cs_temp: begin
        prtcats(s, 'CS$', 3);
        prtint(s, integer32(obj), 6, true);
        add_kind_if_full('(cs_temp)');
      end;
      void_type:
        prtcats(s, '<void>', 6);
      integer_type: begin
        prtcatc(s, '<');
        if not il_$node_ptr_t(obj)^.xb[3].b15 then
          prtcats(s, 'unsigned ', 9);
        if il_$node_ptr_t(obj)^.xu[2] = 1 then
          prtcats(s, 'char', 4)
        else if il_$node_ptr_t(obj)^.xu[2] = 2 then
          prtcats(s, 'short int', 9)
        else if il_$node_ptr_t(obj)^.xu[2] = 4 then
          prtcats(s, 'long int', 8)
        else if il_$node_ptr_t(obj)^.xu[2] = 5 then
          prtcats(s, 'address', 7)
        else begin
          prtcats(s, 'rlen=', 5);
          prtint(s, il_$node_ptr_t(obj)^.xu[2], 10, false);
        end;
        prtcatc(s, '>');
      end;
      real_type:
        if il_$node_ptr_t(obj)^.xu[2] = 6 then
          prtcats(s, '<float>', 7)
        else
          prtcats(s, '<double>', 8);
      enum_type: begin
        p := il_$node_ptr_t(obj)^.xp[5];
        if p^.xu[2] = 4 then
          prtcats(s, '<enum>', 6)
        else if p^.xu[2] = 2 then
          prtcats(s, '<short enum>', 12)
        else if p^.xw[2] = 1 then
          prtcats(s, '<char enum>', 11);
      end;
      ptr_type: begin
        prtcats(s, '<pointer to ', 12);
        prtobj_$prtobj_full(s, il_$node_ptr_t(obj)^.xp[1], full);
        prtcatc(s, '>');
      end;
      char_array_type, array_type: begin
        prtcats(s, '<array of ', 10);
        prtobj_$prtobj_full(s, il_$node_ptr_t(obj)^.xp[1], full);
        prtcatc(s, '>');
      end;
      record_type:
        prtcats(s, '<record/struct type>', 20);
      cc_func_returning_type: begin
        prtcats(s, '<function returning ', 20);
        prtobj_$prtobj_full(s, il_$node_ptr_t(obj)^.xp[2], full);
        prtcatc(s, '>');
      end;
      error_ob:
        prtcats(s, 'erroneous entity', 16);
      db_register:
        prtcats(s, '<DB_REGISTER>', 13);
      exception_register:
        prtcats(s, '<EXCEPTION_REGISTER>', 20);
      sb_register:
        prtcats(s, '<SF/SB_REGISTER>', 16);
      display_register:
        prtcats(s, '<SL/DISPLAY_REGISTER>', 21);
      ap_register:
        prtcats(s, '<AP(ARGUMENT)_REGISTER>', 23);
      procedure_section, data_section: begin
        prtcatc(s, '|');
        prtobj(s, il_$node_ptr_t(obj)^.xp[2]);
        prtcatc(s, '|');
      end;
      transfer_vector: begin
        prtcats(s, '<transfer vector> ', 18);
        prtobj(s, il_$node_ptr_t(obj)^.xp[2]);
      end;
      external_ref: begin
        prtcats(s, '<external reference> ', 21);
        prtobj(s, il_$node_ptr_t(obj)^.xp[2]);
      end;
      argument_block_location_ob: begin
        prtcats(s, '<ARGUMENT_BLOCK_LOCATION>+', 26);
        prtint(s, il_$node_ptr_t(obj)^.xl[1], 10, false);
      end;
      physical_register_ob: begin
        case il_$node_ptr_t(obj)^.xw[2] of
          0: prtcatc(s, '.');
          1: prtcats(s, '.FS', 3);
          2: prtcats(s, '.FD', 3);
          3: prtcats(s, '.FQ', 3);
          4: prtcats(s, 'ArgBlock', 8);
          otherwise begin
            prtcats(s, 'ord(loc)=', 9);
            prtint(s, il_$node_ptr_t(obj)^.xw[2], 10, false);
            prtcats(s, ',reg=', 5);
          end;
        end;
        prtint(s, il_$node_ptr_t(obj)^.xu[3], 10, false);
        if full then
          add_kind_if_full('(PHYSICAL_REGISTER)');
      end;
      otherwise begin
        prtcats(s, '<KIND ', 6);
        prtint(s, ord(kind), 10, false);
        prtcatc(s, '>');
      end;
    end;
  end
  else
    prtcats(s, '<NULL>', 6);
end;

{ prtobj - prtobj_$prtobj_full(s, obj, false).

  0x0B08B0, 0x2C bytes (`clr.w -(SP)' for full). }

procedure prtobj;
begin
  prtobj_$prtobj_full(s, obj, false);
end;
