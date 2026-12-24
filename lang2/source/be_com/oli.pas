{ oli - the PRISM back end's loop optimizer (OLI): software pipelining
  of innermost single-block loops.  A loop whose block branches back to
  itself on a counter decremented by one (size_and_shape_ok,
  find_loop_instrs), whose memory references and recurrences allow it
  (analyze_dependencies), is scheduled modulo an iteration interval
  (iteration_interval, schedule: four functional units a cycle), the
  induction variables adjusted to the overlapped iterations, and the
  loop rebuilt as a prologue, a pipelined body and an epilogue
  (build_pipelined_loop).

  Translators PC6 (0x257D60 .. 0x25CECA and three leaves after it: the
  schedule, the dependence tests, the memory fans, the columns) and
  PC7 (get_induction_variable_adjustment .. oli_$end_routine: the
  induction variables' adjustments, the copies' operands, the new
  blocks, jumps, tests and birthpoints, the reductions' sums, the
  recurrences' precedence, the phase's entry).  The routines are in
  address order: callees come first, no routine calls a later one.

  The pipelined loop (build_pipelined_loop): a preheader (oli_preheader)
  takes the loop head's edges from outside and tests the trip count
  (too few, the old loop runs); the prologue (oli_prolog_bb) holds the
  first stages' copies and the initializations, the body (oli_body) the
  overlapped iterations, ended by a bhs to the body's tail
  (oli_body_tail, which jumps back); the epilogue blocks (oli_epilog,
  one by iteration) each test the counter and go to their tail
  (oli_tails), which finishes the iterations under way and goes to the
  loop's exit (bb l58).  An induction variable's segments point to an
  adjustment record (oli_ivadj_t, kind 6) while the loop is copied.

  Image addresses (DOMAIN C 6.9; cc.a88k only):
    cc.m68k   cc.a88k
    --------  0x257D60  utils_ins_$operands_instruction (utils.ins.pas)
    --------  0x257D82  zero (internal)
    --------  0x257D98  gcd (internal)
    --------  0x257DC8  is_exposed_or_produced_by_jbi (internal)
    --------  0x257E0E  fu_of (internal)
    --------  0x257E7E  new_seq_num (internal)
    --------  0x257ED8  build_sched_array (internal)
    --------  0x258030  reverse_iteration_numbers (internal)
    --------  0x258058  init_software_pipelining (internal)
    --------  0x2580BA  add_instr_end_of_prolog_inits (internal)
    --------  0x258184  get_dp_zero (internal)
    --------  0x258362  get_sp_zero (internal)
    --------  0x2584D0  get_ip_zero (internal)
    --------  0x258622  init_sched (internal)
    --------  0x2586E4  enqueue_enabled_instruction (internal)
    --------  0x25876A  dequeue_enabled_instruction (internal)
    --------  0x25878E  oli_$begin_compilation
    --------  0x2587C6  oli_$end_compilation
    --------  0x2587C8  first_innermost_loop (internal)
    --------  0x2587EA  next_inner_loop (internal)
    --------  0x25883E  assign_sequence_numbers (internal)
    --------  0x25885C  size_and_shape_ok (internal)
    --------  0x258940  mem_ref_via_non_const_induction_variable (internal)
    --------  0x258A1E  reduction_class_of (internal)
    --------  0x258C26  create_reduction_variable (internal)
    --------  0x258CC0  is_exposed_reduction (internal)
    --------  0x258D86  induction_increment_of (internal)
    --------  0x258E90  induction_initial_value_of (internal)
    --------  0x258FEC  iv_expressions_differ_by_const (internal)
    --------  0x259058  record_recurrence (internal)
    --------  0x2590BE  delay_along_data_flow_path (internal)
    --------  0x259156  data_flow_paths (internal)
    --------  0x2592A6  find_data_flow_paths (internal)
    --------  0x2592D4  simple_test (internal)
    --------  0x2593BC  gcd_test (internal)
    --------  0x259446  slope_test (internal)
    --------  0x2594F8  constant_trip_count (internal)
    --------  0x25954E  banarjees_test (internal)
    --------  0x25963C  recurrence_test (internal)
    --------  0x259736  oli_$compare_memory_references
    --------  0x259A48  analyze_memory_references (internal)
    --------  0x259A64  analyze_dependencies (internal)
    --------  0x259AFE  modified (internal)
    --------  0x259B22  parity_matches (internal)
    --------  0x259B7A  can_join (internal)
    --------  0x259BDC  is_5op_candidate (internal)
    --------  0x259F56  max_recurrence_slope (internal)
    --------  0x259FB8  iteration_interval (internal)
    --------  0x25A18A  assign_enable_counts (internal)
    --------  0x25A300  decrement_ienable_count (internal)
    --------  0x25A31E  decrement_lenable_count
    --------  0x25A35E  swap_inputs (internal)
    --------  0x25A44A  find_open_slot (internal)
    --------  0x25ACB8  schedule_instr (internal)
    --------  0x25AEDC  find_data_flow_constraints (internal)
    --------  0x25B12C  ticks_to_most_remote_consumer (internal)
    --------  0x25B3FA  schedule (internal)
    --------  0x25B6B0  excess_register_pressure (internal)
    --------  0x25BA5C  int_const_in_fp_reg (internal)
    --------  0x25BC08  operand_gets_materialized_value (internal)
    --------  0x25BDC0  exposed_at
    --------  0x25BE02  consumed_in_downstream_bb
    --------  0x25BE68  get_materialized_in_re_duction_lr (internal)
    --------  0x25C108  build_bookkeeping_structures (internal)
    --------  0x25C22A  build_fan_in_seq_instr
    --------  0x25C3F2  build_fan_out_seq_instrs
    --------  0x25C5CE  enlist_sorted (internal)
    --------  0x25C6BA  add_instruction_in_sequence (internal)
    --------  0x25C79C  five_oppify (internal)
    --------  0x25C91E  un_five_oppify (internal)
    --------  0x25C994  record_live_exposed_lr (internal)
    --------  0x25CA4E  get_live_exposed_lr (internal)
    --------  0x25CB2A  find_final_lr_in_column (internal)
    --------  0x25CB70  record_final_lr_in_column (internal)
    --------  0x25CC16  build_final_lr_in_col_list (internal)
    --------  0x25CCCC  link_lrs (internal)
    --------  0x25CECA  link_final_induction_vars (internal)
    --------  0x25CFE2  get_induction_variable_adjustment
    --------  0x25D496  copys_in_prolog (internal)
    --------  0x25D50C  get_exposed_operand (internal)
    --------  0x25D90E  precedes_in_schedule (internal)
    --------  0x25D954  get_new_lr_pair (internal)
    --------  0x25D978  find_new_intend_to_modify_operand (internal)
    --------  0x25DAB8  get_write_lr (internal)
    --------  0x25E046  fill_in_live_ranges (internal)
    --------  0x25E4EA  generate_jump (internal)
    --------  0x25E57A  generate_jumps (internal)
    --------  0x25E654  generate_control_flow_instructions (internal)
    --------  0x25ECC6  generate_ltss (internal)
    --------  0x25EDB6  generate_birthpoints (internal)
    --------  0x25F258  modify_operand (internal)
    --------  0x25F3F4  post_adds_a_loop_invariant_to (internal)
    --------  0x25F4D4  adds_unscaled_loop_invariant (internal)
    --------  0x25F5BA  find_other_addend (internal)
    --------  0x25F64A  adjust_induction_vars (internal)
    --------  0x25FB04  restore_induction_vars (internal)
    --------  0x25FE74  materialize_induction_variable_increments (internal)
    --------  0x2600DE  reduce_partial_sums (internal)
    --------  0x2603CE  add_reduction_partial_sums (internal)
    --------  0x26061E  copy_to_end_of (internal)
    --------  0x260850  build_bbs_and_fges (internal)
    --------  0x260A52  mark_buckets (internal)
    --------  0x260AC4  move_from_body_to_tail (internal)
    --------  0x260B4A  fill_in_tail (internal)
    --------  0x260C3A  adjust_final_induction_vars (internal)
    --------  0x260C3C  build_pipelined_loop (internal)
    --------  0x260CF4  find_loop_instrs (internal)
    --------  0x260DE0  recurrence_constraints_ok (internal)
    --------  0x260E6E  clear_walk_marks (internal)
    --------  0x260EE0  increase_precedence (internal)
    --------  0x260F5E  increase_recurrence_precedence (internal)
    --------  0x260F9C  decrease_precedence (internal)
    --------  0x261020  restore_precedence (internal)
    --------  0x261054  software_pipeline (internal)
    --------  0x26111E  init_depend (internal)
    --------  0x261128  overlap_loop_iterations (internal)
    --------  0x26116C  mem_refs_good_for_align_unroll (internal)
    --------  0x261170  unroll_for_alignment (internal)
    --------  0x26118E  oli_$process_routine
    --------  0x2612A0  oli_$end_routine
    A5 0x48C5C4: the module's data: oli_red_kind (+0, by opcode),
    oli_add_opc (+0x300), the bookkeeping heap (+0x340), the queue's
    nodes (+0x998), the tables by instruction number (+0xFD4 ..
    +0x1938, each [1..200]), the schedule (+0x1C58, a row of four
    functional units a cycle), the flags by number
    (+0x2BF8, +0x2CC0), the routine's and the loop's state (+0x2D9C
    .. +0x2E72).

  A module-level routine that does not load A5 is internal; nearly
  every routine of the unit is (they run on oli_$process_routine's A5).

  Fields of batch A's records read through views or casts (offsets for
  batch A to name): a block's l74 (+74, an interval head's first member)
  and l78 (+78, the next member of the interval), l70 (+70, the head);
  a segment's l24 (+24: an induction lts of iv, kind 1..4, or oli's
  reduction record, kind 5); an instruction's num (+42) oli renumbers
  1..n in the loop (assign_sequence_numbers) and indexes its tables by;
  an instruction's +28 word, the precedence height sched_utils
  computes (the queue's order).  Translator PC7's: a segment's l24 also
  oli's adjustment record (kind 6); the routine's +132 and +136 (rtn_t
  space116) the floating and the integer condition codes' live ranges
  (oli_rtn_v_t); a block's l58 (+58) the loop's exit block (the tails'
  edges go there); a final segment's l44 the joins it feeds (utils'
  ut_jbi_t records, oli_jbi_t); a segment's f2.first_in_bb (+3 bit 6)
  is set and tested as "on the block's final list" (modify_operand,
  restore_induction_vars, adjust_induction_vars: question 165); an
  instruction's h.b2_7 (+2 bit 7) marks one with an alias descriptor
  in front (find_new_intend_to_modify_operand copies 20 of its 24
  bytes), h.b2_6 (+2 bit 6) is set on the jumps generate_jump makes,
  l16 (+16) is the precedence walks' mark, h.modify (+3 bits 7..6) 2 on
  the new branches (a squash mode); a block's f.b17_5 (+17 bit 5) marks
  the pipelined body.

  Not known from the original: every local, parameter, cell and type
  name. }

module oli;

%include '/sys/ins/base.ins.pas';
%include '/sys/ins/vfmt.ins.pas';
%include 'lang2/source/lt_utils/source/bug_check.ins.pas';
%include 'lang2/source/lt_utils/source/mrh.ins.pas';
%include 'lang/lang/source/globals.ins.pas';
%include 'lang/lang/source/alias.ins.pas';
%include 'lang2/source/be_com/backend.ins.pas';
%include 'lang/lang/source/prtsub.ins.pas';
%include 'lang2/source/be_prism/target.ins.pas';
%include 'idccclx/be_prism_68k_pool/dseemgrs/apollo/dervobjs/be_com/opcodes.def/h7ecfdfe8.000/opcodes/opcode_enumeration.ins.pas';
%include 'lang2/source/be_com/iv.ins.pas';
%include 'lang2/source/be_com/utils.ins.pas';

const
  { Instruction classes that make no code of their own, and the operand
    kinds that are constants or no operand, as the image's masks group
    them.  The names are ours. }
  oli_markers = [class$entry, class$seq, class$limit, class$pmove,
      class$label, class$join_bp];      { 0x40C0A10 }
  oli_not_reg = [operand$none, operand$ip_reg_like..operand$fp_reg_pair_like,
      operand$flow_graph_edge..operand$immediate,
      operand$exception_information];   { 0x10FF7001 }

type
  { A node of the queue of enabled instructions (8 bytes, from the
    pool oli_qnodes): chained at next, by the instructions' +28 word
    (the precedence height), highest first. }
  oli_qnode_ptr_t = ^oli_qnode_t;
  oli_qnode_t = record
    next: oli_qnode_ptr_t;              { +0 }
    instr: instr_ptr_t;                 { +4 }
  end;

  { A table of longwords from the bookkeeping heap. }
  oli_longs_ptr_t = ^oli_longs_t;
  oli_longs_t = array [0..65535] of integer32;
  oli_instrs_ptr_t = ^array [0..65535] of instr_ptr_t;
  oli_bbs_ptr_t = ^array [0..65535] of bb_ptr_t;
  oli_heap_ptr_t = ^mrh_$heap_t;
  integer32_ptr_t = ^integer32;

  { A cycle's live registers (excess_register_pressure). }
  oli_live_t = record
    ip: integer32;                      { +0 }
    fp: integer32;                      { +4 }
  end;
  oli_live_ptr_t = ^array [0..65535] of oli_live_t;

  { An integer constant in a floating register (12 bytes), on
    oli_fp_consts by value. }
  oli_fpconst_ptr_t = ^oli_fpconst_t;
  oli_fpconst_t = record
    next: oli_fpconst_ptr_t;            { +0 }
    value: integer32;                   { +4 }
    lr: lr_ptr_t;                       { +8 }
  end;

  { A value to materialize in an operand (operand_gets_materialized_
    value): kind (+2) 1 a live range, 2 an operand (ptr), 3 a
    constant. }
  oli_mval_ptr_t = ^oli_mval_t;
  oli_mval_t = record
    w0: integer;                        { +0 }
    kind: integer;                      { +2 }
    case integer of                     { +4 }
      1: (ptr: univ_ptr);
      2: (value: integer32);
  end;

  { An operand adjust_induction_vars modified (32 bytes from the
    bookkeeping heap; modify_operand): on its adjustment's mods at next
    (+0), the operand (+4) and its contents before (+8); def (+20) the
    definition's other addend (the adjustment added; a reader's is
    subtracted), done (+21) once mv (+24), the value the operand's
    copies take, is made (get_induction_variable_adjustment). }
  oli_mod_ptr_t = ^oli_mod_t;
  oli_mod_t = record
    next: oli_mod_ptr_t;                { +0 }
    opnd: opnd_ptr_t;                   { +4 }
    save: opnd_t;                       { +8 }
    def: boolean;                       { +20 }
    done: boolean;                      { +21 }
    w22: integer;                       { +22 }
    mv: oli_mval_t;                     { +24 }
  end;

  { An induction variable's adjustment (48 bytes from the bookkeeping
    heap; adjust_induction_vars): one for each register live range
    final in the loop whose segment is one of iv's confirmed induction
    lts (kind 2).  kind (+0) 6, so that a segment's l24 (iv's induction
    lts, kinds 1..4, or oli's reduction, 5) tells the three apart: the
    new segments adjust_induction_vars and modify_operand make point to
    it.  On oli_ivadjs at next (+4); lts (+8) the live range's segment
    exposed at the loop's head (nil when it is not in the loop), ilts
    (+12) its final segment (the columns' order); the iteration (+16)
    whose value lr (+20) holds in the prologue; mv (+24) the
    increment, final (+32) the adjustment after the loop ((iters - 1)
    increments; the constant 0 without an exposed segment); either the
    operands modified to take the adjustment (+40, mods) or the add made
    at the loop's end (+44, incr). }
  oli_ivadj_ptr_t = ^oli_ivadj_t;
  oli_ivadj_t = record
    h: packed record                    { +0 }
      kind: [byte] 0..255;
      b1: 0..255;
      end;
    w2: integer;                        { +2 }
    next: oli_ivadj_ptr_t;              { +4 }
    lts: lts_ptr_t;                     { +8 }
    ilts: lts_ptr_t;                    { +12 }
    it: integer32;                      { +16 }
    lr: lr_ptr_t;                       { +20 }
    mv: oli_mval_t;                     { +24 }
    final: oli_mval_t;                  { +32 }
    mods: oli_mod_ptr_t;                { +40 }
    incr: instr_ptr_t;                  { +44 }
  end;

  { A live range's replacement in a column (12 bytes). }
  oli_lrmap_ptr_t = ^oli_lrmap_t;
  oli_lrmap_t = record
    next: oli_lrmap_ptr_t;              { +0 }
    lr: lr_ptr_t;                       { +4 }
    new: lr_ptr_t;                      { +8 }
  end;
  oli_lrmaps_ptr_t = ^array [0..65535] of oli_lrmap_ptr_t;

  { A final live range's copies by column (16 bytes): its operand kind
    (+12), its segment's induction or reduction kind (+14), the copies
    (+8, columns 0 .. niters). }
  oli_col_ptr_t = ^oli_col_t;
  oli_col_t = record
    next: oli_col_ptr_t;                { +0 }
    lr: lr_ptr_t;                       { +4 }
    cols: ^array [0..65535] of lr_ptr_t;    { +8 }
    kind: integer;                      { +12 }
    ikind: integer;                     { +14 }
  end;

  { A reduction (16 bytes from the bookkeeping heap): a live range
    whose segments in the loop accumulate one value; kind (+0) 5, so
    that a segment's l24 (an induction lts of iv otherwise, kinds 1..4)
    tells the two apart; cls (+2) its class's bit number (0 integer,
    1 single, 2 double); chained from oli_reductions at next. }
  oli_red_ptr_t = ^oli_red_t;
  oli_red_t = record
    h: packed record                    { +0 }
      kind: [byte] 0..255;
      b1: 0..255;
      end;
    cls: integer;                       { +2 }
    lr: lr_ptr_t;                       { +4 }
    next: oli_red_ptr_t;                { +8 }
    sums: oli_longs_ptr_t;              { +12: the partial sums, by
                                          iteration and iteration }
  end;

  { A step of a data flow path (16 bytes from the bookkeeping heap): an
    instruction (+4), the operand by which it reads the previous step's
    value (+8) and the one by which it writes the next's (+12). }
  oli_step_ptr_t = ^oli_step_t;
  oli_step_t = record
    next: oli_step_ptr_t;               { +0 }
    instr: instr_ptr_t;                 { +4 }
    in_k: integer32;                    { +8 }
    out_k: integer32;                   { +12 }
  end;

  { A data flow path (8 bytes): its steps, the first the writer;
    chained at next. }
  oli_path_ptr_t = ^oli_path_t;
  oli_path_t = record
    next: oli_path_ptr_t;               { +0 }
    steps: oli_step_ptr_t;              { +4 }
  end;

  { A recurrence (28 bytes from the bookkeeping heap): from an
    instruction (+4) to one (+8) a distance (+12) of iterations later,
    the data flow paths from the second back to the first (+16);
    chained from oli_recurrences at next. }
  oli_rec_ptr_t = ^oli_rec_t;
  oli_rec_t = record
    next: oli_rec_ptr_t;                { +0 }
    from: instr_ptr_t;                  { +4 }
    upto: instr_ptr_t;                  { +8 }
    dist: integer32;                    { +12 }
    paths: oli_path_ptr_t;              { +16 }
    raised: integer32;                  { +20: the times its later
                                          instruction's precedence was
                                          raised (increase_recurrence_
                                          precedence, at most 5) }
    violated: boolean;                  { +24: the schedule does not fit
                                          it (recurrence_constraints_ok) }
    b25: char;                          { +25 }
    w26: integer;                       { +26 }
  end;

  { An instruction's +28 as the scheduler uses it (batch A's instr_t
    l28; sched_utils' su_instr_t): the precedence height, compared
    unsigned, and its enable count (+30). }
  oli_instr_v_ptr_t = ^oli_instr_v_t;
  oli_instr_v_t = record
    space0: array [0..27] of char;
    height: 0..65535;                   { +28 }
    enable: integer;                    { +30: the count of what must be
                                          scheduled before it }
    space32: array [32..41] of char;
    unum: 0..65535;                     { +42: its number, unsigned (the
                                          sequence numbers reach 16#8000) }
  end;

  { The routine's condition codes' live ranges (batch A's rtn_t space116:
    +132 the floating, +136 the integer; fill_in_live_ranges, generate_
    control_flow_instructions). }
  oli_rtn_v_ptr_t = ^oli_rtn_v_t;
  oli_rtn_v_t = record
    space0: array [0..131] of char;
    fp_cc: lr_ptr_t;                    { +132 }
    ip_cc: lr_ptr_t;                    { +136 }
  end;

  { A join birthpoint's input as utils makes it (utils.pas ut_jbi_t),
    chained from a final segment's l44 (generate_birthpoints). }
  oli_jbi_ptr_t = ^oli_jbi_t;
  oli_jbi_t = record
    next: oli_jbi_ptr_t;                { +0 }
    next_op: oli_jbi_ptr_t;             { +4 }
    lts: lts_ptr_t;                     { +8 }
    instr: instr_ptr_t;                 { +12: the join }
  end;

  { A segment's +34 word as the scheduler uses it (batch A's lts_t
    l32's low half): the readers not yet scheduled. }
  oli_lts_v_ptr_t = ^oli_lts_v_t;
  oli_lts_v_t = record
    space0: array [0..33] of char;
    enable: integer;                    { +34 }
  end;

var
  { +0: the class of value an instruction of each opcode can reduce
    (a set as bits: 1 integer, 2 single, 4 double; 0 none): add, sub,
    mffp, mtfp integer; copys, adds, subs single; copyd, addd, subd
    double.  384 words (.rwdi). }
  oli_red_kind: array [0..383] of integer := [
    79 of 0, 1, 0, 1, 34 of 0, 1, 9 of 0, 1, 17 of 0,  { 0 .. 143 }
    2, 9 of 0, 2, 2, 5 of 0, 4, 9 of 0, 4, 4,   { 144 .. 172 }
    211 of 0];                                  { 173 .. 383 }

  { +0x300: the opcode that adds partial sums of each class (1 add, 2
    and 3 addi). }
  oli_add_opc: array [0..3] of integer := [0, 79, 137, 137];

  { +0x340: the bookkeeping heap (reductions, recurrences, ...). }
  oli_heap: mrh_$heap_t;

  { +0x358: the nodes of the cycles' lists of uncounted instructions
    (oli_sched's column 3), taken in order from 1. }
  oli_unodes: array [1..200] of oli_qnode_t;

  { +0x998: the queue's nodes, chained on oli_qfree. }
  oli_qnodes: array [0..199] of oli_qnode_t;

  { +0xFD4 .. +0x1934: by instruction number (1..200; each table's
    element k at its base + 4k). }
  oli_order: array [1..200] of integer32;      { +0xFD8: an instruction's
                                          place in oli_sched_list }
  oli_sched_list: array [1..200] of instr_ptr_t;   { +0x12F8: the
                                          scheduled instructions, by
                                          iteration (last first), cycle
                                          and unit; nil after the last }
  oli_iter: array [1..200] of integer32;       { +0x1618: the iteration
                                          (stage) an instruction is
                                          scheduled in (0 none) }
  oli_slot: array [1..200] of integer32;       { +0x1938: its cycle in
                                          the iteration interval }

  { +0x1C58: the schedule: by cycle of the interval (1..200) the
    instruction of each functional unit (fu_of: 0 integer, 1 and 2
    floating), and (3) the list of the cycle's instructions of the
    uncounted classes (an oli_qnode_ptr_t, cast). }
  oli_sched: array [1..200, 0..3] of instr_ptr_t;

  oli_5op_k: array [1..200] of integer32;  { +0x28D8: the input of a
                                          five-operand candidate its
                                          result can share (is_5op_
                                          candidate) }
  oli_paired: array [1..200] of boolean;   { +0x2BF8: a floating
                                          instruction paired with a
                                          multiply in its cycle }
  oli_5op: array [1..200] of boolean;   { +0x2CC0: a five-operand
                                          candidate }

  { +0x2D9C: the operand kind of each class of reduction (ip_reg,
    fp_reg, fp_reg_pair; .rwdi). }
  oli_red_okind: array [0..2] of integer := [1, 2, 3];

  { +0x2DA4 .. +0x2E72: the routine's and the loop's state. }
  oli_recurrences: oli_rec_ptr_t;       { +0x2DA8 (record_recurrence) }
  oli_ivadjs: oli_ivadj_ptr_t;          { +0x2DA4: the induction
                                          variables' adjustments }
  oli_fp_consts: oli_fpconst_ptr_t;     { +0x2DAC: the integer constants
                                          in floating registers }
  oli_cols: oli_col_ptr_t;              { +0x2DB0: the final live
                                          ranges' columns }
  oli_red_lts: lts_ptr_t;               { +0x2DB4: the segment
                                          is_exposed_reduction examines }
  oli_reductions: oli_red_ptr_t;        { +0x2DB8 }
  oli_dp_zero: lr_ptr_t;                { +0x2DBC: a floating pair
                                          register holding 0.0 (loadd
                                          of a literal in the prologue) }
  oli_sp_zero: lr_ptr_t;                { +0x2DC0: a floating register
                                          holding 0.0 (get_dp_zero's
                                          copy goes here too) }
  oli_ip_zero: lr_ptr_t;                { +0x2DC4: an integer register
                                          holding 0 }
  oli_mem_lr: lr_ptr_t;                 { +0x2DC8: the memory live range
                                          the prologue's fan in writes }
  oli_copies: oli_instrs_ptr_t;         { +0x2DCC: the latest copy of
                                          each loop instruction, by its
                                          number less one (800 bytes) }
  oli_exposed: oli_lrmaps_ptr_t;        { +0x2DD0: by column (two by
                                          iteration), the exposed live
                                          ranges' replacements }
  oli_epilog: oli_bbs_ptr_t;            { +0x2DD4: the epilogue blocks,
                                          by iteration less one: each
                                          tests the counter and goes to
                                          its tail or the next }
  oli_tails: oli_bbs_ptr_t;             { +0x2DD8: the tail blocks, by
                                          iteration less one }
  oli_body_tail: bb_ptr_t;              { +0x2DDC: the body's tail: the
                                          bhs goes there, it jumps back
                                          to the body (fill_in_tail
                                          moves the last cycle's
                                          instructions into it) }
  oli_body: bb_ptr_t;                   { +0x2DE0: the pipelined body }
  oli_prolog_bb: bb_ptr_t;              { +0x2DE4: the block the
                                          prologue's instructions go in }
  oli_preheader: bb_ptr_t;              { +0x2DE8: the block before the
                                          prologue that takes the loop
                                          head's edges from outside: it
                                          goes to the old loop when the
                                          trip count is too small }
  oli_prolog_last: instr_ptr_t;         { +0x2DEC: the last instruction
                                          added at the prologue's end }
  oli_branch: instr_ptr_t;              { +0x2DF0: the loop's branch
                                          back }
  oli_decr: instr_ptr_t;                { +0x2DF4: the loop counter's
                                          decrement (a sub of 1) }
  oli_counter: lr_ptr_t;                { +0x2DF8: the loop counter }
  oli_rtn: rtn_ptr_t;                   { +0x2DFC }
  oli_2e00: integer32;                  { +0x2E00: the iteration
                                          copy_to_end_of last copied
                                          (-1 at first); the reductions'
                                          partial sums' row }
  oli_nmuld: integer32;                 { +0x2E04: muld's (no fp_ccs) }
  oli_nmuls: integer32;                 { +0x2E08: muls's }
  oli_n5d: integer32;                   { +0x2E0C: the double
                                          five-operand candidates }
  oli_n5s: integer32;                   { +0x2E10: the single ones }
  oli_2e14: integer32;                  { +0x2E14 }
  oli_2e18: integer32;                  { +0x2E18 }
  oli_2e1c: integer32;                  { +0x2E1C }
  oli_2e20: integer32;                  { +0x2E20 }
  oli_2e24: integer32;                  { +0x2E24: the overlapped
                                          iteration being copied
                                          (copy_to_end_of) }
  oli_span: integer32;                  { +0x2E28: the span of the
                                          sequence numbers }
  oli_2e2c: integer32;                  { +0x2E2C }
  oli_2e30: integer32;                  { +0x2E30 }
  oli_nfpctl: integer32;                { +0x2E34: the fp_control
                                          instructions }
  oli_niters: integer32;                { +0x2E38: oli_iters when the
                                          schedule was made }
  oli_iters: integer32;                 { +0x2E3C: the iterations
                                          (stages) the schedule spans }
  oli_ii: integer32;                    { +0x2E40: the iteration
                                          interval (cycles) }
  oli_fp_budget: integer32;             { +0x2E44: the floating pairs
                                          the schedule may still make
                                          (oli_fp_spare at its start) }
  oli_fp_spare: integer32;              { +0x2E48: the floating
                                          instructions that pair (nfp
                                          less the interval) }
  oli_nint: integer32;                  { +0x2E4C: the integer unit's
                                          instructions }
  oli_nfp: integer32;                   { +0x2E50: the floating unit's }
  oli_nunodes: integer32;               { +0x2E54: oli_unodes used, plus
                                          one }
  oli_nsched: integer32;                { +0x2E58: oli_sched_list's
                                          length }
  oli_qfree: oli_qnode_ptr_t;           { +0x2E5C: the free nodes }
  oli_queue: oli_qnode_ptr_t;           { +0x2E60: the enabled
                                          instructions }
  oli_bb: bb_ptr_t;                     { +0x2E64: the loop (its one
                                          block) }
  oli_red_cls: integer := 7;            { +0x2E6C: the class of the
                                          reduction being examined
                                          (.rwdi: initially 7) }
  oli_mem_dep: integer;                 { +0x2E6E: what the memory
                                          references' analysis found }
  oli_dep: 0..65535;                    { +0x2E70: analyze_dependencies'
                                          answer }
  oli_cfg_changed: boolean;             { +0x2E72: a loop was rebuilt
                                          (the bit vectors released) }

{ zero - (n + 3) div 4 longwords from p cleared (nothing for 0).
  0x257D82, 0x16 bytes, no frame (pattern 100's helper). }

procedure zero(
    p: univ_ptr;
    n: integer32); options(val_param); internal;
type
  long_ptr_t = ^integer32;
begin
  if n <> 0 then begin
    n := rshft(n + 3, 2);
    repeat
      long_ptr_t(p)^ := 0;
      p := univ_ptr(integer32(p) + 4);
      n := n - 1;
    until n = 0;
  end;
end;

{ gcd - the greatest common divisor of |a| and |b| by subtraction.
  0x257D98, 0x30 bytes. }

function gcd(
    a: integer32;
    b: integer32): integer32; options(val_param); internal;
var
  t: integer32;
begin
  if a < 0 then
    a := -a;
  if b < 0 then
    b := -b;
  repeat
    if a < b then begin
      t := a;
      a := b;
      b := t;
    end;
    a := a - b;
  until a = 0;
  gcd := b;
end;

{ is_exposed_or_produced_by_jbi - s is exposed in its block or defined
  by a join birthpoint.  0x257DC8, 0x46 bytes. }

function is_exposed_or_produced_by_jbi(
    s: lts_ptr_t): boolean; options(val_param); internal;
begin
  if s^.f2.exposed then
    is_exposed_or_produced_by_jbi := true
  else if instruction_attributes[utils_ins_$operands_instruction(s^.refs)^.opc].class
          = class$join_bp then
    is_exposed_or_produced_by_jbi := true
  else
    is_exposed_or_produced_by_jbi := false;
end;

{ fu_of - the functional unit an instruction of opcode opc runs on, by
  its interaction class: 0, 2, 1 or 3.  0x257E0E, 0x70 bytes: the
  classes tested as sets of 0..31 in registers (`btst Dn,Dn'). }

function fu_of(
    opc: opc$w_t): 0..65535; options(val_param); internal;
begin
  if instruction_attributes[opc].interaction in [1, 4..16] then
    fu_of := 0
  else if instruction_attributes[opc].interaction in [2, 11, 13] then
    fu_of := 2
  else if instruction_attributes[opc].interaction in [3, 11, 13] then
    fu_of := 1
  else
    fu_of := 3;
end;

{ new_seq_num - the sequence number of a slot: iteration it of the
  instruction numbered num, run on opc's unit: ((it + its iteration) *
  the interval + its cycle) * 4 + the unit.  0x257E7E, 0x5A bytes. }

function new_seq_num(
    it: integer32;
    num: integer32;
    opc: opc$w_t): integer32; options(val_param); internal;
begin
  new_seq_num := fu_of(opc)
      + ((it + oli_iter[num]) * oli_ii + oli_slot[num]) * 4;
end;

{ build_sched_array - oli_sched_list: the scheduled instructions,
  iteration by iteration from the last, cycle by cycle, unit by unit
  (an instruction in more than one unit of a cycle once; the branch and
  the counter's decrement and the uncounted lists left out), each
  one's place in oli_order.
  0x257ED8, 0x158 bytes. }

procedure build_sched_array; internal;
label
  10;
var
  it, n, row: integer32;
  m, fu: 0..3;
  i: instr_ptr_t;
begin
  n := 1;
  for it := oli_iters downto 1 do
    for row := 1 to oli_ii do
      for fu := 0 to 3 do begin
        if fu = 3 then
          goto 10;
        i := oli_sched[row, fu];
        if (i <> nil) and then (oli_iter[i^.num] = it) and then (i <> oli_decr)
            and then (i <> oli_branch) then begin
          for m := 0 to fu - 1 do
            if oli_sched[row, m] <> nil then
              if oli_sched[row, m] = i then
                goto 10;
          oli_sched_list[n] := i;
          oli_order[i^.num] := n;
          n := n + 1;
        end;
    10:
      end;
  oli_nsched := n - 1;
  oli_sched_list[n] := nil;
end;

{ reverse_iteration_numbers - each scheduled instruction's iteration
  counted from the other end.  0x258030, 0x28 bytes, no frame. }

procedure reverse_iteration_numbers; internal;
var
  k: integer;
begin
  for k := 1 to 200 do
    if oli_iter[k] <> 0 then
      oli_iter[k] := oli_iters + 1 - oli_iter[k];
end;

{ init_software_pipelining - the loop's state cleared.  0x258058, 0x62
  bytes. }

procedure init_software_pipelining; internal;
var
  k: integer32;
begin
  for k := 1 to 200 do
    oli_5op[k] := false;
  oli_ip_zero := nil;
  oli_sp_zero := nil;
  oli_dp_zero := nil;
  oli_mem_lr := nil;
  oli_fp_consts := nil;
  oli_2e00 := -1;
  oli_prolog_last := nil;
  oli_cols := nil;
end;

{ add_instr_end_of_prolog_inits - a new instruction of opcode opc at
  the end of the prologue's initializations: after the last one added,
  else before the prologue block's first instruction that is numbered
  or transfers control (a new block's only instruction when there is
  none); numbered 0.  0x2580BA, 0xCA bytes. }

function add_instr_end_of_prolog_inits(
    opc: opc$w_t): instr_ptr_t; options(val_param); internal;
var
  i: instr_ptr_t;
begin
  if oli_prolog_last = nil then begin
    i := oli_prolog_bb^.first;
    while (i <> nil) and then (i^.num = 0) and then
          not (instruction_attributes[i^.opc].class in
                 [class$branch, class$fp_branch, class$jump]) do
      i := i^.next;
    if i = nil then begin
      oli_prolog_last := lir_$new_instruction(opc);
      oli_prolog_last^.bb := oli_prolog_bb;
      oli_prolog_last^.h.b2_6 := true;
      oli_prolog_bb^.first := oli_prolog_last;
      oli_prolog_bb^.last := oli_prolog_last;
      oli_prolog_last^.next := nil;
      oli_prolog_last^.prev := nil;
    end
    else
      oli_prolog_last := lir_$optimizer_new_instruction(i, opc, false);
  end
  else
    oli_prolog_last := lir_$optimizer_new_instruction(oli_prolog_last, opc,
        true);
  oli_prolog_last^.num := 0;
  add_instr_end_of_prolog_inits := oli_prolog_last;
end;

{ get_dp_zero - a floating pair register holding 0.0, made in the
  prologue: when oli_dp_zero is set, a copyd of it into a new pair
  (kept in oli_sp_zero: the image's), else a loadd of the literal 0.0
  into a new pair kept in oli_dp_zero; the new pair returned.
  0x258184, 0x1D6 bytes: the pair's halves are operands 3 and 4 (the
  second half the live range's mate); the operands' rrp bytes stored
  whole (`move.b #17,(45,A0)'), their kinds by `andi.b #-32; or.b'. }

function get_dp_zero: lr_ptr_t; internal;
var
  i: instr_ptr_t;
  nlr: lr_ptr_t;
begin
  if oli_dp_zero <> nil then begin
    i := add_instr_end_of_prolog_inits(161);    { copyd }
    i^.h.preference := true;
    with i^.opnds[1] do begin
      h.rrp := [rrp$fp_reg_even_only, rrp$read];
      h.kind := operand$fp_reg_pair;
      h.num := 1;
      ptr := oli_dp_zero;
    end;
    with i^.opnds[2] do begin
      h.rrp := [rrp$fp_reg_even_only, rrp$write];
      h.kind := operand$fp_reg_pair;
      nlr := lir_$new_live_range_for_kind(3);
      ptr := nlr;
      bv_$make_live_range_complex(oli_rtn^, nlr);
      h.num := 2;
      oli_sp_zero := ptr;
    end;
    with i^.opnds[3] do begin
      h.rrp := [rrp$fp_reg_odd_only, rrp$read];
      h.kind := operand$fp_reg_pair;
      h.num := 3;
      ptr := oli_dp_zero^.mate;
    end;
    with i^.opnds[4] do begin
      h.rrp := [rrp$fp_reg_odd_only, rrp$write];
      h.kind := operand$fp_reg_pair;
      ptr := lr_ptr_t(i^.opnds[2].ptr)^.mate;
    end;
  end
  else begin
    i := add_instr_end_of_prolog_inits(109);    { loadd }
    discard(sym_$reformat_literal_operand(dpcontk(0.0), 4, 0,
        addr(i^.opnds[1])));
    with i^.opnds[1] do begin
      h.rrp := [rrp$read];
      h.kind := operand$displacement_literal_pool;
      h.bytes := 4;
      h.num := 1;
    end;
    with i^.opnds[2] do begin
      h.rrp := [rrp$read];
      h.kind := operand$ip_reg_like;
      lts := lir_main_c48;
      h.num := 2;
    end;
    with i^.opnds[3] do begin
      h.rrp := [rrp$fp_reg_even_only, rrp$write];
      h.kind := operand$fp_reg_pair;
      ptr := lir_$new_live_range_fp_reg_pair;
      bv_$make_live_range_complex(oli_rtn^, ptr);
      h.num := 3;
      oli_dp_zero := ptr;
    end;
    nlr := oli_dp_zero;
    with i^.opnds[4] do begin
      h.rrp := [rrp$fp_reg_odd_only, rrp$write];
      h.kind := operand$fp_reg_pair;
      ptr := lr_ptr_t(i^.opnds[3].ptr)^.mate;
    end;
  end;
  i^.opnds[4].h.num := 4;
  i^.h.may_generate_an_exception := false;
  get_dp_zero := nlr;
end;

{ get_sp_zero - a floating register holding 0.0: a moves of
  oli_sp_zero into a new one, or a loads of the literal into the
  register kept there.  0x258362, 0x16E bytes. }

function get_sp_zero: lr_ptr_t; internal;
var
  i: instr_ptr_t;
  nlr: lr_ptr_t;
begin
  if oli_sp_zero <> nil then begin
    i := add_instr_end_of_prolog_inits(146);    { moves }
    i^.h.preference := true;
    with i^.opnds[1] do begin
      h.rrp := [rrp$read];
      h.kind := operand$fp_reg;
      h.num := 1;
      ptr := oli_sp_zero;
    end;
    with i^.opnds[2] do begin
      h.rrp := [rrp$write];
      h.kind := operand$fp_reg;
      ptr := lir_$new_live_range_for_kind(2);
      nlr := ptr;
      bv_$make_live_range_complex(oli_rtn^, nlr);
      h.num := 2;
    end;
  end
  else begin
    i := add_instr_end_of_prolog_inits(106);    { loads }
    discard(sym_$reformat_literal_operand(rlcontk(0.0), 4, 0,
        addr(i^.opnds[1])));
    with i^.opnds[1] do begin
      h.rrp := [rrp$read];
      h.kind := operand$displacement_literal_pool;
      h.bytes := 4;
      h.num := 1;
    end;
    with i^.opnds[2] do begin
      h.rrp := [rrp$read];
      h.kind := operand$ip_reg_like;
      lts := lir_main_c48;
      h.num := 2;
    end;
    with i^.opnds[3] do begin
      h.rrp := [rrp$write];
      h.kind := operand$fp_reg;
      ptr := lir_$new_live_range_for_kind(2);
      nlr := ptr;
      bv_$make_live_range_complex(oli_rtn^, nlr);
      h.num := 3;
      oli_sp_zero := ptr;
    end;
  end;
  i^.h.may_generate_an_exception := false;
  get_sp_zero := nlr;
end;

{ get_ip_zero - an integer register holding 0: a move of oli_ip_zero
  into a new one, or an add of the zero register to itself (lir_main_
  c4c's segment) at the head of the prologue block into the register
  kept there.  0x2584D0, 0x152 bytes: the add's opcode and `after'
  pushed as one longword (pattern 105). }

function get_ip_zero: lr_ptr_t; internal;
var
  i: instr_ptr_t;
  nlr: lr_ptr_t;
begin
  if oli_ip_zero <> nil then begin
    i := add_instr_end_of_prolog_inits(75);     { move }
    i^.h.preference := true;
    with i^.opnds[1] do begin
      h.rrp := [rrp$read];
      h.kind := operand$ip_reg;
      h.num := 1;
      ptr := oli_ip_zero;
    end;
    with i^.opnds[2] do begin
      h.rrp := [rrp$write];
      h.kind := operand$ip_reg;
      ptr := lir_$new_live_range_for_kind(1);
      nlr := ptr;
      bv_$make_live_range_complex(oli_rtn^, nlr);
      h.num := 2;
    end;
  end
  else begin
    i := lir_$optimizer_new_instruction(oli_prolog_bb^.first, 79, false);
    i^.num := 0;                                { add }
    with i^.opnds[1] do begin
      h.rrp := [rrp$read];
      h.kind := operand$ip_reg_like;
      value := lir_main_c4c;
      h.num := 1;
    end;
    with i^.opnds[2] do begin
      h.rrp := [rrp$read];
      h.kind := operand$ip_reg_like;
      value := lir_main_c4c;
      h.num := 2;
    end;
    with i^.opnds[3] do begin
      h.rrp := [rrp$write];
      h.kind := operand$ip_reg;
      ptr := lir_$new_live_range_for_kind(1);
      nlr := ptr;
      bv_$make_live_range_complex(oli_rtn^, nlr);
      h.num := 3;
      oli_ip_zero := ptr;
    end;
  end;
  i^.h.may_generate_an_exception := false;
  get_ip_zero := nlr;
end;

{ init_sched - the schedule emptied: the flags, the queue (its nodes
  chained free), the cycles' units; the counters reset.  0x258622, 0xC2
  bytes. }

procedure init_sched; internal;
var
  k, fu: integer32;
begin
  for k := 1 to 200 do
    oli_paired[k] := false;
  oli_nunodes := 1;
  oli_qfree := addr(oli_qnodes[0]);
  oli_queue := nil;
  for k := 1 to 200 do
    for fu := 0 to 3 do
      oli_sched[k, fu] := nil;
  for k := 0 to 198 do
    oli_qnodes[k].next := addr(oli_qnodes[k + 1]);
  oli_qnodes[199].next := nil;
  oli_2e20 := 0;
  oli_2e1c := 0;
  oli_2e18 := 0;
  oli_2e14 := 0;
  oli_fp_budget := oli_fp_spare;
  oli_2e2c := oli_ii;
  oli_2e30 := oli_nfpctl;
  oli_iters := 0;
end;

{ enqueue_enabled_instruction - i put on the queue after the
  instructions of a height not below its (unsigned words).  0x2586E4,
  0x86 bytes. }

procedure enqueue_enabled_instruction(
    i: instr_ptr_t); options(val_param); internal;
var
  n, p, q: oli_qnode_ptr_t;
begin
  n := oli_qfree;
  oli_qfree := oli_qfree^.next;
  n^.instr := i;
  if oli_queue = nil then begin
    oli_queue := n;
    n^.next := nil;
  end
  else if oli_instr_v_ptr_t(oli_queue^.instr)^.height
      < oli_instr_v_ptr_t(i)^.height then begin
    n^.next := oli_queue;
    oli_queue := n;
  end
  else begin
    p := oli_queue;
    q := oli_queue^.next;
    while (q <> nil) and then
          (oli_instr_v_ptr_t(q^.instr)^.height
          >= oli_instr_v_ptr_t(i)^.height) do begin
      p := q;
      q := q^.next;
    end;
    n^.next := q;
    p^.next := n;
  end;
end;

{ dequeue_enabled_instruction - the queue's first instruction taken
  off (its node freed); nil when empty.  0x25876A, 0x24 bytes, no
  frame. }

function dequeue_enabled_instruction: instr_ptr_t; internal;
var
  n: oli_qnode_ptr_t;
begin
  if oli_queue = nil then
    dequeue_enabled_instruction := nil
  else begin
    n := oli_queue;
    dequeue_enabled_instruction := n^.instr;
    oli_queue := n^.next;
    n^.next := oli_qfree;
    oli_qfree := n;
  end;
end;

{ oli_$begin_compilation - the bookkeeping heap made (flags 0, size 0:
  one longword, pattern 105).  0x25878E, 0x24 bytes: the name is the
  routine's 20 characters, no terminator (pattern 113). }

procedure oli_$begin_compilation;
begin
  mrh_$initialize(oli_heap, 0, 0, 'oli bookkeeping heap');
end;

{ oli_$end_compilation - nothing.  0x2587C6, 2 bytes. }

procedure oli_$end_compilation;
begin
end;

{ first_innermost_loop - the innermost interval head reached from bb
  down through the heads' first members (l74), along the members (l78)
  past those that are not heads.  0x2587C8, 0x22 bytes, no frame: A0
  (the last head reached; not set when bb is nil). }

function first_innermost_loop(
    bb: bb_ptr_t): bb_ptr_t; options(val_param); internal;
begin
  while bb <> nil do
    if bb^.f.distinguished_entry then begin
      first_innermost_loop := bb;
      bb := bb_ptr_t(bb^.l74);
    end
    else
      bb := bb^.l78;
end;

{ next_inner_loop - cur advanced to the next innermost loop inside
  head (the first one when cur is nil): true when there is one.
  0x2587EA, 0x54 bytes. }

function next_inner_loop(
    head: bb_ptr_t;
    var cur: bb_ptr_t): boolean; options(val_param); internal;
begin
  next_inner_loop := false;
  if head = cur then
    return;
  if cur = nil then begin
    cur := first_innermost_loop(head);
    next_inner_loop := true;
    return;
  end;
  repeat
    while cur^.l78 = nil do begin
      cur := cur^.l70;
      if head = cur then
        return;
    end;
    cur := cur^.l78;
  until cur^.f.distinguished_entry;
  cur := first_innermost_loop(cur);
  next_inner_loop := true;
end;

{ assign_sequence_numbers - bb's instructions numbered 1, 2, ...
  (+42).  0x25883E, 0x1E bytes, no frame. }

procedure assign_sequence_numbers(
    bb: bb_ptr_t); options(val_param); internal;
var
  i: instr_ptr_t;
  n: integer32;
begin
  n := 1;
  i := bb^.first;
  while i <> nil do begin
    i^.num := n;
    n := n + 1;
    i := i^.next;
  end;
end;

{ size_and_shape_ok - bb is a loop oli takes: neither an irreducible
  loop's nor an entry block, one edge out to a second edge whose own
  successor list ends there, the loop closed on bb (bb the first edge's
  target's head, or the second's target bb), no call, at most 100
  instructions not of the classes entry, fp_branch, jump, enable,
  pmove, label and join_bp (the set 16#40C0A10), and no operand of kinds 4..6
  (physical registers).  0x25885C, 0xE4 bytes. }

function size_and_shape_ok(
    bb: bb_ptr_t): boolean; options(val_param); internal;
label
  99;
var
  e, e2: fg_edge_ptr_t;
  i: instr_ptr_t;
  n, k: integer32;
begin
  size_and_shape_ok := false;
  if bb^.f.irreducible then
    goto 99;
  if bb^.f.hidden_successor_edges then
    goto 99;
  e := bb^.succs;
  if e = nil then
    goto 99;
  if e^.next_succ = nil then
    goto 99;
  e2 := e^.next_succ;
  if e2^.next_succ <> nil then
    goto 99;
  if (e^.target <> bb) or (e2^.target^.l70 = bb) then begin
    if e^.target^.l70 = bb then
      goto 99;
    if e2^.target <> bb then
      goto 99;
  end;
  i := bb^.first;
  n := 0;
  while i <> nil do begin
    with instruction_attributes[i^.opc] do begin
      if class = class$call then
        goto 99;
      if not (class in oli_markers) then
        n := n + 1;
    end;
    for k := 1 to i^.h.nopnds do
      if i^.opnds[k].h.kind in [operand$ip_reg_physical..
          operand$fp_reg_pair_physical] then
        goto 99;
    i := i^.next;
  end;
  if n <= 100 then
    size_and_shape_ok := true;
99:
end;

{ mem_ref_via_non_const_induction_variable - i is a load or store
  whose base (base: a load's operand 2, a store's 3) and displacement
  (disp: operand 1, 2) are not both constant, each one either a
  constant or a register whose segment is a confirmed induction
  variable's (iv's induction lts of kind 2 at its l24).  0x258940, 0xDE
  bytes: the constant kinds the set 16#10FF7001 (none, the _like
  kinds, flow_graph_edge .. immediate, exception_information), the registers 16#FFE (ip_reg ..
  well_behaved_memory). }

function mem_ref_via_non_const_induction_variable(
    i: instr_ptr_t;
    var base: opnd_ptr_t;
    var disp: opnd_ptr_t): boolean; options(val_param); internal;
label
  99;
var
  l: iv_lts_ptr_t;
  cls: instr_class_t;
begin
  mem_ref_via_non_const_induction_variable := false;
  cls := instruction_attributes[i^.opc].class;
  if cls = class$load then begin
    base := addr(i^.opnds[2]);
    disp := addr(i^.opnds[1]);
  end
  else if cls = class$store then begin
    base := addr(i^.opnds[3]);
    disp := addr(i^.opnds[2]);
  end
  else
    goto 99;
  if base^.h.kind in oli_not_reg then
    if disp^.h.kind in oli_not_reg then
      goto 99;
  if not (base^.h.kind in oli_not_reg) then begin
    if not (base^.h.kind in [operand$ip_reg..
        operand$well_behaved_memory]) then
      goto 99;
    l := iv_lts_ptr_t(base^.lts^.l24);
    if l = nil then
      goto 99;
    if l^.h.kind <> 2 then
      goto 99;
  end;
  if not (disp^.h.kind in oli_not_reg) then begin
    if not (disp^.h.kind in [operand$ip_reg..
        operand$well_behaved_memory]) then
      goto 99;
    l := iv_lts_ptr_t(disp^.lts^.l24);
    if l = nil then
      goto 99;
    if l^.h.kind <> 2 then
      goto 99;
  end;
  mem_ref_via_non_const_induction_variable := true;
99:
end;

{ reduction_class_of - the classes of value (oli_red_kind's bits) s
  can be a reduction in: for the first segment of its live range in
  the block, oli_red_cls when the segment exposed at the loop's head
  (followed along the live range within the loop) is the one
  is_exposed_reduction examines; else, when s has one reader, an
  instruction that does not set the condition codes and can reduce,
  through the segment it writes, back to an exposed or join-defined
  segment (the pair's other half for a register pair half), the
  classes of that one and its opcode's.  0x258A1E, 0x208 bytes: each
  search's `for' left at its last operand when nothing matched, by a
  test of the index after the operand's (`cmp.l D4,D1; beq'). }

function reduction_class_of(
    s: lts_ptr_t): integer; options(val_param); internal;
label
  10, 20, 30, 99;
var
  r: integer;
  t: lts_ptr_t;
  i: instr_ptr_t;
  n, k, c: integer32;
begin
  r := 0;
  if s^.f2.first_in_bb then begin
    if s^.refs^.link <> nil then
      goto 99;
    t := s;
    while (t^.next <> nil) and then (t^.next^.bb = oli_bb) and then
        not t^.f2.exposed do
      t := t^.next;
    if not t^.f2.exposed then
      goto 99;
    if t <> oli_red_lts then
      goto 99;
    r := oli_red_cls;
    goto 99;
  end;
  t := s;
  if s^.refs^.link^.link <> nil then
    goto 99;
  i := utils_ins_$operands_instruction(s^.refs^.link);
  if i^.h.sets_cc then
    goto 99;
  if oli_red_kind[i^.opc] = 0 then
    goto 99;
  if i^.h.fp_ccs then
    goto 99;
  n := i^.h.nopnds;
  if s^.refs^.link^.h.rrp * [rrp$fp_reg_even_only, rrp$fp_reg_odd_only] <> [] then begin
    for k := 1 to n do begin
      if i^.opnds[k].h.kind in [operand$ip_reg..
          operand$well_behaved_memory] then
        if i^.opnds[k].lts^.lr = s^.refs^.link^.lts^.lr^.mate then begin
          t := i^.opnds[k].lts;
          goto 10;
        end;
      if k = n then
        goto 99;
    end;
10:
    if not is_exposed_or_produced_by_jbi(t) then
      goto 99;
    if t^.refs^.link^.link <> nil then
      goto 99;
    for k := 1 to n do begin
      if i^.opnds[k].h.rrp * [rrp$modify, rrp$write] <> [] then begin
        t := i^.opnds[k].lts;
        goto 20;
      end;
      if k = n then
        goto 99;
    end;
20:
    if t^.lr^.mate = nil then
      goto 99;
    goto 30;
  end
  else begin
    c := 0;
    for k := 1 to n do
      if i^.opnds[k].h.rrp * [rrp$modify, rrp$write] <> [] then begin
        c := c + 1;
        if c > 1 then
          goto 99;
      end;
    if n - 1 < 0 then
      goto 99;
    for k := 1 to n do
      if i^.opnds[k].h.rrp * [rrp$modify, rrp$write] <> [] then begin
        t := i^.opnds[k].lts;
        goto 30;
      end;
    goto 99;
  end;
30:
  r := reduction_class_of(t) & oli_red_kind[i^.opc];
99:
  reduction_class_of := r;
end;

{ create_reduction_variable - a reduction of class cls for s's live
  range, put on oli_reductions and at the l24 of s, the live range's
  final segment in the loop, and, for a pair, its mate's exposed and
  final segments there.  0x258C26, 0x9A bytes. }

procedure create_reduction_variable(
    s: lts_ptr_t;
    cls: integer); options(val_param); internal;
var
  r: oli_red_ptr_t;
begin
  r := mrh_$alloc(oli_heap, 16);
  r^.lr := s^.lr;
  r^.next := oli_reductions;
  r^.h.kind := 5;
  r^.cls := cls;
  oli_reductions := r;
  s^.l24 := integer32(r);
  utils_$find_final_lts(s^.lr, oli_bb)^.l24 := integer32(r);
  if s^.lr^.mate <> nil then begin
    utils_$find_exposed_lts(s^.lr^.mate, oli_bb)^.l24 := integer32(r);
    utils_$find_final_lts(s^.lr^.mate, oli_bb)^.l24 := integer32(r);
  end;
end;

{ is_exposed_reduction - s (exposed at the loop's head) is a reduction
  in exactly one class, made one: unless cargs_$options.fpra, not for a
  floating register (rrp's fp_reg_even_only, fp_reg_odd_only, fp_reg).
  The segment examined is s, or for a join birthpoint's the join's
  result.  0x258CC0, 0xC6 bytes: fpra tested with `btst D2,...', D2
  holding false (bit 0; pattern 123); the join's result is left unset
  when the join writes nothing (kept). }

function is_exposed_reduction(
    s: lts_ptr_t): boolean; options(val_param); internal;
label
  99;
var
  t: lts_ptr_t;
  i: instr_ptr_t;
  c, k: integer;
  n: integer32;
begin
  is_exposed_reduction := false;
  if not cargs_$options.fpra then
    if s^.rrp * [rrp$fp_reg_even_only, rrp$fp_reg_odd_only, rrp$fp_reg] <>
        [] then
      goto 99;
  oli_red_lts := s;
  i := utils_ins_$operands_instruction(s^.refs);
  if instruction_attributes[i^.opc].class = class$join_bp then begin
    for n := 1 to i^.h.nopnds do
      if i^.opnds[n].h.rrp * [rrp$modify, rrp$write] <> [] then begin
        t := i^.opnds[n].lts;
        exit;
      end;
  end
  else
    t := s;
  c := reduction_class_of(t);
  for k := 0 to 2 do
    if c = lshft(1, k) then begin
      create_reduction_variable(s, k);
      is_exposed_reduction := true;
      exit;
    end;
99:
end;

{ induction_increment_of - the increment per iteration of the address
  a load or store's operands a and b compute: each operand's variable's
  increment (0 for a constant), scaled by its shift (+2 bits 5..4);
  b's left out of a postmodify (+3 bits 7..6 = 1).  0x258D86, 0x10A
  bytes. }

function induction_increment_of(
    a: opnd_ptr_t;
    b: opnd_ptr_t;
    i: instr_ptr_t): iv_expr_ptr_t; options(val_param); internal;
var
  ea, eb: iv_expr_ptr_t;
  sh: integer;
begin
  if not (a^.h.kind in oli_not_reg) then begin
    ea := iv_lts_ptr_t(a^.lts^.l24)^.ivar^.incr;
    sh := a^.h.count;
    if sh <> 0 then
      ea := iv_utils_$create_mul_expression(
          iv_utils_$create_value_expression(lshft(1, sh)), ea);
  end
  else
    ea := iv_utils_$create_value_expression(0);
  if not ((i^.h.modify = 1) or else (b^.h.kind in oli_not_reg)) then begin
    eb := iv_lts_ptr_t(b^.lts^.l24)^.ivar^.incr;
    sh := b^.h.count;
    if sh <> 0 then
      eb := iv_utils_$create_mul_expression(
          iv_utils_$create_value_expression(lshft(1, sh)), eb);
  end
  else
    eb := iv_utils_$create_value_expression(0);
  induction_increment_of := iv_utils_$canonicalize_expression(
      iv_utils_$duplicate_expression(
      iv_utils_$create_add_expression(ea, eb)));
end;

{ induction_initial_value_of - the address a load or store's operands
  a and b compute in the first iteration: each operand's variable's
  initial value plus its segment's increment from it (the operand
  itself for a constant, b's value for an immediate), scaled by its
  shift; b's left out of a postmodify.  0x258E90, 0x15C bytes. }

function induction_initial_value_of(
    a: opnd_ptr_t;
    b: opnd_ptr_t;
    i: instr_ptr_t): iv_expr_ptr_t; options(val_param); internal;
var
  l: iv_lts_ptr_t;
  eb, ea: iv_expr_ptr_t;
begin
  if not (a^.h.kind in oli_not_reg) then begin
    l := iv_lts_ptr_t(a^.lts^.l24);
    ea := l^.ivar^.init;
    if l^.incr <> nil then
      ea := iv_utils_$create_add_expression(ea, l^.incr);
    if a^.h.count <> 0 then
      ea := iv_utils_$create_mul_expression(
          iv_utils_$create_value_expression(lshft(1, a^.h.count)), ea);
  end
  else
    ea := iv_utils_$create_operand_expression(a^);
  if i^.h.modify <> 1 then begin
    if not (b^.h.kind in oli_not_reg) then begin
      l := iv_lts_ptr_t(b^.lts^.l24);
      eb := l^.ivar^.init;
      if l^.incr <> nil then
        eb := iv_utils_$create_add_expression(eb, l^.incr);
      if b^.h.count <> 0 then
        eb := iv_utils_$create_mul_expression(
            iv_utils_$create_value_expression(lshft(1, b^.h.count)), eb);
    end
    else if b^.h.kind = operand$immediate then
      eb := iv_utils_$create_value_expression(b^.value)
    else
      eb := iv_utils_$create_operand_expression(b^);
  end
  else
    eb := iv_utils_$create_value_expression(0);
  induction_initial_value_of := iv_utils_$canonicalize_expression(
      iv_utils_$duplicate_expression(
      iv_utils_$create_add_expression(ea, eb)));
end;

{ iv_expressions_differ_by_const - a and b are the same address but
  for a constant, d (a - b).  0x258FEC, 0x6C bytes. }

function iv_expressions_differ_by_const(
    a: iv_expr_ptr_t;
    b: iv_expr_ptr_t;
    out d: integer32): boolean; options(val_param); internal;
var
  e: iv_expr_ptr_t;
begin
  iv_expressions_differ_by_const := false;
  if iv_utils_$compare_address_expressions(a, b) then begin
    e := iv_utils_$canonicalize_expression(
        iv_utils_$create_sub_expression(iv_utils_$duplicate_expression(a),
        iv_utils_$duplicate_expression(b)));
    if e^.kind = iv_value then begin
      d := e^.value;
      iv_expressions_differ_by_const := true;
    end;
  end;
end;

{ record_recurrence - a recurrence from a to b d iterations later (from
  b to a, -d, for d <= 0) put on oli_recurrences.  0x259058, 0x66
  bytes. }

procedure record_recurrence(
    a: instr_ptr_t;
    b: instr_ptr_t;
    d: integer32); options(val_param); internal;
var
  r: oli_rec_ptr_t;
begin
  r := mrh_$alloc(oli_heap, 28);
  if d > 0 then begin
    r^.from := a;
    r^.upto := b;
    r^.dist := d;
  end
  else begin
    r^.from := b;
    r^.upto := a;
    r^.dist := -d;
  end;
  r^.raised := 0;
  r^.next := oli_recurrences;
  oli_recurrences := r;
end;

{ delay_along_data_flow_path - the cycles a data flow path takes: for
  each step the delays of the writer's operand and of the reader's,
  and one more unless either instruction is of the classes
  size_and_shape_ok does not count.  0x2590BE, 0x98 bytes. }

function delay_along_data_flow_path(
    p: oli_step_ptr_t): integer32; options(val_param); internal;
var
  d: integer32;
  q: oli_step_ptr_t;
begin
  d := 0;
  while (p <> nil) and then (p^.next <> nil) do begin
    q := p^.next;
    d := d + (p^.instr^.opnds[p^.out_k].h.b2_3_0
        + q^.instr^.opnds[q^.in_k].h.b2_3_0);
    if not (instruction_attributes[p^.instr^.opc].class in
        oli_markers) then
      if not (instruction_attributes[q^.instr^.opc].class in
          oli_markers) then
        d := d + 1;
    p := q;
  end;
  delay_along_data_flow_path := d;
end;

{ data_flow_paths - the paths of data flow from i to target: for each
  register i writes, each reader, the reader itself when it is target
  (a path of two steps), else the paths from the reader, each given i
  as its first step.  0x259156, 0x150 bytes: the list from the reader
  is put in front of those found so far by its first cell (its link
  set to them), and the walk that adds i's step then goes on through
  them too (kept). }

function data_flow_paths(
    i: instr_ptr_t;
    target: instr_ptr_t): oli_path_ptr_t; options(val_param); internal;
var
  res, c: oli_path_ptr_t;
  n, s: oli_step_ptr_t;
  r: opnd_ptr_t;
  ri: instr_ptr_t;
  k: integer32;
begin
  res := nil;
  for k := 1 to i^.h.nopnds do
    begin
      if i^.opnds[k].h.kind in [operand$ip_reg..operand$well_behaved_memory] then
        if i^.opnds[k].h.rrp * [rrp$modify, rrp$write] <> [] then begin
          r := i^.opnds[k].link;
          while r <> nil do begin
            ri := utils_ins_$operands_instruction(r);
            if ri = target then begin
              n := mrh_$alloc(oli_heap, 16);
              n^.next := nil;
              n^.instr := target;
              n^.in_k := r^.h.num;
              c := mrh_$alloc(oli_heap, 8);
              c^.steps := n;
              s := mrh_$alloc(oli_heap, 16);
              s^.next := c^.steps;
              c^.steps := s;
              s^.instr := i;
              s^.out_k := i^.opnds[k].h.num;
              c^.next := res;
              res := c;
            end
            else begin
              c := data_flow_paths(ri, target);
              if c <> nil then begin
                c^.next := res;
                res := c;
                repeat
                  s := mrh_$alloc(oli_heap, 16);
                  s^.next := c^.steps;
                  c^.steps := s;
                  s^.instr := i;
                  s^.out_k := i^.opnds[k].h.num;
                  s^.next^.in_k := r^.h.num;
                  c := c^.next;
                until c = nil;
              end;
            end;
            r := r^.link;
          end;
        end;
    end;
  data_flow_paths := res;
end;

{ find_data_flow_paths - each recurrence's paths, from its later
  instruction back to its earlier.  0x2592A6, 0x2E bytes. }

procedure find_data_flow_paths; internal;
var
  r: oli_rec_ptr_t;
begin
  r := oli_recurrences;
  while r <> nil do begin
    r^.paths := data_flow_paths(r^.upto, r^.from);
    r := r^.next;
  end;
end;

{ simple_test - for two references with constant increments a and b
  whose initial addresses e1, e2 differ by a constant d, of sizes x and
  y (true: oli_$compare_memory_references takes them as disjoint): d
  at least the larger size with equal nonzero
  increments; else, unequal increments, d mod (b - a) nonzero and equal
  sizes, or a remainder (d mod (b - a), or (b - a) mod d when b - a is
  not below d) beyond the larger size; or a zero remainder with d and
  b - a of opposite signs.  0x2592D4, 0xE8 bytes: m$ois$lll the
  remainder.  The remainders are compared by min(-r, r), never above 0
  (max, or abs, meant), as found. }

function simple_test(
    a: integer32;
    b: integer32;
    e1: iv_expr_ptr_t;
    e2: iv_expr_ptr_t;
    x: integer32;
    y: integer32): boolean; options(val_param); internal;
label
  99;
var
  d, m, diff, r: integer32;
begin
  simple_test := false;
  if iv_expressions_differ_by_const(e1, e2, d) then begin
    m := max(x, y);
    if abs(d) >= m then
      if a = b then
        if d <> 0 then begin
          simple_test := true;
          goto 99;
        end;
    if a = b then
      goto 99;
    diff := b - a;
    r := d mod diff;
    if r <> 0 then begin
      if x = y then begin
        simple_test := true;
        goto 99;
      end;
      if diff < d then
        if min(-r, r) > m then begin
          simple_test := true;
          goto 99;
        end;
      r := diff mod d;
      if min(-r, r) > m then
        simple_test := true;
    end
    else if ((d > 0) and (diff < 0)) or else ((d < 0) and then (diff > 0)) then
      simple_test := true;
  end;
99:
end;

{ gcd_test - references with increments a and b and initial addresses
  differing by a constant d: a remainder of d by gcd(a, b) with equal
  sizes, or one not below the larger size.  0x2593BC, 0x8A bytes. }

function gcd_test(
    a: integer32;
    b: integer32;
    e1: iv_expr_ptr_t;
    e2: iv_expr_ptr_t;
    x: integer32;
    y: integer32): boolean; options(val_param); internal;
var
  d: integer32;
begin
  gcd_test := false;
  if iv_expressions_differ_by_const(e1, e2, d) then
    if ((d mod gcd(a, b)) <> 0) and then (x = y) then
      gcd_test := true
    else if d mod gcd(a, b) >= max(x, y) then
      gcd_test := true;
end;

{ slope_test - references with increments a and b and initial addresses
  differing by a constant d: |d| at least the larger size with the
  increments of opposite signs moving apart, or d zero and both
  increments of one sign at least that large.  0x259446, 0xB2 bytes. }

function slope_test(
    a: integer32;
    b: integer32;
    e1: iv_expr_ptr_t;
    e2: iv_expr_ptr_t;
    x: integer32;
    y: integer32): boolean; options(val_param); internal;
var
  m, d: integer32;
begin
  slope_test := false;
  if iv_expressions_differ_by_const(e1, e2, d) then begin
    m := max(x, y);
    if (abs(d) >= m) and then (((a < 0) and (b > 0) and (d < 0)) or else
        ((d > 0) and then (a > 0) and then (b < 0))) then
      slope_test := true
    else if (d = 0) and (abs(a) >= m) and (abs(b) >= m) then
      if ((a > 0) and (b > 0)) or else ((a < 0) and then (b < 0)) then
        slope_test := true;
  end;
end;

{ constant_trip_count - n the loop's trip count when the counter's
  initial value is a constant (that plus one): the counter's exposed
  segment in the loop, its induction variable's initial value.
  0x2594F8, 0x56 bytes. }

function constant_trip_count(
    out n: integer32): boolean; internal;
var
  s: lts_ptr_t;
  e: iv_expr_ptr_t;
begin
  constant_trip_count := false;
  s := oli_bb^.exposed;
  while s <> nil do begin
    if s^.lr = oli_counter then
      exit;
    s := s^.next_exposed;
  end;
  e := iv_lts_ptr_t(s^.l24)^.ivar^.init;
  if e^.kind = iv_value then begin
    constant_trip_count := true;
    n := e^.value + 1;
  end;
end;

{ banarjees_test - with a constant trip count n and equal sizes,
  references with increments a and b and initial addresses differing by
  d: the bounds of d's change over the loop (Banerjee's) both of one
  sign.  0x25954E, 0xEE bytes: m$mis$lll the products. }

function banarjees_test(
    a: integer32;
    b: integer32;
    e1: iv_expr_ptr_t;
    e2: iv_expr_ptr_t;
    x: integer32;
    y: integer32): boolean; options(val_param); internal;
var
  dep: boolean;
  hi, d, n, lo: integer32;
begin
  dep := false;
  if constant_trip_count(n) then
    if iv_expressions_differ_by_const(e1, e2, d) then
      if x = y then begin
        if a >= 0 then
          if b >= 0 then begin
            lo := d - b * n;
            hi := a * n + d;
          end
          else begin
            lo := d;
            hi := (a - b) * n + d;
          end
        else if b >= 0 then begin
          lo := (a - b) * n + d;
          hi := d;
        end
        else begin
          lo := a * n + d;
          hi := d - b * n;
        end;
        if ((hi < 0) and (lo < 0)) or else ((hi > 0) and then (lo > 0)) then
          dep := true;
      end;
  banarjees_test := dep;
end;

{ recurrence_test - references i1, i2 with equal increments a and
  initial addresses differing by d make a recurrence, recorded: for a
  zero increment, the same address when one is a store (distance 1),
  or d below either size; else d a multiple of a when one is a store
  (distance d div a).  0x25963C, 0xFA bytes: m$dis$lll the quotient. }

function recurrence_test(
    a: integer32;
    b: integer32;
    e1: iv_expr_ptr_t;
    e2: iv_expr_ptr_t;
    i1: instr_ptr_t;
    i2: instr_ptr_t;
    x: integer32;
    y: integer32): boolean; options(val_param); internal;
label
  99;
var
  n: integer32;
  dep: boolean;
  d: integer32;
begin
  dep := false;
  if iv_expressions_differ_by_const(e1, e2, d) then
    if a = b then
      if a = 0 then begin
        if d = 0 then begin
          if (instruction_attributes[i1^.opc].class <> class$store) and then
              (instruction_attributes[i2^.opc].class <> class$store) then
            goto 99;
        end
        else if (d >= x) and then (d >= y) then
          goto 99;
        record_recurrence(i1, i2, 1);
        dep := true;
      end
      else if d mod a = 0 then
        if (instruction_attributes[i1^.opc].class = class$store) or else
            (instruction_attributes[i2^.opc].class = class$store) then begin
          n := d div a;
          record_recurrence(i1, i2, n);
          dep := true;
        end;
99:
  recurrence_test := dep;
end;

{ OLI_$COMPARE_MEMORY_REFERENCES - the address comparison mmt_utils
  uses while oli runs (oli_$process_routine sets it): mmt_utils_$addr_
  compare's answer, refined for a store and another load or store whose
  addresses are induction expressions: 3 (disjoint) when the increments
  are constants and simple_test answers true, or when increments and
  initial values differ by constants not dividing; oli_mem_dep 2 for
  references not so addressed, and 1 when one of the dependence tests
  finds a dependence (unless the alias descriptors say they are
  unrelated).  0x259736, 0x312 bytes: the sizes 1 shl (the opcode's
  +19 bits 2..0); simple_test given init_b in A0 (the same value). }

function oli_$compare_memory_references(
    a: instr_ptr_t;
    b: instr_ptr_t;
    report: boolean;
    out disp: integer32): integer; options(val_param);
var
  sa, sb, d1, d2: integer32;
  init_b, init_a, inc_b, inc_a: iv_expr_ptr_t;
  disp_b, disp_a, base_b, base_a: opnd_ptr_t;
  r: integer;
  va: boolean;
begin
  if a = b then begin
    oli_$compare_memory_references := 1;
    return;
  end;
  r := mmt_utils_$addr_compare(a, b, report, disp);
  if not ((instruction_attributes[a^.opc].class = class$store) or
          (instruction_attributes[b^.opc].class = class$store)) or else
     (oli_mem_dep = 2) or else
     not ((instruction_attributes[a^.opc].class in
           [class$load, class$store]) and
          (instruction_attributes[b^.opc].class in
           [class$load, class$store])) then begin
    oli_$compare_memory_references := r;
    return;
  end;
  va := mem_ref_via_non_const_induction_variable(a, base_a, disp_a) and
      mem_ref_via_non_const_induction_variable(b, base_b, disp_b);
  if not va then begin
    oli_$compare_memory_references := r;
    oli_mem_dep := 2;
    return;
  end;
  inc_a := induction_increment_of(base_a, disp_a, a);
  inc_b := induction_increment_of(base_b, disp_b, b);
  init_a := induction_initial_value_of(base_a, disp_a, a);
  init_b := induction_initial_value_of(base_b, disp_b, b);
  sa := lshft(1, instruction_attributes[a^.opc].log2_size);
  sb := lshft(1, instruction_attributes[b^.opc].log2_size);
  if (r <> 1) and then (r <> 3) then
    if (inc_a^.kind = iv_value) and then (inc_b^.kind = iv_value) then begin
      if simple_test(inc_a^.value, inc_b^.value, init_a, init_b, sa,
          sb) then
        r := 3;
    end
    else begin
      va := iv_expressions_differ_by_const(inc_a, inc_b, d1) and
          iv_expressions_differ_by_const(init_a, init_b, d2);
      if va then
        if sa = sb then
          if d2 mod d1 <> 0 then
            r := 3;
    end;
  if a^.h.b2_7 and then b^.h.b2_7 then
    if not alias_$related(alias_$desc_ptr_t(integer32(a) - 24)^,
        alias_$desc_ptr_t(integer32(b) - 24)^) then begin
      oli_$compare_memory_references := r;
      return;
    end;
  oli_mem_dep := 2;
  if (inc_a^.kind = iv_value) and then (inc_b^.kind = iv_value) then
    if gcd_test(inc_a^.value, inc_b^.value, init_a, init_b, sa, sb)
        or else slope_test(inc_a^.value, inc_b^.value, init_a, init_b, sa, sb)
        or else banarjees_test(inc_a^.value, inc_b^.value, init_a, init_b, sa,
        sb)
        or else recurrence_test(inc_a^.value, inc_b^.value, init_a, init_b, a,
        b, sa, sb) then
      oli_mem_dep := 1;
  oli_$compare_memory_references := r;
end;

{ analyze_memory_references - bb's memory references put into MMT_SEQs
  (comparing them through oli_$compare_memory_references, which sets
  oli_mem_dep); oli_mem_dep returned.  0x259A48, 0x1C bytes. }

function analyze_memory_references(
    bb: bb_ptr_t): integer; options(val_param); internal;
begin
  mmt_utils_$analyze_one_bb(oli_rtn^, bb, 0);
  analyze_memory_references := oli_mem_dep;
end;

{ analyze_dependencies - what keeps bb's iterations apart: 2 (they
  cannot overlap) when a register live around the loop (its final
  segment reaching the head's exposed one, not memory) is neither an
  induction variable nor a reduction; else the memory references'
  answer (0 none, 1 recurrences, 2 not analysable).  0x259A64, 0x9A
  bytes. }

function analyze_dependencies(
    bb: bb_ptr_t): integer; options(val_param); internal;
label
  99;
var
  s, t: lts_ptr_t;
begin
  oli_mem_dep := 0;
  oli_recurrences := nil;
  oli_bb := bb;
  s := bb^.finals;
  while s <> nil do begin
    t := s;
    while (t^.next <> nil) and then (t^.next^.bb = bb) and then
        not t^.f2.exposed do
      t := t^.next;
    if t^.f2.exposed and then (t <> s) then
      if not (t^.refs^.h.kind in [operand$argument_block_memory..
          operand$well_behaved_memory]) then
        if t^.l24 = 0 then
          if not is_exposed_reduction(t) then begin
            analyze_dependencies := 2;
            goto 99;
          end;
    s := s^.next_final;
  end;
  analyze_dependencies := analyze_memory_references(bb);
99:
end;

{ modified - the last operand referring to s modifies it.  0x259AFE,
  0x24 bytes, no frame. }

function modified(
    s: lts_ptr_t): boolean; options(val_param); internal;
var
  o: opnd_ptr_t;
begin
  o := s^.refs;
  while o^.link <> nil do
    o := o^.link;
  if o^.h.modify then
    modified := true
  else
    modified := false;
end;

{ parity_matches - i's operands j and k ask for the same register
  halves (rrp's fp_reg_even_only and fp_reg_odd_only).  0x259B22, 0x58
  bytes. }

function parity_matches(
    i: instr_ptr_t;
    j: integer32;
    k: integer32): boolean; options(val_param); internal;
begin
  if (i^.opnds[j].h.rrp * [rrp$fp_reg_even_only, rrp$fp_reg_odd_only])
     = (i^.opnds[k].h.rrp * [rrp$fp_reg_even_only, rrp$fp_reg_odd_only]) then
    parity_matches := true
  else
    parity_matches := false;
end;

{ can_join - segments a and b, of simple live ranges (no complex id),
  can share a register: a exposed and not read, or not exposed and
  read once.  0x259B7A, 0x62 bytes. }

function can_join(
    a: lts_ptr_t;
    b: lts_ptr_t): boolean; options(val_param); internal;
begin
  can_join := false;
  if (a^.lr^.id = 0) and (b^.lr^.id = 0) then
    if not (a^.f2.exposed and (a^.refs^.link = nil)) then begin
      if not a^.f2.exposed then
        if a^.refs^.link^.link = nil then
          can_join := true;
    end
    else
      can_join := true;
end;

{ is_5op_candidate - a floating add or subtract that can become a
  five-operand instruction (the result written into one of its inputs,
  oli_5op_k the input): already so (its result modifies, or a subtract's
  operand 2 intends to), or an input register not modified later that
  can share the result's register with matching halves (oli_5op set);
  truncsi and truncdi always.  0x259BDC, 0x33C bytes: addd's search
  goes on after a match and tests can_join twice with the same
  operands (kept). }

function is_5op_candidate(
    i: instr_ptr_t): boolean; options(val_param); internal;
label
  10, 20, 99;
var
  s: lts_ptr_t;
  k: integer32;
  res: boolean;
begin
  res := false;
  case i^.opc of
    154: begin                          { adds }
      if i^.opnds[3].h.modify then begin
        res := true;
        oli_5op_k[i^.num] := 2;
        goto 99;
      end;
      for k := 2 downto 1 do begin
        s := i^.opnds[k].lts;
        if i^.opnds[k].h.kind in [operand$ip_reg..
            operand$well_behaved_memory] then
          if not modified(s) then
            if can_join(s, i^.opnds[3].lts) and parity_matches(i, k, 3)
                then begin
              res := true;
              oli_5op[i^.num] := res;
              oli_5op_k[i^.num] := k;
              goto 99;
            end;
      end;
    end;
    171: begin                          { addd }
      if i^.opnds[3].h.modify and then i^.opnds[6].h.modify then begin
        res := true;
        goto 10;
      end;
      for k := 2 downto 1 do
        if i^.opnds[k].h.kind in [operand$ip_reg..
            operand$well_behaved_memory] then
          if i^.opnds[k + 3].h.kind in [operand$ip_reg..
              operand$well_behaved_memory] then
            if not (modified(i^.opnds[k].lts) or
                modified(i^.opnds[k + 3].lts)) then
              if can_join(i^.opnds[k].lts, i^.opnds[3].lts)
                  and can_join(i^.opnds[k].lts, i^.opnds[3].lts)
                  and parity_matches(i, k, 3)
                  and parity_matches(i, k + 1, 6) then begin
                res := true;
                oli_5op[i^.num] := res;
                oli_5op_k[i^.num] := k;
              end;
    end;
    155: begin                          { subs }
      if i^.opnds[3].h.modify and then i^.opnds[2].h.intend_to_modify then begin
        res := true;
        goto 10;
      end;
      s := i^.opnds[2].lts;
      if i^.opnds[2].h.kind in [operand$ip_reg..
          operand$well_behaved_memory] then
        if not modified(s) then
          if can_join(s, i^.opnds[3].lts) and parity_matches(i, 2, 3) then
              begin
            res := true;
            goto 20;
          end;
    end;
    172: begin                          { subd }
      if i^.opnds[5].h.intend_to_modify and then i^.opnds[2].h.intend_to_modify
          and then i^.opnds[3].h.modify and then i^.opnds[6].h.modify then begin
        res := true;
        goto 10;
      end;
      if i^.opnds[2].h.kind in [operand$ip_reg..
          operand$well_behaved_memory] then
        if i^.opnds[5].h.kind in [operand$ip_reg..
            operand$well_behaved_memory] then
          if not (modified(i^.opnds[2].lts) or modified(i^.opnds[5].lts))
              then
            if can_join(i^.opnds[2].lts, i^.opnds[3].lts)
                and can_join(i^.opnds[5].lts, i^.opnds[6].lts)
                and parity_matches(i, 2, 3)
                and parity_matches(i, 5, 6) then begin
              res := true;
              goto 20;
            end;
    end;
    169, 152:                           { truncdi, truncsi }
      res := true;
    otherwise
      bug_check('OLI_$is_5op_candidate: input instruction not add or subtract%$');
  end;
  goto 99;
10:
  oli_5op_k[i^.num] := 2;
  goto 99;
20:
  oli_5op[i^.num] := res;
  oli_5op_k[i^.num] := 2;
99:
  is_5op_candidate := res;
end;

{ max_recurrence_slope - the largest, over the recurrences, of the
  longest path's delay spread over the recurrence's distance (rounded
  up).  0x259F56, 0x62 bytes. }

function max_recurrence_slope: integer32; internal;
var
  best, m, d: integer32;
  r: oli_rec_ptr_t;
  p: oli_path_ptr_t;
begin
  best := 0;
  r := oli_recurrences;
  while r <> nil do begin
    m := 0;
    p := r^.paths;
    while p <> nil do begin
      d := delay_along_data_flow_path(p^.steps);
      if m < d then
        m := d;
      p := p^.next;
    end;
    d := (m + r^.dist - 1) div r^.dist;
    if best < d then
      best := d;
    r := r^.next;
  end;
  max_recurrence_slope := best;
end;

{ iteration_interval - the cycles an iteration needs: the instructions
  counted by unit (floating: fp_double, immediate, fp_single; integer:
  the others but the uncounted classes and jumps; fp_control both),
  the floating multiplies and five-operand candidates that can pair
  (oli_n5s, oli_n5d) taken off the floating count; at least the
  recurrences' slope when there are recurrences.  0x259FB8, 0x1D2
  bytes. }

function iteration_interval: integer32; internal;
var
  result: integer32;
  i: instr_ptr_t;
  cls: instr_class_t;
  a, b, ii, r: integer32;
begin
  oli_nfp := 0;
  oli_nint := 0;
  oli_nmuls := 0;
  oli_nmuld := 0;
  oli_n5d := 0;
  oli_n5s := 0;
  oli_nfpctl := 0;
  i := oli_bb^.first;
  while i <> nil do begin
    cls := instruction_attributes[i^.opc].class;
    if cls in [class$fp_double, class$immediate, class$fp_single] then begin
      oli_nfp := oli_nfp + 1;
      case i^.opc of
        181:                            { muls }
          if not i^.h.fp_ccs then
            oli_nmuls := oli_nmuls + 1;
        184:                            { muld }
          if not i^.h.fp_ccs then
            oli_nmuld := oli_nmuld + 1;
        155, 154:                       { subs, adds }
          if is_5op_candidate(i) then
            oli_n5s := oli_n5s + 1;
        152: begin                      { truncsi }
          oli_5op[i^.num] := true;
          oli_n5s := oli_n5s + 1;
        end;
        172, 171:                       { subd, addd }
          if is_5op_candidate(i) then
            oli_n5d := oli_n5d + 1;
        169: begin                      { truncdi }
          oli_5op[i^.num] := true;
          oli_n5d := oli_n5d + 1;
        end;
        otherwise
      end;
    end
    else if cls = class$fp_control then begin
      oli_nfp := oli_nfp + 1;
      oli_nint := oli_nint + 1;
      oli_nfpctl := oli_nfpctl + 1;
    end
    else if not (cls in oli_markers) then
      if i^.opc <> 69 then              { jump }
        oli_nint := oli_nint + 1;
    i := i^.next;
  end;
  if oli_nint >= oli_nfp then begin
    ii := oli_nint;
    oli_fp_spare := 0;
  end
  else begin
    a := oli_nmuls;
    if a > oli_n5s then
      a := oli_n5s;
    b := oli_nmuld;
    if b > oli_n5d then
      b := oli_n5d;
    ii := oli_nfp - a - b;
    if ii < oli_nint then
      ii := oli_nint;
    oli_fp_spare := oli_nfp - ii;
  end;
  find_data_flow_paths;
  if oli_dep = 1 then begin
    r := max_recurrence_slope;
    if r < ii then
      r := ii;
  end
  else
    r := ii;
  result := r;
  iteration_interval := result;
end;

{ assign_enable_counts - the counts the scheduler releases by: an
  instruction's (+30 word) the segments it defines that have readers
  or are first in the block, and one for each intend-to-modify write
  after it whose segment it reads; a segment's (+34 word) its
  readers, one more for a first segment in the block (not condition
  codes) or an exposed one first in it.  0x25A18A, 0x176 bytes. }

procedure assign_enable_counts(
    bb: bb_ptr_t); options(val_param); internal;
var
  i, j: instr_ptr_t;
  s: lts_ptr_t;
  r: opnd_ptr_t;
  k: integer32;
begin
  i := bb^.first;
  while i <> nil do begin
    oli_instr_v_ptr_t(i)^.enable := 0;
    i := i^.next;
  end;
  s := bb^.exposed;
  while s <> nil do begin
    if s^.f2.first_in_bb then
      oli_lts_v_ptr_t(s)^.enable := 1
    else
      oli_lts_v_ptr_t(s)^.enable := 0;
    r := s^.refs;
    while r <> nil do begin
      if r^.h.read then
        oli_lts_v_ptr_t(s)^.enable := oli_lts_v_ptr_t(s)^.enable + 1;
      r := r^.link;
    end;
    s := s^.next_exposed;
  end;
  i := bb^.first;
  while i <> nil do begin
    for k := 1 to i^.h.nopnds do
      with i^.opnds[k]: o do begin
        if o.h.kind in [operand$ip_reg..operand$well_behaved_memory] then
            begin
          if o.h.rrp * [rrp$modify, rrp$write] <> [] then
            if (o.link <> nil) or else o.lts^.f2.first_in_bb then begin
              oli_instr_v_ptr_t(i)^.enable := oli_instr_v_ptr_t(i)^.enable + 1;
              s := o.lts;
              oli_lts_v_ptr_t(s)^.enable := 0;
              r := s^.refs^.link;
              while r <> nil do begin
                if r^.h.read then
                  oli_lts_v_ptr_t(s)^.enable := oli_lts_v_ptr_t(s)^.enable + 1;
                r := r^.link;
              end;
              if s^.f2.first_in_bb then
                if o.h.kind <> operand$ip_condition_codes then
                  oli_lts_v_ptr_t(s)^.enable := oli_lts_v_ptr_t(s)^.enable + 1;
            end;
          if o.h.rrp * [rrp$read, rrp$intend_to_modify] =
              [rrp$read, rrp$intend_to_modify] then begin
            s := o.lts;
            r := s^.refs;
            if not s^.f2.exposed then
              r := r^.link;
            while r <> nil do begin
              if r^.h.read and then not r^.h.intend_to_modify then begin
                j := utils_ins_$operands_instruction(r);
                oli_instr_v_ptr_t(j)^.enable := oli_instr_v_ptr_t(j)^.enable + 1;
              end;
              r := r^.link;
            end;
          end;
        end;
      end;
    i := i^.next;
  end;
end;

{ decrement_ienable_count - i's count taken down; at 0 it is enabled
  (queued).  0x25A300, 0x1E bytes. }

procedure decrement_ienable_count(
    i: instr_ptr_t); options(val_param); internal;
begin
  oli_instr_v_ptr_t(i)^.enable := oli_instr_v_ptr_t(i)^.enable - 1;
  if oli_instr_v_ptr_t(i)^.enable = 0 then
    enqueue_enabled_instruction(i);
end;

{ decrement_lenable_count - s's count taken down; at 0, for a segment
  not exposed, its definition's count.  0x25A31E, 0x40 bytes: loads A5
  (a global routine nothing outside calls; s by address). }

procedure decrement_lenable_count(
    var s: lts_ptr_t);
begin
  with oli_lts_v_ptr_t(s)^ do begin
    enable := enable - 1;
    if enable = 0 then
      if not s^.f2.exposed then
        decrement_ienable_count(utils_ins_$operands_instruction(s^.refs));
  end;
end;

{ swap_inputs - i's operands 1 and 2 exchanged (renumbered); for an
  addd also its operands 4 and 5, whose segments' operand chains are
  relinked first.  0x25A35E, 0xEC bytes: operands 1 and 2 are not
  relinked (kept). }

procedure swap_inputs(
    i: instr_ptr_t); options(val_param); internal;
var
  t: opnd_t;
  o: opnd_ptr_t;
  l: lts_ptr_t;
begin
  t := i^.opnds[2];
  i^.opnds[2] := i^.opnds[1];
  i^.opnds[1] := t;
  i^.opnds[1].h.num := 1;
  i^.opnds[2].h.num := 2;
  if i^.opc = 171 then begin            { addd }
    l := i^.opnds[4].lts;
    o := l^.refs;
    if o = addr(i^.opnds[4]) then
      l^.refs := addr(i^.opnds[5])
    else begin
      while o^.link <> addr(i^.opnds[4]) do
        o := o^.link;
      o^.link := addr(i^.opnds[5]);
    end;
    l := i^.opnds[5].lts;
    o := l^.refs;
    if o = addr(i^.opnds[5]) then
      l^.refs := addr(i^.opnds[4])
    else begin
      while o^.link <> addr(i^.opnds[5]) do
        o := o^.link;
      o^.link := addr(i^.opnds[4]);
    end;
    t := i^.opnds[5];
    i^.opnds[5] := i^.opnds[4];
    i^.opnds[4] := t;
    i^.opnds[4].h.num := 4;
    i^.opnds[5].h.num := 5;
  end;
end;

{ find_open_slot - a cycle for i at or before slot (counted down,
  wrapping to the interval's end into the next iteration, it), with its
  unit free: the integer unit (0) for most, the floating units (1, 2)
  for floating ones; fp_control all three; the uncounted classes
  anywhere.  A floating multiply (or add, subtract, truncate) not
  setting the condition codes first looks, within the pairing budget,
  back over the cycles its share of the interval allows for a
  five-operand candidate (a multiply) to pair with in the other unit;
  the counts of paired and unpaired ones (oli_2e14 .. oli_2e20) kept.
  0x25A44A, 0x86E bytes: truncdi's last search does not step (kept). }

function find_open_slot(
    var i: instr_t;
    var slot: integer32;
    var iter: integer32): boolean; options(val_param); internal;
label
  10, 90, 99;
var
  s, it, lim: integer32;
begin
  s := slot;
  it := iter;
  if instruction_attributes[i.opc].class = class$fp_control then begin
    repeat
      if oli_sched[s, 1] = nil then
        if oli_sched[s, 0] = nil then
          if oli_sched[s, 2] = nil then
            goto 10;
      s := s - 1;
      if s <= 0 then begin
        s := s + oli_ii;
        it := it + 1;
      end;
    until s = slot;
    goto 90;
  end;
  if instruction_attributes[i.opc].class in oli_markers then
    goto 10;
  case i.opc of
    181: begin                          { muls }
      if not i.h.fp_ccs then
        if oli_fp_budget > 0 then
          if oli_2e20 > 0 then begin
            lim := s - (oli_ii * oli_2e20) div oli_n5s;
            if lim <= 0 then
              lim := lim + oli_ii;
            repeat
              if oli_sched[s, 1] = nil then begin
                if oli_sched[s, 2] <> nil then
                  if oli_5op[oli_sched[s, 2]^.num] then
                    if instruction_attributes[oli_sched[s, 2]^.opc].class = class$fp_single
                        then
                      if is_5op_candidate(oli_sched[s, 2]) then
                        goto 10;
              end;
              s := s - 1;
              if s <= 0 then begin
                s := s + oli_ii;
                it := it + 1;
              end;
            until s = lim;
            s := slot;
            it := iter;
          end;
      repeat
        if oli_sched[s, 1] = nil then
          if oli_sched[s, 2] = nil then begin
            if not i.h.fp_ccs then
              oli_2e18 := oli_2e18 + 1;
            goto 10;
          end;
        s := s - 1;
        if s <= 0 then begin
          s := s + oli_ii;
          it := it + 1;
        end;
      until s = slot;
      goto 90;
    end;
    184: begin                          { muld }
      if not i.h.fp_ccs then
        if oli_fp_budget > 0 then
          if oli_2e1c > 0 then begin
            lim := s - (oli_ii * oli_2e1c) div oli_n5d;
            if lim <= 0 then
              lim := lim + oli_ii;
            repeat
              if oli_sched[s, 1] = nil then begin
                if oli_sched[s, 2] <> nil then
                  if oli_5op[oli_sched[s, 2]^.num] then
                    if instruction_attributes[oli_sched[s, 2]^.opc].class = class$fp_single
                        then
                      if is_5op_candidate(oli_sched[s, 2]) then
                        goto 10;
              end;
              s := s - 1;
              if s <= 0 then begin
                s := s + oli_ii;
                it := it + 1;
              end;
            until s = lim;
            s := slot;
            it := iter;
          end;
      repeat
        if oli_sched[s, 1] = nil then
          if oli_sched[s, 2] = nil then begin
            if not i.h.fp_ccs then
              oli_2e14 := oli_2e14 + 1;
            goto 10;
          end;
        s := s - 1;
        if s <= 0 then begin
          s := s + oli_ii;
          it := it + 1;
        end;
      until s = slot;
      goto 90;
    end;
    154: begin                          { adds }
      if oli_5op[i.num] then
        if oli_fp_budget > 0 then
          if oli_2e18 > 0 then
            if is_5op_candidate(addr(i)) then begin
              lim := slot - (oli_ii * oli_2e18) div oli_nmuls;
              if lim <= 0 then
                lim := lim + oli_ii;
              repeat
                if oli_sched[s, 2] = nil then begin
                  if oli_sched[s, 1] <> nil then
                    if oli_sched[s, 1]^.opc = 181 then
                      if not oli_sched[s, 1]^.h.fp_ccs then
                        goto 10;
                end;
                s := s - 1;
                if s <= 0 then begin
                  s := s + oli_ii;
                  it := it + 1;
                end;
              until s = lim;
              s := slot;
              it := iter;
            end;
      repeat
        if oli_sched[s, 1] = nil then
          if oli_sched[s, 2] = nil then begin
            if oli_5op[i.num] then
              if is_5op_candidate(addr(i)) then
                oli_2e20 := oli_2e20 + 1;
            goto 10;
          end;
        s := s - 1;
        if s <= 0 then begin
          s := s + oli_ii;
          it := it + 1;
        end;
      until s = slot;
      goto 90;
    end;
    171: begin                          { addd }
      if oli_5op[i.num] then
        if oli_fp_budget > 0 then
          if oli_2e14 > 0 then
            if is_5op_candidate(addr(i)) then begin
              lim := slot - (oli_ii * oli_2e14) div oli_nmuld;
              if lim <= 0 then
                lim := lim + oli_ii;
              repeat
                if oli_sched[s, 2] = nil then begin
                  if oli_sched[s, 1] <> nil then
                    if oli_sched[s, 1]^.opc = 184 then
                      if not oli_sched[s, 1]^.h.fp_ccs then
                        goto 10;
                end;
                s := s - 1;
                if s <= 0 then begin
                  s := s + oli_ii;
                  it := it + 1;
                end;
              until s = lim;
              s := slot;
              it := iter;
            end;
      repeat
        if oli_sched[s, 1] = nil then
          if oli_sched[s, 2] = nil then begin
            if oli_5op[i.num] then
              if is_5op_candidate(addr(i)) then
                oli_2e1c := oli_2e1c + 1;
            goto 10;
          end;
        s := s - 1;
        if s <= 0 then begin
          s := s + oli_ii;
          it := it + 1;
        end;
      until s = slot;
      goto 90;
    end;
    155: begin                          { subs }
      if oli_5op[i.num] then
        if oli_fp_budget > 0 then
          if oli_2e18 > 0 then
            if is_5op_candidate(addr(i)) then begin
              lim := slot - (oli_ii * oli_2e18) div oli_nmuls;
              if lim <= 0 then
                lim := lim + oli_ii;
              repeat
                if oli_sched[s, 2] = nil then begin
                  if oli_sched[s, 1] <> nil then
                    if oli_sched[s, 1]^.opc = 181 then
                      if not oli_sched[s, 1]^.h.fp_ccs then
                        goto 10;
                end;
                s := s - 1;
                if s <= 0 then begin
                  s := s + oli_ii;
                  it := it + 1;
                end;
              until s = lim;
              s := slot;
              it := iter;
            end;
      repeat
        if oli_sched[s, 1] = nil then
          if oli_sched[s, 2] = nil then begin
            if oli_5op[i.num] then
              if is_5op_candidate(addr(i)) then
                oli_2e20 := oli_2e20 + 1;
            goto 10;
          end;
        s := s - 1;
        if s <= 0 then begin
          s := s + oli_ii;
          it := it + 1;
        end;
      until s = slot;
      goto 90;
    end;
    172: begin                          { subd }
      if oli_5op[i.num] then
        if oli_fp_budget > 0 then
          if oli_2e14 > 0 then
            if is_5op_candidate(addr(i)) then begin
              lim := slot - (oli_ii * oli_2e14) div oli_nmuld;
              if lim <= 0 then
                lim := lim + oli_ii;
              repeat
                if oli_sched[s, 2] = nil then begin
                  if oli_sched[s, 1] <> nil then
                    if oli_sched[s, 1]^.opc = 184 then
                      if not oli_sched[s, 1]^.h.fp_ccs then
                        goto 10;
                end;
                s := s - 1;
                if s <= 0 then begin
                  s := s + oli_ii;
                  it := it + 1;
                end;
              until s = lim;
              s := slot;
              it := iter;
            end;
      repeat
        if oli_sched[s, 1] = nil then
          if oli_sched[s, 2] = nil then begin
            if oli_5op[i.num] then
              if is_5op_candidate(addr(i)) then
                oli_2e1c := oli_2e1c + 1;
            goto 10;
          end;
        s := s - 1;
        if s <= 0 then begin
          s := s + oli_ii;
          it := it + 1;
        end;
      until s = slot;
      goto 90;
    end;
    152: begin                          { truncsi }
      if oli_fp_budget > 0 then
        if oli_2e18 > 0 then begin
          lim := s - (oli_ii * oli_2e18) div oli_nmuls;
          if lim <= 0 then
            lim := lim + oli_ii;
          repeat
            if oli_sched[s, 2] = nil then begin
              if oli_sched[s, 1] <> nil then
                if oli_sched[s, 1]^.opc = 181 then
                  if not oli_sched[s, 1]^.h.fp_ccs then
                    goto 10;
            end;
            s := s - 1;
            if s <= 0 then begin
              s := s + oli_ii;
              it := it + 1;
            end;
          until s = lim;
          s := slot;
          it := iter;
        end;
      repeat
        if oli_sched[s, 1] = nil then
          if oli_sched[s, 2] = nil then begin
            oli_2e20 := oli_2e20 + 1;
            goto 10;
          end;
        s := s - 1;
        if s <= 0 then begin
          s := s + oli_ii;
          it := it + 1;
        end;
      until s = slot;
      goto 90;
    end;
    169: begin                          { truncdi }
      if oli_fp_budget > 0 then
        if oli_2e14 > 0 then begin
          lim := s - (oli_ii * oli_2e14) div oli_nmuld;
          if lim <= 0 then
            lim := lim + oli_ii;
          repeat
            if oli_sched[s, 2] = nil then begin
              if oli_sched[s, 1] <> nil then
                if oli_sched[s, 1]^.opc = 184 then
                  if not oli_sched[s, 1]^.h.fp_ccs then
                    goto 10;
            end;
            s := s - 1;
            if s <= 0 then begin
              s := s + oli_ii;
              it := it + 1;
            end;
          until s = lim;
          s := slot;
          it := iter;
        end;
      repeat
        if oli_sched[s, 1] = nil then
          if oli_sched[s, 2] = nil then begin
            oli_2e1c := oli_2e1c + 1;
            goto 10;
          end;
        if s <= 0 then begin
          s := s + oli_ii;
          it := it + 1;
        end;
      until s = slot;
      goto 90;
    end;
    otherwise
      if instruction_attributes[i.opc].class in
          [class$fp_double, class$immediate, class$fp_single] then begin
        repeat
          if oli_sched[s, 2] = nil then
            if oli_sched[s, 1] = nil then
              goto 10;
          s := s - 1;
          if s <= 0 then begin
            s := s + oli_ii;
            it := it + 1;
          end;
        until s = slot;
      end
      else
        repeat
          if oli_sched[s, 0] = nil then
            goto 10;
          s := s - 1;
          if s <= 0 then begin
            s := s + oli_ii;
            it := it + 1;
          end;
        until s = slot;
  end;
90:
  find_open_slot := false;
  goto 99;
10:
  slot := s;
  iter := it;
  find_open_slot := true;
99:
end;

{ schedule_instr - i put in cycle slot of iteration iter: in the units
  its interaction class uses (an uncounted one on the cycle's list,
  column 3, from oli_unodes); a floating pair completed counts against
  the budget (oli_paired the partner); its cycle and iteration noted;
  the segments it reads and the readers its intend-to-modify writes
  wait for released.  0x25ACB8, 0x224 bytes. }

procedure schedule_instr(
    i: instr_ptr_t;
    slot: integer32;
    iter: integer32); options(val_param); internal;
var
  two: boolean;
  n: integer32;
  j: instr_ptr_t;
  r: opnd_ptr_t;
  t: lts_ptr_t;
begin
  two := false;
  if instruction_attributes[i^.opc].interaction in [1, 4..16] then
    oli_sched[slot, 0] := i;
  if instruction_attributes[i^.opc].interaction in [2, 11, 13] then begin
    oli_sched[slot, 2] := i;
    two := true;
  end;
  if instruction_attributes[i^.opc].interaction in [3, 11, 13] then begin
    oli_sched[slot, 1] := i;
    two := true;
  end;
  if instruction_attributes[i^.opc].class in oli_markers then begin
    n := oli_nunodes;
    oli_nunodes := oli_nunodes + 1;
    oli_unodes[n].next := oli_qnode_ptr_t(oli_sched[slot, 3]);
    oli_sched[slot, 3] := instr_ptr_t(addr(oli_unodes[n]));
    oli_unodes[n].instr := i;
  end;
  if two then
    if oli_sched[slot, 1] <> oli_sched[slot, 2] then
      if oli_sched[slot, 2] <> nil then
        if oli_sched[slot, 1] <> nil then begin
          j := oli_sched[slot, 2];
          oli_paired[j^.num] := true;
          oli_fp_budget := oli_fp_budget - 1;
          if j = i then
            if j^.opc = 154 then
              oli_2e18 := oli_2e18 - 1
            else
              oli_2e14 := oli_2e14 - 1
          else if j^.opc = 154 then
            oli_2e20 := oli_2e20 - 1
          else
            oli_2e1c := oli_2e1c - 1;
        end;
  oli_slot[i^.num] := slot;
  oli_iter[i^.num] := iter;
  for n := 1 to i^.h.nopnds do
    with i^.opnds[n]: o do begin
      if o.h.read then
        if o.h.kind in [operand$ip_reg..operand$well_behaved_memory] then
          decrement_lenable_count(o.lts);
      if o.h.intend_to_modify then begin
        t := o.lts;
        r := t^.refs;
        if not t^.f2.exposed then
          r := r^.link;
        while r <> nil do begin
          if r^.h.read and then not r^.h.intend_to_modify then
            decrement_ienable_count(utils_ins_$operands_instruction(r));
          r := r^.link;
        end;
      end;
    end;
end;

{ find_data_flow_constraints - the latest cycle (slot, iteration iter)
  i can be put in, counting back from the readers already scheduled:
  for a value it writes, each reader's cycle less the delays (one less
  again unless either is of an uncounted class); for a register it
  reads that a later instruction intends to modify, that instruction's
  cycle (less one, likewise).  0x25AEDC, 0x250 bytes. }

procedure find_data_flow_constraints(
    i: instr_ptr_t;
    var slot: integer32;
    var iter: integer32); options(val_param); internal;
var
  k: integer32;
  r: opnd_ptr_t;
  j: instr_ptr_t;
  d, it: integer32;
begin
  slot := oli_ii;
  iter := 1;
  for k := 1 to i^.h.nopnds do
    if i^.opnds[k].h.rrp * [rrp$modify, rrp$write] <> [] then begin
      r := i^.opnds[k].lts^.refs^.link;
      while r <> nil do begin
        j := utils_ins_$operands_instruction(r);
        d := i^.opnds[k].h.b2_3_0 + r^.h.b2_3_0;
        it := oli_iter[j^.num];
        if (instruction_attributes[j^.opc].class in oli_markers) or else
            (instruction_attributes[i^.opc].class in oli_markers) then
          d := oli_slot[j^.num] - d
        else
          d := oli_slot[j^.num] - 1 - d;
        while d <= 0 do begin
          d := d + oli_ii;
          it := it + 1;
        end;
        if it > iter then begin
          iter := it;
          slot := d;
        end
        else if d < slot then
          slot := d;
        r := r^.link;
      end;
    end
    else if i^.opnds[k].h.kind in [operand$ip_reg..
        operand$well_behaved_memory] then
      if i^.opnds[k].h.read and then not i^.opnds[k].h.intend_to_modify then begin
        r := i^.opnds[k].lts^.refs^.link;
        while r <> nil do begin
          if r^.h.intend_to_modify then begin
            j := utils_ins_$operands_instruction(r);
            if (instruction_attributes[j^.opc].class in oli_markers) or else
                (instruction_attributes[i^.opc].class in oli_markers) then begin
              if oli_iter[j^.num] > iter then begin
                iter := oli_iter[j^.num];
                slot := oli_slot[j^.num];
              end
              else if oli_slot[j^.num] < slot then
                slot := oli_slot[j^.num];
            end
            else begin
              if oli_iter[j^.num] > iter then begin
                iter := oli_iter[j^.num];
                slot := oli_slot[j^.num] - 1;
                if slot <= 0 then begin
                  slot := slot + oli_ii;
                  iter := iter + 1;
                end;
              end
              else if oli_slot[j^.num] < slot then begin
                slot := oli_slot[j^.num] - 1;
                if slot <= 0 then begin
                  slot := slot + oli_ii;
                  iter := iter + 1;
                end;
              end;
            end;
          end;
          r := r^.link;
        end;
      end;
end;

{ ticks_to_most_remote_consumer - the cycles from where the value of
  segment s (defined by operand o, nil for a value live into the loop)
  is made to its last use in the schedule: for a first segment in the
  block whose live range is exposed at the head through a join (not
  when all) the time to the join plus, for an intend-to-modify chain,
  from there on; else the furthest reader, following chains of
  intend-to-modify readers and the five-operand pairs' results.
  0x25B12C, 0x2CE bytes: m$mis$lll the products. }

function ticks_to_most_remote_consumer(
    i: instr_ptr_t;
    o: opnd_ptr_t;
    s: lts_ptr_t;
    all: boolean): integer32; options(val_param); internal;
label
  20, 30, 99;
var
  it, d, sl, best, t: integer32;
  j: instr_ptr_t;
  u: lts_ptr_t;
  r: opnd_ptr_t;
  q: opnd_ptr_t;
  k: integer32;
begin
  if o = nil then begin
    sl := 0;
    it := 1;
  end
  else begin
    j := utils_ins_$operands_instruction(o);
    sl := oli_slot[j^.num];
    it := oli_iter[j^.num];
  end;
  if s^.f2.first_in_bb then begin
    u := s;
    while (u^.next <> nil) and then (u^.next^.bb = s^.bb) and then
        not u^.f2.exposed do
      u := u^.next;
    if not all and then u^.f2.exposed then begin
      q := u^.refs;
      j := utils_ins_$operands_instruction(q);
      if instruction_attributes[j^.opc].class <> class$join_bp then begin
        ticks_to_most_remote_consumer := oli_ii * oli_iters;
        goto 99;
      end;
      with j^ do
        d := oli_ii - sl + (oli_iters - it) * oli_ii + oli_slot[num]
            + (oli_iter[num] - 1) * oli_ii;
      if q^.h.intend_to_modify and then (j <> i) then
        d := ticks_to_most_remote_consumer(i, addr(j^.opnds[2]),
            j^.opnds[2].lts, all) + d;
      ticks_to_most_remote_consumer := d;
    end
    else
      ticks_to_most_remote_consumer := oli_ii - sl + (oli_iters - it) * oli_ii;
    goto 99;
  end;
  if o = nil then
    r := s^.refs
  else
    r := o^.link;
  best := 0;
  while r <> nil do begin
    j := utils_ins_$operands_instruction(r);
    with j^ do
      d := oli_slot[num] - sl + (oli_iter[num] - it) * oli_ii;
    if r^.h.intend_to_modify and then (j <> i) then begin
      for k := j^.h.nopnds downto 1 do
        if j^.opnds[k].h.kind in [operand$ip_reg..
            operand$well_behaved_memory] then
          if j^.opnds[k].lts^.lr = r^.lts^.lr then begin
            t := ticks_to_most_remote_consumer(i, addr(j^.opnds[k]),
                j^.opnds[k].lts, all) + d;
            goto 20;
          end;
    end
    else if oli_paired[j^.num] then
      case j^.opc of
        155, 154: begin                 { subs, adds }
          t := ticks_to_most_remote_consumer(i, addr(j^.opnds[3]),
              j^.opnds[3].lts, all) + d;
          goto 20;
        end;
        172, 171: begin                 { subd, addd }
          if r^.h.num = 2 then
            t := ticks_to_most_remote_consumer(i, addr(j^.opnds[3]),
                j^.opnds[3].lts, all) + d
          else
            t := ticks_to_most_remote_consumer(i, addr(j^.opnds[6]),
                j^.opnds[6].lts, all) + d;
          goto 20;
        end;
        152, 169:                       { truncsi, truncdi }
          if best < d then
            best := d;
        otherwise
      end
    else if best < d then
      best := d;
    goto 30;
20:
    if best < t then
      best := t;
30:
    r := r^.link;
  end;
  ticks_to_most_remote_consumer := best;
99:
end;

{ schedule - the loop's modulo schedule at the current interval:
  the branch put in the interval's last cycle of iteration 1, the
  final segments released, then each enabled instruction (highest
  first) put in the latest open cycle its consumers allow, moved back
  further while an instruction already in a cycle its interaction
  distances reach (tm_utils_$minimum_distance; forward distances first,
  then backward) needs more room, unless that moved it before its
  constraints' cycle in an earlier iteration; the list built and the
  iterations renumbered.  False when an instruction finds no cycle.
  0x25B3FA, 0x2B6 bytes. }

function schedule: boolean; internal;
label
  50, 60, 70, 98, 99;
var
  fw, bk: integer32;
  i: instr_ptr_t;
  s: lts_ptr_t;
  c, cyc, di, it, sl, ds: integer32;
  m: integer32;
  t: lts_ptr_t;
  done: boolean;
  d: integer32;
  u: 0..3;
  ok: boolean;
begin
  init_sched;
  assign_enable_counts(oli_bb);
  schedule_instr(oli_branch, oli_ii - 1, 1);
  s := oli_bb^.finals;
  while s <> nil do begin
    t := s;
    decrement_lenable_count(t);
    s := s^.next_final;
  end;
  i := dequeue_enabled_instruction;
  while i <> nil do begin
    find_data_flow_constraints(i, ds, di);
    sl := ds;
    it := di;
    if not find_open_slot(i^, sl, it) then
      goto 98;
    bk := tm_utils_$interaction_distance_backward(i);
    fw := tm_utils_$interaction_distance_forward(i);
    done := false;
    repeat
      if fw > 0 then
        for c := fw downto 1 do begin
          cyc := sl + c;
          if cyc > oli_ii then
            cyc := cyc - oli_ii;
          m := 0;
          for u := 0 to 3 do
            if oli_sched[cyc, u] <> nil then
              if u <> 3 then begin
                d := tm_utils_$minimum_distance(i^, oli_sched[cyc, u]);
                if m < d then
                  m := d;
              end;
          if m >= oli_ii then
            goto 70;
          if m > c then begin
            d := cyc - m;
            if d <= 0 then begin
              d := d + oli_ii;
              it := it + 1;
            end;
            sl := d;
            ok := find_open_slot(i^, sl, it);
            goto 50;
          end;
        end;
      if bk > 0 then begin
        for c := 1 to bk do begin
          cyc := sl - c;
          if cyc <= 0 then
            cyc := cyc + oli_ii;
          m := 0;
          for u := 0 to 3 do
            if oli_sched[cyc, u] <> nil then
              if u <> 3 then begin
                d := tm_utils_$minimum_distance(i^, oli_sched[cyc, u]);
                if m < d then
                  m := d;
              end;
          if m >= oli_ii then
            goto 70;
          if m > c then begin
            d := cyc - m;
            if d <= 0 then begin
              d := d + oli_ii;
              it := it + 1;
            end;
            sl := d;
            ok := find_open_slot(i^, sl, it);
            goto 50;
          end;
        end;
        done := true;
      end
      else
        done := true;
      goto 60;
50:
      if not ok then
        goto 98;
      if it < di then
        if ds >= sl then begin
          sl := ds;
          it := di;
          goto 70;
        end;
60:
    until done;
70:
    schedule_instr(i, sl, it);
    if oli_iters < it then
      oli_iters := it;
    i := dequeue_enabled_instruction;
  end;
  schedule := true;
  build_sched_array;
  reverse_iteration_numbers;
  oli_niters := oli_iters;
  goto 99;
98:
  schedule := false;
99:
end;

{ excess_register_pressure - the schedule needs more registers than
  there are: the values live in each cycle of the overlapped iterations
  (integer and floating: registers exposed at the head, then each
  scheduled write adds one and the last read of a segment, unless it
  is read later in the schedule, takes one off), folded onto the
  interval's cycles, the largest of each with the values live around
  the loop beyond 24 integer or 64 floating.  0x25B6B0, 0x3AC bytes:
  the table's size is a word product of the interval's and the
  iterations' low words (pattern 129); the last loop repeats its search
  once for each cycle (kept). }

function excess_register_pressure: boolean; internal;
label
  99;
var
  tab: oli_live_ptr_t;
  c, n, k, ip_in, row, fp_in: integer32;
  m, ip, fp, x: integer32;
  i, j: instr_ptr_t;
  s: lts_ptr_t;
  r: opnd_ptr_t;
begin
  tab := mrh_$alloc(oli_heap, oli_ii * oli_niters * 8);
  tab^[0].ip := 0;
  tab^[0].fp := 0;
  ip_in := 0;
  fp_in := 0;
  s := oli_bb^.exposed;
  while s <> nil do begin
    if s^.refs^.h.kind in [operand$ip_reg, operand$ip_reg_physical] then
      if s^.f2.first_in_bb then
        ip_in := ip_in + 1
      else
        tab^[0].ip := tab^[0].ip + 1
    else if s^.refs^.h.kind in [operand$fp_reg, operand$fp_reg_pair,
        operand$fp_reg_physical, operand$fp_reg_pair_physical,
        operand$fp_reg_like, operand$fp_reg_pair_like] then
      if s^.f2.first_in_bb then
        fp_in := fp_in + 1
      else
        tab^[0].fp := tab^[0].fp + 1;
    s := s^.next_exposed;
  end;
  n := 1;
  for c := 1 to oli_ii * oli_niters - 1 do begin
    tab^[c] := tab^[c - 1];
    while n <= oli_nsched do begin
      i := oli_sched_list[n];
      if (oli_iter[i^.num] - 1) * oli_ii + oli_slot[i^.num] <> c then
        exit;
      for k := 1 to i^.h.nopnds do
        with i^.opnds[k]: o do begin
          if o.h.write then begin
            if o.h.kind in [operand$ip_reg, operand$ip_reg_physical] then
              tab^[c].ip := tab^[c].ip + 1
            else if o.h.kind in [operand$fp_reg, operand$fp_reg_pair,
                operand$fp_reg_physical, operand$fp_reg_pair_physical,
                operand$fp_reg_like, operand$fp_reg_pair_like] then
              tab^[c].fp := tab^[c].fp + 1;
          end
          else if o.h.kind in [operand$ip_reg..operand$well_behaved_memory]
              then
            if o.h.read and then not o.h.intend_to_modify then begin
              s := o.lts;
              if not s^.f2.first_in_bb then
                if not (rrp$modify in s^.rrp) then begin
                  if s^.f2.exposed then
                    r := s^.refs
                  else
                    r := s^.refs^.link;
                  while r <> nil do begin
                    j := utils_ins_$operands_instruction(r);
                    if oli_iter[j^.num] > oli_iter[i^.num] then
                      goto 99;
                    if oli_iter[j^.num] = oli_iter[i^.num] then
                      if oli_slot[j^.num] > oli_slot[i^.num] then
                        goto 99;
                    r := r^.link;
                  end;
                  if o.h.kind in [operand$ip_reg, operand$ip_reg_physical]
                      then
                    tab^[c].ip := tab^[c].ip - 1
                  else if o.h.kind in [operand$fp_reg, operand$fp_reg_pair,
                      operand$fp_reg_physical, operand$fp_reg_pair_physical,
                      operand$fp_reg_like, operand$fp_reg_pair_like] then
                    tab^[c].fp := tab^[c].fp - 1;
                end;
            end;
      99:
        end;
      n := n + 1;
    end;
  end;
  for row := 0 to oli_ii - 1 do
    for m := 1 to oli_niters - 1 do begin
      tab^[row].ip := tab^[row].ip + tab^[m * oli_ii + row].ip;
      tab^[row].fp := tab^[row].fp + tab^[m * oli_ii + row].fp;
    end;
  excess_register_pressure := false;
  for row := 0 to oli_ii - 1 do begin
    ip := 0;
    fp := 0;
    for x := 0 to oli_ii - 1 do begin
      if ip < tab^[x].ip then
        ip := tab^[x].ip;
      if fp < tab^[x].fp then
        fp := tab^[x].fp;
    end;
    fp := fp + fp_in;
    ip := ip + ip_in;
    if (fp > 64) or else (ip > 24) then begin
      excess_register_pressure := true;
      exit;
    end;
  end;
end;

{ int_const_in_fp_reg - a floating register holding the integer v: one
  made earlier (oli_fp_consts, by value) or a new one, an add of v to
  the zero register and an mtfp of it at the prologue's end.  0x25BA5C,
  0x1AC bytes. }

function int_const_in_fp_reg(
    v: integer32): lr_ptr_t; options(val_param); internal;
label
  99;
var
  p, n: oli_fpconst_ptr_t;
  i: instr_ptr_t;
  nlr: lr_ptr_t;
  k: integer32;
  q: oli_fpconst_ptr_t;
begin
  q := oli_fp_consts;
  if (q = nil) or else ((q <> nil) and then (v < q^.value)) then
    p := nil
  else begin
    p := q;
    if v = p^.value then begin
      int_const_in_fp_reg := p^.lr;
      goto 99;
    end;
    while (p^.next <> nil) and then (v > p^.next^.value) do
      p := p^.next;
    if p^.next <> nil then
      if p^.next^.value = v then begin
        int_const_in_fp_reg := p^.next^.lr;
        goto 99;
      end;
  end;
  n := mrh_$alloc(oli_heap, 12);
  if p = nil then begin
    n^.next := oli_fp_consts;
    oli_fp_consts := n;
  end
  else begin
    n^.next := p^.next;
    p^.next := n;
  end;
  n^.value := v;
  i := add_instr_end_of_prolog_inits(79);       { add }
  for k := 1 to i^.h.nopnds do
    i^.opnds[k].h.num := k;
  with i^.opnds[1] do begin
    value := v;
    h.rrp := [rrp$read];
    h.kind := operand$immediate;
    link := nil;
    h.bytes := 4;
    h.count := 0;
  end;
  with i^.opnds[2] do begin
    value := lir_main_c4c;
    h.rrp := [rrp$read];
    h.kind := operand$ip_reg_like;
  end;
  with i^.opnds[3] do begin
    nlr := lir_$new_live_range_for_kind(1);
    ptr := nlr;
    h.rrp := [rrp$write];
    h.kind := operand$ip_reg;
  end;
  i := add_instr_end_of_prolog_inits(126);      { mtfp }
  with i^.opnds[1] do begin
    h.num := 1;
    ptr := nlr;
    h.rrp := [rrp$read];
    h.kind := operand$ip_reg;
  end;
  with i^.opnds[2] do begin
    h.num := 2;
    nlr := lir_$new_live_range_for_kind(2);
    ptr := nlr;
    h.rrp := [rrp$write];
    h.kind := operand$fp_reg;
  end;
  n^.lr := nlr;
  int_const_in_fp_reg := nlr;
99:
end;

{ operand_gets_materialized_value - operand o (cleared) made the value
  v describes, for register file rclass: a live range (kind 1), a
  constant (3: an immediate if encodable as operand pos of an opc
  instruction, else a register made at the head of bb; in a floating
  register, int_const_in_fp_reg's), or a copy of an operand (2, its
  number kept).  0x25BC08, 0x16E bytes: pos is a longword passed on as
  its low word. }

procedure operand_gets_materialized_value(
    o: opnd_ptr_t;
    v: oli_mval_ptr_t;
    rclass: integer;
    opc: opc$w_t;
    pos: integer32;
    bb: bb_ptr_t); options(val_param); internal;
var
  op: opnd_ptr_t;
  e: iv_expr_ptr_t;
  value: integer32;
  lr: lr_ptr_t;
  kind, n: integer;
begin
  zero(o, 12);
  case v^.kind of
    1: begin
      o^.ptr := v^.ptr;
      o^.h.rrp := [rrp$read];
      opnd_bytes_ptr_t(o)^.b3 := (opnd_bytes_ptr_t(o)^.b3 & 16#E0) ! rclass;
    end;
    3:
      if rclass = 1 then begin
        e := iv_utils_$create_value_expression(v^.value);
        e := iv_utils_$canonicalize_expression(e);
        e := iv_utils_$elaborate_expression(e, rclass, opc, pos);
        iv_utils_$live_range_from_elaborated_expression(e, bb, lr, value,
            op, kind);
        iv_utils_$delete_expression(e);
        if kind = 3 then begin
          o^.h.rrp := [rrp$read];
          o^.h.kind := operand$immediate;
          o^.value := value;
          o^.link := nil;
          o^.h.bytes := 4;
          o^.h.count := 0;
        end
        else if kind = 1 then begin
          o^.h.rrp := [rrp$read];
          o^.ptr := lr;
          opnd_bytes_ptr_t(o)^.b3 := (opnd_bytes_ptr_t(o)^.b3 & 16#E0) ! rclass;
        end
        else
          bug_check('\\OLI\OPERAND_GETS_MATERIALIZED_VALUE --- Can''t handle this return kind.%$');
      end
      else if rclass = 2 then begin
        o^.h.rrp := [rrp$read];
        o^.ptr := int_const_in_fp_reg(v^.value);
        opnd_bytes_ptr_t(o)^.b3 := (opnd_bytes_ptr_t(o)^.b3 & 16#E0) ! rclass;
      end;
    2: begin
      n := o^.h.num;
      o^ := opnd_ptr_t(v^.ptr)^;
      o^.h.num := n;
    end;
    otherwise
  end;
end;

{ exposed_at - lr has an exposed segment in bb.  0x25BDC0, 0x42 bytes:
  global (A5), its parameters by address; nothing calls it. }

function exposed_at(
    var bb: bb_ptr_t;
    var lr: lr_ptr_t): boolean;
var
  s: lts_ptr_t;
begin
  s := bb^.exposed;
  while s <> nil do begin
    if s^.lr = lr then begin
      exposed_at := true;
      return;
    end;
    s := s^.next_exposed;
  end;
  exposed_at := false;
end;

{ consumed_in_downstream_bb - lr's final segment in bb reaches an
  exposed segment in another block.  0x25BE02, 0x66 bytes: global,
  nothing calls it; when the final segment reaches none outside bb the
  result is not set (D0 holds bb's address; kept). }

function consumed_in_downstream_bb(
    var lr: lr_ptr_t;
    var bb: bb_ptr_t): boolean;
label
  99;
var
  s: lts_ptr_t;
begin
  s := bb^.finals;
  while s <> nil do begin
    if s^.lr = lr then
      exit;
    s := s^.next_final;
  end;
  if s = nil then begin
    consumed_in_downstream_bb := false;
    goto 99;
  end;
  s := s^.l28;
  while s <> nil do begin
    if s^.bb <> bb then begin
      consumed_in_downstream_bb := true;
      goto 99;
    end;
    s := s^.l28;
  end;
99:
end;

{ get_materialized_in_re_duction_lr - the live range that holds, in
  iteration it of the prologue, the value an operand o reads from a
  previous iteration (o's segment, or the join's input it comes from):
  for a reduction, its live range in iteration 0, else the zero of its
  register file (the pair's other half from new's operands); for an
  induction variable, its record's live range for it, else a new one
  computed by an add of the adjustment to the previous one at the
  prologue's end.  0x25BE68, 0x258 bytes: the paths that find nothing
  return what A0 holds (kept unset). }

function get_materialized_in_re_duction_lr(
    o: opnd_ptr_t;
    it: integer32;
    new: instr_ptr_t): lr_ptr_t; options(val_param); internal;
label
  99;
var
  tmp: opnd_t;
  s, e: lts_ptr_t;
  l, r: oli_red_ptr_t;
  p: oli_ivadj_ptr_t;
  kind: integer;
  nlr: lr_ptr_t;
  opc: integer;
  j, i: instr_ptr_t;
  k: integer32;
begin
  s := o^.lts;
  if s^.f2.exposed then
    e := s
  else
    e := utils_ins_$operands_instruction(s^.refs)^.opnds[1].lts;
  l := oli_red_ptr_t(e^.l24);
  if l = nil then begin
    get_materialized_in_re_duction_lr := e^.lr;
    goto 99;
  end;
  if l^.h.kind = 5 then begin
    if it = 0 then begin
      r := oli_reductions;
      while (r <> nil) and then (r^.lr <> s^.lr) do
        r := r^.next;
      get_materialized_in_re_duction_lr := r^.lr;
    end
    else if rrp$ip_reg in e^.rrp then begin
      if rrp$intend_to_modify in s^.rrp then
        get_materialized_in_re_duction_lr := get_ip_zero
      else
        get_materialized_in_re_duction_lr := nil;
    end
    else if rrp$fp_reg_even_only in e^.rrp then
      get_materialized_in_re_duction_lr := get_dp_zero
    else if rrp$fp_reg_odd_only in e^.rrp then begin
      j := utils_ins_$operands_instruction(o);
      for k := 1 to o^.h.num do
        if j^.opnds[k].lts^.lr = o^.lts^.lr^.mate then begin
          get_materialized_in_re_duction_lr :=
              lr_ptr_t(new^.opnds[k].ptr)^.mate;
          goto 99;
        end;
    end
    else if rrp$fp_reg in e^.rrp then
      get_materialized_in_re_duction_lr := get_sp_zero;
    goto 99;
  end;
  p := oli_ivadjs;
  while (p <> nil) and then (p^.lts <> e) do
    p := p^.next;
  if p = nil then
    bug_check('oli.get_incremented_induction_lr: couldn''t find exposed induction lts.%$');
  if p^.it = it then begin
    get_materialized_in_re_duction_lr := p^.lr;
    goto 99;
  end;
  kind := ord(e^.refs^.h.kind);
  if kind = 1 then
    opc := 79                           { add }
  else
    opc := 137;                         { addi }
  operand_gets_materialized_value(addr(tmp), addr(p^.mv), kind, opc, 1,
      oli_prolog_bb);
  i := add_instr_end_of_prolog_inits(opc);
  i^.num := 0;
  for k := 1 to i^.h.nopnds do
    i^.opnds[k].h.num := k;
  i^.opnds[1] := tmp;
  i^.opnds[1].h.num := 1;
  with i^.opnds[2] do begin
    ptr := p^.lr;
    h.rrp := [rrp$read];
    h.kind := e^.refs^.h.kind;
  end;
  with i^.opnds[3] do begin
    h.kind := e^.refs^.h.kind;
    nlr := lir_$new_live_range_for_kind(ord(h.kind));
    ptr := nlr;
    bv_$make_live_range_complex(oli_rtn^, nlr);
    h.rrp := [rrp$write];
  end;
  p^.lr := nlr;
  p^.it := it;
  get_materialized_in_re_duction_lr := nlr;
99:
end;

{ build_bookkeeping_structures - the tables the pipelined loop is built
  with, from the bookkeeping heap: two of a longword by iteration
  (oli_tails, oli_epilog), one by instruction number (oli_copies, cleared),
  each reduction's partial sums (iterations by iterations), one of two
  longwords by iteration (oli_exposed, cleared); oli_span the
  instructions' sequence numbers' span.  0x25C108, 0x122 bytes: the
  sizes word products of the counts' low words (pattern 129). }

procedure build_bookkeeping_structures; internal;
var
  k: integer32;
  r: oli_red_ptr_t;
begin
  oli_tails := mrh_$alloc(oli_heap, oli_niters * 4);
  oli_epilog := mrh_$alloc(oli_heap, oli_niters * 4);
  oli_copies := mrh_$alloc(oli_heap, 800);
  for k := 1 to 200 do
    oli_copies^[k - 1] := nil;
  r := oli_reductions;
  oli_span := ((oli_niters - 1) * (oli_niters - 2)) div 2 + oli_iters
      + oli_niters - 1;
  while r <> nil do begin
    r^.sums := mrh_$alloc(oli_heap, oli_iters * oli_niters * 4);
    r := r^.next;
  end;
  oli_exposed := mrh_$alloc(oli_heap, oli_niters * 2 * 4);
  for k := 0 to oli_niters * 2 - 1 do
    oli_exposed^[k] := nil;
end;

{ build_fan_in_seq_instr - with more than one memory live range exposed
  at the loop's head (not first in the block), an mmt_seq as the
  prologue block's only instruction that reads them all and writes a
  new memory live range (oli_mem_lr); it becomes the prologue's last
  initialization when there is none.  0x25C22A, 0x1C8 bytes: global
  (A5) though only build_pipelined_loop calls it; the instruction from
  lir_main_heap (44 + 12n bytes), its flags from the opcode's
  attributes as lir does. }

procedure build_fan_in_seq_instr;
var
  n, k: integer32;
  size: integer32;
  s: lts_ptr_t;
  i: instr_ptr_t;
begin
  n := 1;
  s := oli_bb^.exposed;
  while s <> nil do begin
    if not s^.f2.first_in_bb then
      if s^.refs^.h.kind in [operand$argument_block_memory..
          operand$well_behaved_memory] then
        n := n + 1;
    s := s^.next_exposed;
  end;
  if n <= 1 then
    return;
  size := n * 12 + 44;
  i := mrh_$alloc(oli_heap_ptr_t(lir_main_heap)^, size);
  i^.opc := 202;                        { mmt_seq }
  with i^: q do begin
    integer32_ptr_t(addr(q))^ := 16#4000;
    q.h.nopnds := n;
    q.h.preference := instruction_attributes[202].b6_0;
    q.h.may_generate_an_exception := instruction_attributes[202].b11_7;
    q.h.b0_1 := oli_bb^.first^.h.b0_1;
    q.l32 := oli_bb^.first^.l32;
    q.bb := oli_prolog_bb;
  end;
  k := 1;
  s := oli_bb^.exposed;
  while s <> nil do begin
    if not s^.f2.first_in_bb then
      if s^.refs^.h.kind in [operand$argument_block_memory..
          operand$well_behaved_memory] then begin
        with i^.opnds[k]: op do begin
          op.ptr := s^.lr;
          op.h.rrp := [rrp$read];
          op.h.kind := operand$inscrutable_memory;
          op.h.num := k;
        end;
        k := k + 1;
      end;
    s := s^.next_exposed;
  end;
  oli_mem_lr := lir_$new_live_range;
  bv_$make_live_range_complex(oli_rtn^, oli_mem_lr);
  with i^.opnds[k]: o do begin
    o.ptr := oli_mem_lr;
    o.h.rrp := [rrp$write];
    o.h.kind := operand$inscrutable_memory;
    o.h.num := k;
  end;
  oli_mem_lr^.rrp := oli_mem_lr^.rrp + [rrp$write];
  oli_prolog_bb^.first := i;
  oli_prolog_bb^.last := i;
  i^.next := nil;
  i^.prev := nil;
  if oli_prolog_last = nil then
    oli_prolog_last := i;
end;

{ build_fan_out_seq_instrs - with oli_mem_lr and more than one memory
  live range final in the loop (not exposed), an mmt_seq as each tail
  block's only instruction (numbered -32768), reading oli_mem_lr and
  writing them all.  0x25C3F2, 0x1DC bytes: global, as the fan in. }

procedure build_fan_out_seq_instrs;
var
  n, k, m, size: integer32;
  s: lts_ptr_t;
  i: instr_ptr_t;
begin
  if oli_mem_lr = nil then
    return;
  n := 1;
  s := oli_bb^.finals;
  while s <> nil do begin
    if not s^.f2.exposed then
      if s^.refs^.h.kind in [operand$argument_block_memory..
          operand$well_behaved_memory] then
        n := n + 1;
    s := s^.next_final;
  end;
  if n <= 1 then
    return;
  size := n * 12 + 44;
  for k := 1 to oli_niters do begin
    i := mrh_$alloc(oli_heap_ptr_t(lir_main_heap)^, size);
    utils_$set_instruction_opcode(i, 202);      { mmt_seq }
    i^.num := -32768;
    integer32_ptr_t(i)^ := 16#4000;
    i^.h.nopnds := n;
    i^.h.preference := instruction_attributes[202].b6_0;
    i^.h.may_generate_an_exception := instruction_attributes[202].b11_7;
    i^.h.b0_1 := oli_bb^.last^.h.b0_1;
    i^.l32 := oli_bb^.last^.l32;
    i^.bb := oli_tails^[k - 1];
    i^.opnds[1].ptr := oli_mem_lr;
    i^.opnds[1].h.rrp := [rrp$read];
    i^.opnds[1].h.kind := operand$inscrutable_memory;
    i^.opnds[1].h.num := 1;
    m := 2;
    s := oli_bb^.finals;
    while s <> nil do begin
      if not s^.f2.exposed then
        if s^.refs^.h.kind in [operand$argument_block_memory..
            operand$well_behaved_memory] then begin
          with i^.opnds[m]: op do begin
            op.ptr := s^.lr;
            op.h.rrp := [rrp$write];
            op.h.kind := operand$inscrutable_memory;
            op.h.num := m;
          end;
          m := m + 1;
        end;
      s := s^.next_final;
    end;
    oli_tails^[k - 1]^.first := i;
    oli_tails^[k - 1]^.last := i;
    i^.next := nil;
    i^.prev := nil;
  end;
end;

{ enlist_sorted - i put in bb's list by its number (unsigned), from
  after (bb's first when nil): before the first with a higher number,
  else before bb's last instruction and the control transfers before
  it.  0x25C5CE, 0xEC bytes. }

procedure enlist_sorted(
    i: instr_ptr_t;
    after: instr_ptr_t;
    bb: bb_ptr_t); options(val_param); internal;
var
  p: instr_ptr_t;
begin
  if after = nil then begin
    if bb^.first = nil then begin
      bb^.first := i;
      bb^.last := i;
      i^.next := nil;
      i^.prev := nil;
      return;
    end;
    after := bb^.first;
  end;
  p := after;
  while p <> nil do begin
    if oli_instr_v_ptr_t(p)^.unum > oli_instr_v_ptr_t(i)^.unum then begin
      i^.next := p;
      i^.prev := p^.prev;
      if i^.prev <> nil then
        i^.prev^.next := i
      else
        bb^.first := i;
      p^.prev := i;
      return;
    end;
    p := p^.next;
  end;
  p := bb^.last;
  while (p^.prev <> nil) and then
        (instruction_attributes[p^.prev^.opc].class in
        [class$branch, class$fp_branch, class$jump]) do
    p := p^.prev;
  if p^.prev = nil then begin
    p^.prev := i;
    i^.next := p;
    bb^.first := i;
    i^.prev := nil;
  end
  else begin
    p^.prev^.next := i;
    i^.next := p;
    i^.prev := p^.prev;
    p^.prev := i;
  end;
end;

{ add_instruction_in_sequence - a copy of the loop's instruction t for
  iteration it, put in bb by its new sequence number (after the copy of
  the instruction scheduled before it, the n-1st, when that is in bb);
  oli_copies keeps it by t's number.  0x25C6BA, 0xE2 bytes: the copy
  is unlinked from bb's end, where utils put it. }

function add_instruction_in_sequence(
    it: integer32;
    t: instr_ptr_t;
    n: integer32;
    bb: bb_ptr_t): instr_ptr_t; options(val_param); internal;
var
  after: instr_ptr_t;
  c: instr_ptr_t;
begin
  c := utils_$copy_instr_template_to_bb_end(t, bb);
  oli_copies^[oli_instr_v_ptr_t(t)^.unum - 1] := c;
  if c^.prev <> nil then
    c^.prev^.next := c^.next
  else
    bb^.first := c^.next;
  if c^.next <> nil then
    c^.next^.prev := c^.prev
  else
    bb^.last := c^.prev;
  c^.num := new_seq_num(it, oli_instr_v_ptr_t(t)^.unum, t^.opc);
  if n > 1 then
    if oli_copies^[oli_instr_v_ptr_t(oli_sched_list[n - 1])^.unum - 1]^.bb
        = bb then
      after := oli_copies^[oli_instr_v_ptr_t(oli_sched_list[n - 1])^.unum - 1]
    else
      after := nil
  else
    after := nil;
  enlist_sorted(c, after, bb);
  add_instruction_in_sequence := c;
end;

{ five_oppify - floating add, subtract and truncate i made a
  five-operand instruction when in the pipelined body (adds5 .. truncdi5),
  an add's inputs exchanged unless operand 2 is the one its result
  shares (oli_5op_k, by num), its shared input marked intend to modify
  and the result's write turned into a modify.  0x25C79C, 0x182 bytes. }

procedure five_oppify(
    i: instr_ptr_t;
    num: integer32); options(val_param); internal;
begin
  case i^.opc of
    155, 154: begin                     { subs, adds }
      if i^.opc = 154 then begin
        if i^.bb = oli_body then
          utils_$set_instruction_opcode(i, 186);    { adds5 }
        if oli_5op_k[num] <> 2 then
          swap_inputs(i);
      end
      else if i^.bb = oli_body then
        utils_$set_instruction_opcode(i, 187);      { subs5 }
      i^.opnds[2].h.intend_to_modify := true;
      if i^.opnds[3].h.write then
        i^.opnds[3].h.rrp :=
            i^.opnds[3].h.rrp - [rrp$write] + [rrp$modify];
    end;
    152:                                { truncsi }
      if i^.bb = oli_body then
        utils_$set_instruction_opcode(i, 188);      { truncsi5 }
    172, 171: begin                     { subd, addd }
      if i^.opc = 171 then begin
        if i^.bb = oli_body then
          utils_$set_instruction_opcode(i, 189);    { addd5 }
        if oli_5op_k[num] <> 2 then
          swap_inputs(i);
      end
      else if i^.bb = oli_body then
        utils_$set_instruction_opcode(i, 190);      { subd5 }
      i^.opnds[2].h.intend_to_modify := true;
      i^.opnds[5].h.intend_to_modify := true;
      if i^.opnds[3].h.write then begin
        i^.opnds[3].h.rrp :=
            i^.opnds[3].h.rrp - [rrp$write] + [rrp$modify];
        i^.opnds[6].h.rrp :=
            i^.opnds[6].h.rrp - [rrp$write] + [rrp$modify];
      end;
    end;
    169:                                { truncdi }
      if i^.bb = oli_body then
        utils_$set_instruction_opcode(i, 191);      { truncdi5 }
    otherwise
  end;
end;

{ un_five_oppify - a five-operand instruction back to its opcode.
  0x25C91E, 0x76 bytes: a jump table. }

procedure un_five_oppify(
    i: instr_ptr_t); options(val_param); internal;
begin
  case i^.opc of
    186: utils_$set_instruction_opcode(i, 154);
    187: utils_$set_instruction_opcode(i, 155);
    188: utils_$set_instruction_opcode(i, 152);
    189: utils_$set_instruction_opcode(i, 171);
    190: utils_$set_instruction_opcode(i, 172);
    191: utils_$set_instruction_opcode(i, 169);
    otherwise
  end;
end;

{ record_live_exposed_lr - in column k (oli_exposed's list), lr is
  replaced by v; a different replacement recorded earlier is a
  conflict.  0x25C994, 0x82 bytes. }

procedure record_live_exposed_lr(
    k: integer32;
    v: lr_ptr_t;
    lr: lr_ptr_t); options(val_param); internal;
var
  p: oli_lrmap_ptr_t;
begin
  p := oli_exposed^[k];
  while p <> nil do begin
    if p^.lr = lr then begin
      if p^.new <> v then
        bug_check('oli:record_live_exposed_lr -- live-exposed lr conflict%$');
      return;
    end;
    p := p^.next;
  end;
  p := mrh_$alloc(oli_heap, 12);
  p^.next := oli_exposed^[k];
  oli_exposed^[k] := p;
  p^.lr := lr;
  p^.new := v;
end;

{ get_live_exposed_lr - lr's replacement in column k (a pair half's
  through its mate's), else a new live range of its register file and
  properties, made complex and recorded.  0x25CA4E, 0xDC bytes. }

function get_live_exposed_lr(
    k: integer32;
    lr: lr_ptr_t): lr_ptr_t; options(val_param); internal;
label
  99;
var
  p: oli_lrmap_ptr_t;
  x, nl: lr_ptr_t;
begin
  p := oli_exposed^[k];
  while p <> nil do begin
    if p^.lr = lr then begin
      get_live_exposed_lr := p^.new;
      goto 99;
    end;
    if p^.lr^.rrp * [rrp$fp_reg_even_only, rrp$fp_reg_odd_only] <> [] then
      if p^.lr^.mate = lr then begin
        get_live_exposed_lr := p^.new^.mate;
        goto 99;
      end;
    p := p^.next;
  end;
  p := mrh_$alloc(oli_heap, 12);
  p^.next := oli_exposed^[k];
  oli_exposed^[k] := p;
  p^.lr := lr;
  if lr^.rrp * [rrp$fp_reg_even_only, rrp$fp_reg_odd_only] <> [] then begin
    x := lir_$new_live_range_fp_reg_pair;
    if rrp$fp_reg_even_only in lr^.rrp then
      nl := x
    else
      nl := x^.mate;
  end
  else if rrp$fp_reg in lr^.rrp then
    nl := lir_$new_live_range_fp_reg
  else
    nl := lir_$new_live_range_ip_reg;
  p^.new := nl;
  p^.new^.rrp := lr^.rrp;
  bv_$make_live_range_complex(oli_rtn^, nl);
  get_live_exposed_lr := nl;
99:
end;

{ find_final_lr_in_column - lr's live range in column k (column 0 when
  the schedule's iterations together exceed oli_2e24).  0x25CB2A, 0x46
  bytes. }

function find_final_lr_in_column(
    lr: lr_ptr_t;
    k: integer32): lr_ptr_t; options(val_param); internal;
var
  p: oli_col_ptr_t;
begin
  p := oli_cols;
  while p^.lr <> lr do
    p := p^.next;
  if oli_iters + oli_niters > oli_2e24 then
    find_final_lr_in_column := p^.cols^[0]
  else
    find_final_lr_in_column := p^.cols^[k];
end;

{ record_final_lr_in_column - v is lr's live range in column k: column
  0 recorded in column 0 (or all columns from 1 when oli_2e24 is not
  below the iterations); another only when oli_2e24 is that column's
  place (2 niters + k - 3) or not beyond 2 niters - 3.  0x25CB70, 0xA6
  bytes. }

procedure record_final_lr_in_column(
    v: lr_ptr_t;
    lr: lr_ptr_t;
    k: integer32); options(val_param); internal;
var
  p: oli_col_ptr_t;
  m: integer32;
begin
  p := oli_cols;
  while p^.lr <> lr do
    p := p^.next;
  if k = 0 then begin
    if oli_2e24 < oli_niters then
      p^.cols^[0] := v
    else
      for m := 1 to oli_niters do
        p^.cols^[m] := v;
  end
  else if (oli_2e24 = oli_niters * 2 + k - 3) or else
      (oli_niters * 2 - 3 >= oli_2e24) then
    p^.cols^[k] := v;
end;

{ build_final_lr_in_col_list - a column record for each register live
  range final in the loop but the counter (not exposed): its kind, its
  segment's induction or reduction kind (+14), columns 0 .. niters.
  0x25CC16, 0xB6 bytes. }

procedure build_final_lr_in_col_list; internal;
var
  s: lts_ptr_t;
  p: oli_col_ptr_t;
  l: iv_lts_ptr_t;
begin
  s := oli_bb^.finals;
  while s <> nil do begin
    if s^.refs^.h.kind in [operand$ip_reg..operand$fp_reg_pair] then
      if s^.lr <> oli_counter then
        if not s^.f2.exposed then begin
          l := iv_lts_ptr_t(s^.l24);
          p := mrh_$alloc(oli_heap, 16);
          if l = nil then
            p^.ikind := 0
          else
            p^.ikind := l^.h.kind;
          p^.next := oli_cols;
          oli_cols := p;
          p^.lr := s^.lr;
          p^.cols := mrh_$alloc(oli_heap, (oli_niters + 1) * 4);
          p^.kind := ord(s^.refs^.h.kind);
        end;
    s := s^.next_final;
  end;
end;

{ link_lrs - in bb (after its last instruction before the control
  transfers, or before its first), live range b made a's value less v:
  a move (move, movei, copyd by register file kind) when v is the
  constant 0 and a and b differ, else a sub (subi) of v's operand, a
  modify when a is b.  0x25CCCC, 0x1FE bytes: for another kind the
  move's instruction is not set (kept). }

procedure link_lrs(
    v: oli_mval_ptr_t;
    a: lr_ptr_t;
    b: lr_ptr_t;
    bb: bb_ptr_t;
    after: boolean;
    kind: integer); options(val_param); internal;
var
  tmp: opnd_t;
  p, i: instr_ptr_t;
  opc: opc$w_t;
begin
  if after then begin
    p := bb^.last;
    while instruction_attributes[p^.opc].class in
        [class$branch, class$fp_branch, class$jump] do
      p := p^.prev;
  end
  else
    p := bb^.first;
  if (v^.kind = 3) and then (v^.value = 0) then begin
    if a = b then
      return;
    if kind = 1 then
      i := lir_$optimizer_new_instruction(p, 75, after)     { move }
    else if kind = 2 then
      i := lir_$optimizer_new_instruction(p, 133, after)    { movei }
    else if kind = 3 then
      i := lir_$optimizer_new_instruction(p, 161, after);   { copyd }
    opnd_bytes_ptr_t(addr(i^.opnds[1]))^.b3 :=
        (opnd_bytes_ptr_t(addr(i^.opnds[1]))^.b3 & 16#E0) ! kind;
    with i^.opnds[1] do begin
      h.rrp := [rrp$read];
      h.num := 1;
      ptr := a;
    end;
    opnd_bytes_ptr_t(addr(i^.opnds[2]))^.b3 :=
        (opnd_bytes_ptr_t(addr(i^.opnds[2]))^.b3 & 16#E0) ! kind;
    with i^.opnds[2] do begin
      h.rrp := [rrp$write];
      h.num := 2;
      ptr := b;
    end;
    if kind = 3 then begin
      i^.opnds[1].h.rrp := [rrp$fp_reg_even_only, rrp$read];
      i^.opnds[2].h.rrp := [rrp$fp_reg_even_only, rrp$write];
      opnd_bytes_ptr_t(addr(i^.opnds[3]))^.b3 :=
          (opnd_bytes_ptr_t(addr(i^.opnds[3]))^.b3 & 16#E0) ! kind;
      with i^.opnds[3] do begin
        h.rrp := [rrp$fp_reg_odd_only, rrp$read];
        h.num := 3;
        ptr := a^.mate;
      end;
      opnd_bytes_ptr_t(addr(i^.opnds[4]))^.b3 :=
          (opnd_bytes_ptr_t(addr(i^.opnds[4]))^.b3 & 16#E0) ! kind;
      with i^.opnds[4] do begin
        h.rrp := [rrp$fp_reg_odd_only, rrp$write];
        h.num := 4;
        ptr := b^.mate;
      end;
    end;
  end
  else begin
    if kind = 1 then
      opc := 81                         { sub }
    else
      opc := 138;                       { subi }
    operand_gets_materialized_value(addr(tmp), v, kind, opc, 1, bb);
    i := lir_$optimizer_new_instruction(p, opc, after);
    i^.opnds[1] := tmp;
    i^.opnds[1].h.num := 1;
    opnd_bytes_ptr_t(addr(i^.opnds[2]))^.b3 :=
        (opnd_bytes_ptr_t(addr(i^.opnds[2]))^.b3 & 16#E0) ! kind;
    with i^.opnds[2] do begin
      h.num := 2;
      ptr := a;
    end;
    if a = b then begin
      i^.opnds[2].h.rrp := [rrp$read, rrp$intend_to_modify];
      i^.opnds[3].h.rrp := [rrp$modify];
    end
    else begin
      i^.opnds[2].h.rrp := [rrp$read];
      i^.opnds[3].h.rrp := [rrp$write];
    end;
    opnd_bytes_ptr_t(addr(i^.opnds[3]))^.b3 :=
        (opnd_bytes_ptr_t(addr(i^.opnds[3]))^.b3 & 16#E0) ! kind;
    with i^.opnds[3] do begin
      h.num := 3;
      ptr := b;
    end;
  end;
end;

{ link_final_induction_vars - in each tail block, each final live
  range's column copy linked back to it, less its induction variable's
  final adjustment (oli_ivadjs, in the columns' order) or 0; not for a
  pair's odd half or a reduction.  0x25CECA, 0xD2 bytes. }

procedure link_final_induction_vars; internal;
var
  mv, zero_mv: oli_mval_t;
  p: oli_col_ptr_t;
  a: oli_ivadj_ptr_t;
  k: integer32;
begin
  zero_mv.kind := 3;
  zero_mv.value := 0;
  p := oli_cols;
  a := oli_ivadjs;
  while p <> nil do begin
    if (a <> nil) and then (p^.lr = a^.ilts^.lr) then begin
      mv := a^.final;
      a := a^.next;
    end
    else
      mv := zero_mv;
    if not (rrp$fp_reg_odd_only in p^.lr^.rrp) then
      if p^.ikind <> 5 then
        for k := 1 to oli_niters do
          link_lrs(addr(mv), p^.cols^[k], p^.lr, oli_tails^[k - 1], true,
              p^.kind);
    p := p^.next;
  end;
  if a <> nil then
    bug_check('OLI-link_final_induction_vars: induction increment unaccounted for.%$');
end;

{ get_induction_variable_adjustment - the value operand o of new (a
  copy of a loop instruction) takes for the overlapped iterations, from
  its segment's adjustment record (l24, kind 6): the adjustment after
  the loop when the record made an add (incr), else that of o's
  modified operand (mods), computed once: an immediate adjusted by the
  final adjustment, when that is a constant and the sum is encodable in
  new (an immediate, or a premodify or postmodify by new's address
  mode); else a register made at the prologue's end, an add (the
  definition's) or a sub of the final adjustment to the immediate or to
  the operand's register, or for a constant that is not encodable its
  register (an add to the zero register, through an mtfp for a
  floating one).  0x25CFE2, 0x4B4 bytes: global (A5), its parameters by
  address; the result through the caller's space (pattern 133), not
  set when the record has neither (kept); it and k are not read
  (pattern 136). }

function get_induction_variable_adjustment(
    var o: opnd_ptr_t;
    var new: instr_ptr_t;
    var it: integer32;
    var k: integer32): oli_mval_t;
label
  99;
var
  tmp: opnd_t;
  pos: integer32;
  e: iv_expr_ptr_t;
  op: opnd_ptr_t;
  value: integer32;
  lr: lr_ptr_t;
  a: oli_ivadj_ptr_t;
  m: oli_mod_ptr_t;
  r: oli_mval_t;
  kind: integer;
  i, t: instr_ptr_t;
  opc: opc$w_t;
  ekind: integer;
  v, n: integer32;
begin
  a := oli_ivadj_ptr_t(o^.lts^.l24);
  if a^.incr <> nil then begin
    r := a^.final;
    goto 99;
  end;
  m := a^.mods;
  if m = nil then
    goto 99;
  while m^.opnd <> o do
    m := m^.next;
  if m^.done then begin
    r := m^.mv;
    goto 99;
  end;
  if (m^.save.h.kind <> operand$immediate) or else (a^.final.kind <> 3) then begin
    if m^.def then
      if o^.h.kind = operand$ip_reg then
        opc := 79                         { add }
      else
        opc := 137                        { addi }
    else if o^.h.kind = operand$ip_reg then
      opc := 81                           { sub }
    else
      opc := 138;                         { subi }
    if m^.save.h.kind = operand$immediate then
      pos := 2
    else
      pos := 1;
    operand_gets_materialized_value(addr(tmp), addr(a^.final), ord(o^.h.kind),
        opc, pos, oli_prolog_bb);
    i := add_instr_end_of_prolog_inits(opc);
    i^.num := 0;
    for n := 1 to i^.h.nopnds do
      i^.opnds[n].h.num := n;
    if m^.save.h.kind = operand$immediate then begin
      i^.opnds[1].h.rrp := [rrp$read];
      i^.opnds[1].h.kind := operand$immediate;
      i^.opnds[1].value := m^.save.value;
      i^.opnds[1].link := nil;
      i^.opnds[1].h.bytes := 4;
      i^.opnds[1].h.count := 0;
      i^.opnds[2] := tmp;
      i^.opnds[2].h.num := 2;
    end
    else begin
      i^.opnds[1] := tmp;
      i^.opnds[1].h.num := 1;
      i^.opnds[2].h.rrp := [rrp$read];
      i^.opnds[2].ptr := m^.save.lts^.lr;
      i^.opnds[2].h.kind := o^.h.kind;
    end;
    lr := lir_$new_live_range_for_kind(ord(o^.h.kind));
    i^.opnds[3].ptr := lr;
    bv_$make_live_range_complex(oli_rtn^, lr);
    i^.opnds[3].h.rrp := [rrp$write];
    i^.opnds[3].h.kind := o^.h.kind;
    m^.mv.ptr := lr;
    r.ptr := lr;
    m^.mv.kind := 1;
    m^.done := true;
    r.kind := 1;
  end
  else begin
    m^.done := true;
    kind := 3;
    if m^.def then
      v := m^.save.value + a^.final.value
    else
      v := m^.save.value - a^.final.value;
    case new^.h.modify of
      0:
        if not tm_utils_$can_encode_as_immediate_operand(v, new^.opc,
            o^.h.num) then
          kind := 1;
      2:
        if not tm_utils_$can_premodify_base_register_by(v, new^.opc) then
          kind := 1;
      1:
        if not tm_utils_$can_postmodify_base_register_by(v, new^.opc) then
          kind := 1;
      otherwise
    end;
    if kind = 1 then begin
      r.kind := 1;
      e := iv_utils_$create_value_expression(v);
      e := iv_utils_$canonicalize_expression(e);
      e := iv_utils_$elaborate_expression(e, ord(o^.h.kind),
          oli_add_opc[ord(o^.h.kind)], 1);
      iv_utils_$live_range_from_elaborated_expression(e, oli_prolog_bb,
          lr, value, op, ekind);
      iv_utils_$delete_expression(e);
      if ekind = 3 then begin
        i := add_instr_end_of_prolog_inits(79);     { add }
        i^.opnds[1].h.rrp := [rrp$read];
        i^.opnds[1].h.kind := operand$immediate;
        i^.opnds[1].value := v;
        i^.opnds[1].link := nil;
        i^.opnds[1].h.bytes := 4;
        i^.opnds[1].h.count := 0;
        i^.opnds[1].h.num := 1;
        i^.opnds[2].h.rrp := [rrp$read];
        i^.opnds[2].h.kind := operand$ip_reg_like;
        i^.opnds[2].value := lir_main_c4c;
        i^.opnds[2].h.num := 2;
        i^.opnds[3].h.rrp := [rrp$write];
        i^.opnds[3].h.kind := operand$ip_reg;
        i^.opnds[3].ptr := lir_$new_live_range_for_kind(1);
        i^.opnds[3].h.num := 3;
        if o^.h.kind = operand$ip_reg then
          lr := i^.opnds[3].ptr
        else begin
          t := add_instr_end_of_prolog_inits(126);  { mtfp }
          t^.opnds[1].h.num := 1;
          t^.opnds[1].ptr := i^.opnds[3].ptr;
          t^.opnds[1].h.rrp := [rrp$read];
          t^.opnds[1].h.kind := operand$ip_reg;
          t^.opnds[2].h.num := 2;
          lr := lir_$new_live_range_for_kind(2);
          t^.opnds[2].ptr := lr;
          bv_$make_live_range_complex(oli_rtn^, lr);
          t^.opnds[2].h.rrp := [rrp$write];
          t^.opnds[2].h.kind := operand$fp_reg;
          lr := t^.opnds[2].ptr;
        end;
      end;
      bv_$make_live_range_complex(oli_rtn^, lr);
      m^.mv.kind := 1;
      m^.mv.ptr := lr;
      r.ptr := lr;
    end
    else begin
      m^.mv.kind := 3;
      r.kind := 3;
      m^.mv.value := v;
      r.value := v;
    end;
  end;
99:
  get_induction_variable_adjustment := r;
end;

{ copys_in_prolog - a copys of floating register a into b at the
  prologue's end, b's operand given the properties rrp (and write).
  0x25D496, 0x76 bytes. }

procedure copys_in_prolog(
    a: lr_ptr_t;
    b: lr_ptr_t;
    props: rrp$set_t); options(val_param); internal;
var
  i: instr_ptr_t;
begin
  i := add_instr_end_of_prolog_inits(144);      { copys }
  with i^.opnds[1] do begin
    h.rrp := [rrp$read];
    h.kind := operand$fp_reg;
    h.num := 1;
    ptr := a;
  end;
  with i^.opnds[2] do begin
    h.rrp := props + [rrp$write];
    h.kind := operand$fp_reg;
    h.num := 2;
    ptr := b;
  end;
end;

{ get_exposed_operand - the value an operand o that reads a value from
  an earlier iteration (its segment exposed, or a join's) takes in the
  copy new made for iteration it of column k: with no induction or
  reduction record, its own live range, or for a pair's other half
  whose mate is defined in the loop, the mate of that definition's
  copy, copied with a copys at the prologue's end; an induction
  variable's adjustment (get_induction_variable_adjustment); in
  iteration 0 its own live range; else by where it falls in the
  schedule (the cycles to its last consumer, ticks_to_most_remote_
  consumer): the live range made for it in the prologue
  (get_materialized_in_re_duction_lr), the column's final one, or the
  live-exposed one of the column; then the columns' records (record_
  live_exposed_lr, record_final_lr_in_column) for the value found.
  0x25D50C, 0x402 bytes: the result through the caller's space
  (pattern 133); m$dis$lll and m$mis$lll the quotients and products. }

function get_exposed_operand(
    o: opnd_ptr_t;
    it: integer32;
    new: instr_ptr_t;
    k: integer32): oli_mval_t; options(val_param); internal;
label
  20, 99;
var
  r: oli_mval_t;
  s: lts_ptr_t;
  l: oli_red_ptr_t;
  i, j, c: instr_ptr_t;
  n, q, t: integer32;
begin
  s := o^.lts;
  if not s^.f2.exposed then begin
    j := utils_ins_$operands_instruction(s^.refs);
    if instruction_attributes[j^.opc].class = class$join_bp then
      l := oli_red_ptr_t(j^.opnds[1].lts^.l24)
    else
      l := oli_red_ptr_t(o^.lts^.l24);
  end
  else
    l := oli_red_ptr_t(s^.l24);
  i := utils_ins_$operands_instruction(o);
  if l = nil then begin
    if o^.h.kind = operand$fp_reg_pair then
      for n := 1 to i^.h.nopnds do
        with i^.opnds[n]: op do
          if op.h.kind in [operand$ip_reg..operand$well_behaved_memory]
              then
            if op.h.kind = operand$fp_reg_pair then
              if op.lts^.lr^.mate = o^.lts^.lr then begin
                if is_exposed_or_produced_by_jbi(op.lts) then
                  exit;
                s := op.lts;
                j := utils_ins_$operands_instruction(s^.refs);
                c := oli_copies^[oli_instr_v_ptr_t(j)^.unum - 1];
                r.kind := 1;
                r.ptr := lr_ptr_t(c^.opnds[s^.refs^.h.num].ptr)^.mate;
                copys_in_prolog(o^.lts^.lr, r.ptr,
                    o^.h.rrp * [rrp$fp_reg_even_only, rrp$fp_reg_odd_only]);
                goto 99;
              end;
    r.kind := 1;
    r.ptr := o^.lts^.lr;
    goto 99;
  end;
  if l^.h.kind = 6 then begin
    r := get_induction_variable_adjustment(o, new, it, k);
    goto 20;
  end;
  if it = 0 then begin
    r.kind := 1;
    r.ptr := o^.lts^.lr;
    goto 20;
  end;
  if oli_iters = oli_niters then begin
    if it < oli_iters then begin
      r.kind := 1;
      r.ptr := get_materialized_in_re_duction_lr(o, it, new);
    end
    else begin
      r.kind := 1;
      r.ptr := find_final_lr_in_column(o^.lts^.lr, k);
    end;
    goto 20;
  end;
  q := ticks_to_most_remote_consumer(nil, nil, o^.lts, true) div oli_iters;
  if (oli_iters - 1 = it) or else
      ((it + q > oli_iters - 2) and then (oli_iters - 2 >= it)) then begin
    r.kind := 1;
    r.ptr := get_live_exposed_lr(it - oli_iters + 1, o^.lts^.lr);
  end
  else if oli_iters - 1 > it then begin
    r.kind := 1;
    r.ptr := get_materialized_in_re_duction_lr(o, it, new);
  end
  else begin
    r.kind := 1;
    r.ptr := find_final_lr_in_column(o^.lts^.lr, k);
  end;
  if r.kind = 1 then
    if (oli_iters - 1 + oli_niters = it) or else
        ((it + q > oli_iters - 2 + oli_niters) and then
        (oli_iters - 2 + oli_niters >= it)) then
      record_live_exposed_lr(it - oli_iters - oli_niters + 1, r.ptr,
          o^.lts^.lr);
20:
  if r.kind = 1 then
    if r.ptr <> nil then begin
      t := ticks_to_most_remote_consumer(nil, nil, o^.lts, true);
      if oli_iters * oli_ii <= t then
        if not o^.lts^.f2.first_in_bb then
          record_final_lr_in_column(r.ptr, o^.lts^.lr, k);
      q := t div oli_ii + it;
      if (oli_iters - 1 >= it) and then (oli_iters - 2 < q) then
        record_live_exposed_lr(oli_iters - 1 - it, r.ptr, o^.lts^.lr)
      else if (oli_iters * 2 - 2 < q) and then (oli_iters - 1 < it) and then
          (oli_iters * 2 - 1 >= it) then
        record_live_exposed_lr(oli_iters * 2 - 1 - it, r.ptr, o^.lts^.lr);
    end;
99:
  get_exposed_operand := r;
end;

{ precedes_in_schedule - a comes before b in oli_sched_list.  0x25D90E,
  0x46 bytes. }

function precedes_in_schedule(
    a: instr_ptr_t;
    b: instr_ptr_t): boolean; options(val_param); internal;
begin
  if oli_order[a^.num] < oli_order[b^.num] then
    precedes_in_schedule := true
  else
    precedes_in_schedule := false;
end;

{ get_new_lr_pair - a new floating pair, its odd half for an odd half
  operand o (get_write_lr's).  0x25D954, 0x24 bytes. }

function get_new_lr_pair(
    o: opnd_ptr_t): lr_ptr_t; options(val_param); internal;
var
  x: lr_ptr_t;
begin
  x := lir_$new_live_range_fp_reg_pair;
  if o^.h.fp_reg_odd_only then
    x := x^.mate;
  get_new_lr_pair := x;
end;

{ find_new_intend_to_modify_operand - a scratch copy of loop instruction
  i (from the bookkeeping heap, in block bb; with the alias descriptor
  in front of it when it has one, +2 bit 7) made a five-operand
  instruction as five_oppify would: its operand that intends to modify
  (nil for none).  0x25D978, 0x140 bytes: room for one more operand for
  a call (classes call and svc) and for opcode call; 20 of the
  descriptor's 24 bytes copied. }

function find_new_intend_to_modify_operand(
    i: instr_ptr_t;
    bb: bb_ptr_t): opnd_ptr_t; options(val_param); internal;
type
  desc_t = array [1..5] of integer32;
  desc_ptr_t = ^desc_t;
var
  n, size, k: integer32;
  c: instr_ptr_t;
  p: univ_ptr;
  o: opnd_ptr_t;
begin
  o := nil;
  n := i^.h.nopnds;
  if instruction_attributes[i^.opc].class in [class$call, class$svc] then
    n := n + 1;
  if i^.opc = 129 then                  { call }
    n := n + 1;
  size := n * 12 + 44;
  if i^.h.b2_7 then
    size := size + 24;
  p := mrh_$alloc(oli_heap, size);
  c := p;
  if i^.h.b2_7 then begin
    desc_ptr_t(c)^ := desc_ptr_t(integer32(i) - 24)^;
    c := instr_ptr_t(integer32(c) + 24);
  end;
  c^.h := i^.h;
  c^.l32 := i^.l32;
  c^.num := i^.num;
  c^.bb := bb;
  utils_$set_instruction_opcode(c, i^.opc);
  for k := 1 to i^.h.nopnds do
    c^.opnds[k] := i^.opnds[k];
  five_oppify(c, oli_instr_v_ptr_t(i)^.unum);
  for k := 1 to c^.h.nopnds do
    if c^.opnds[k].h.intend_to_modify then begin
      o := addr(c^.opnds[k]);
      exit;
    end;
  find_new_intend_to_modify_operand := o;
end;

{ get_write_lr - the live range the copy new (for iteration it of
  column k) of the loop instruction that writes through operand o
  writes: a pair's half the mate of its other half's (written earlier
  by the instruction) in the copy; when its value is live into a later
  stage (its first and last stage around the iterations' boundary, the
  latest of its and its pair's other half's), the column's live-exposed
  live range (the other half's mate when that is the later); for an
  odd or even half whose mate a reader reads, the mate of the pair the
  mate reader's definition writes in its copy (a moves of the other
  half into a new pair at the prologue's end when that is exposed or a
  join's, a new pair when the definition is not scheduled before the
  instruction and not paired, or its five-operand copy's modified
  operand's definition is not); else a new live range of o's kind.
  Recorded as the column's final when its value outlives the
  iterations or its segment is first in the block.  0x25DAB8, 0x58E
  bytes: m$mis$lll and m$dis$lll the products and quotients. }

function get_write_lr(
    o: opnd_ptr_t;
    it: integer32;
    new: instr_ptr_t;
    k: integer32): lr_ptr_t; options(val_param); internal;
label
  10, 20, 30;
var
  y: instr_ptr_t;                       { -8 }
  d: instr_ptr_t;
  f: opnd_ptr_t;                        { -16 }
  c: integer32;                         { -20 }
  q: opnd_ptr_t;
  u: opnd_ptr_t;                        { -28 }
  s: lts_ptr_t;
  x: instr_ptr_t;
  lr: lr_ptr_t;
  j: instr_ptr_t;                       { -44 }
  t2, b2: integer32;
  b: integer32;                         { -56 }
  a: integer32;                         { -60 }
  i: instr_ptr_t;                       { -64 }
  t, n, n1: integer32;                  { n1 not used }
  m: integer32;                         { -80 }
  m1, m2, p1, p2: integer32;
  later: boolean;                       { -98 }
begin
  i := utils_ins_$operands_instruction(o);
  t := ticks_to_most_remote_consumer(i, o, o^.lts, false);
  a := oli_iter[i^.num] - 1 + it;
  b := ((oli_iter[i^.num] - 1) * oli_ii + t + oli_slot[i^.num] - 1) div oli_ii
      + it;
  later := false;
  if o^.h.kind = operand$fp_reg_pair then begin
    n := o^.h.num;
    for m1 := 1 to n - 1 do
      if i^.opnds[m1].h.kind = operand$fp_reg_pair then
        if i^.opnds[m1].lts^.lr^.mate = o^.lts^.lr then begin
          lr := lr_ptr_t(oli_copies^[oli_instr_v_ptr_t(i)^.unum - 1]^.
              opnds[m1].ptr)^.mate;
          goto 30;
        end;
    for m2 := n + 1 to i^.h.nopnds do
      if i^.opnds[m2].h.kind = operand$fp_reg_pair then
        if i^.opnds[m2].lts^.lr^.mate = o^.lts^.lr then begin
          t2 := ticks_to_most_remote_consumer(i, addr(i^.opnds[m2]),
              i^.opnds[m2].lts, false);
          if t2 <= t then
            exit;
          b2 := ((oli_iter[i^.num] - 1) * oli_ii + t2 + oli_slot[i^.num] - 1)
              div oli_ii + it;
          if b2 > b then begin
            b := b2;
            later := true;
          end;
          exit;
        end;
  end;
  if oli_iters - 1 < it then
    c := oli_iters - 1 + oli_niters - it
  else
    c := oli_iters - 1 - it;
  if (oli_iters - 2 >= a) and then (oli_iters - 2 < b) then
    goto 10
  else if (oli_iters - 2 + oli_niters >= a) and then
      (oli_iters - 2 + oli_niters < b) then
    goto 10;
  if (o^.h.rrp * [rrp$fp_reg_even_only, rrp$fp_reg_odd_only] <> []) and then
      (o^.h.kind <> operand$fp_reg_pair) then begin
    u := o^.link;
    while u <> nil do begin
      j := utils_ins_$operands_instruction(u);
      for m := 1 to j^.h.nopnds do begin
        if j^.opnds[m].h.kind in [operand$ip_reg..operand$well_behaved_memory]
            then
          if j^.opnds[m].lts^.lr = o^.lts^.lr^.mate then begin
            if is_exposed_or_produced_by_jbi(j^.opnds[m].lts) then begin
              s := j^.opnds[m].lts;
              if not s^.f2.exposed then
                s := utils_ins_$operands_instruction(s^.refs)^.opnds[1].lts;
              x := add_instr_end_of_prolog_inits(146);  { moves }
              x^.opnds[1].h.rrp := [rrp$read];
              x^.opnds[1].h.kind := operand$fp_reg;
              x^.opnds[1].h.num := 1;
              x^.opnds[1].ptr := s^.lr;
              x^.opnds[2].h.rrp := [rrp$write];
              x^.opnds[2].h.kind := operand$fp_reg;
              lr := lir_$new_live_range_fp_reg_pair;
              if rrp$fp_reg_even_only in s^.rrp then
                lr := lr^.mate;
              x^.opnds[2].ptr := lr^.mate;
              x^.opnds[2].h.num := 2;
              goto 30;
            end;
            f := j^.opnds[m].lts^.refs;
            d := utils_ins_$operands_instruction(f);
            if precedes_in_schedule(d, i) then begin
              for p1 := 1 to d^.h.nopnds do
                if d^.opnds[p1].lts = j^.opnds[m].lts then begin
                  lr := lr_ptr_t(oli_copies^[oli_instr_v_ptr_t(d)^.unum - 1]^.
                      opnds[p1].ptr)^.mate;
                  goto 30;
                end;
              goto 20;
            end;
            if oli_paired[d^.num] then begin
              y := nil;
              q := find_new_intend_to_modify_operand(d, new^.bb);
              if q <> nil then
                if q^.lts^.refs^.h.rrp * [rrp$modify, rrp$write] <> [] then
                  y := utils_ins_$operands_instruction(q^.lts^.refs);
              if y <> nil then
                if precedes_in_schedule(y, i) then begin
                  for p2 := 1 to y^.h.nopnds do
                    if y^.opnds[p2].lts = q^.lts then begin
                      lr := lr_ptr_t(oli_copies^[oli_instr_v_ptr_t(y)^.unum
                          - 1]^.opnds[p2].ptr)^.mate;
                      goto 30;
                    end;
                  goto 20;
                end;
            end;
            lr := get_new_lr_pair(o);
            goto 30;
          end;
  20:
      end;
      u := u^.link;
    end;
  end;
  lr := lir_$new_live_range_for_kind(ord(o^.h.kind));
  goto 30;
10:
  if later then
    lr := get_live_exposed_lr(c, o^.lts^.lr^.mate)^.mate
  else
    lr := get_live_exposed_lr(c, o^.lts^.lr);
30:
  bv_$make_live_range_complex(oli_rtn^, lr);
  if (b - it >= oli_iters) or else o^.lts^.f2.first_in_bb then
    record_final_lr_in_column(lr, o^.lts^.lr, k);
  get_write_lr := lr;
end;

{ fill_in_live_ranges - the register and memory operands of new, the
  copy of loop instruction i for iteration it of column k (0 the
  prologue and the body), given their live ranges: an add's inputs
  exchanged when its five-operand pair shares the other (oli_5op_k);
  the condition codes the routine's; a memory operand its own exposed
  live range or the fan in's (oli_mem_lr); a read the exposed value
  (get_exposed_operand: a live range, the zero register for none, an
  immediate for a constant) or its definition's copy's; a modify the
  copy's input it modifies (a five-operand instruction's shared input);
  a write get_write_lr's, made a modify of an input that reads the same
  live range.  A first segment of a reduction (its l24 of kind 5; a
  pair's even half) records the live range among its partial sums.
  0x25E046, 0x466 bytes: the operand kinds 7..11 by a jump table; the
  modify's reader (r) not set when none precedes it (kept). }

procedure fill_in_live_ranges(
    new: instr_ptr_t;
    i: instr_ptr_t;
    it: integer32;
    k: integer32); options(val_param); internal;
var
  mv: oli_mval_t;
  m, n, r: integer32;
  q: opnd_ptr_t;
  s: lts_ptr_t;
  d: instr_ptr_t;
  red: oli_red_ptr_t;
begin
  for m := 1 to i^.h.nopnds do
    if i^.opnds[m].h.kind in [operand$ip_reg..operand$well_behaved_memory]
        then begin
      q := addr(new^.opnds[m]);
      if (i^.opc = 154) and oli_paired[i^.num] and then (oli_5op_k[i^.num] <> 2)
          then begin                    { adds }
        if m = 2 then
          q := addr(new^.opnds[1])
        else if m = 1 then
          q := addr(new^.opnds[2]);
      end
      else if (i^.opc = 171) and then oli_paired[i^.num] and then
          (oli_5op_k[i^.num] <> 2) then begin   { addd }
        if m = 2 then
          q := addr(new^.opnds[1])
        else if m = 1 then
          q := addr(new^.opnds[2])
        else if m = 4 then
          q := addr(new^.opnds[5])
        else if m = 5 then
          q := addr(new^.opnds[4]);
      end;
      with i^.opnds[m]: o do begin
        case o.h.kind of
          operand$ip_condition_codes:
            q^.ptr := oli_rtn_v_ptr_t(oli_rtn)^.ip_cc;
          operand$fp_condition_codes:
            q^.ptr := oli_rtn_v_ptr_t(oli_rtn)^.fp_cc;
          operand$argument_block_memory, operand$inscrutable_memory,
          operand$well_behaved_memory: begin
            s := o.lts;
            if s^.f2.exposed and then s^.f2.first_in_bb then
              q^.ptr := s^.lr
            else
              q^.ptr := oli_mem_lr;
          end;
          otherwise
            if q^.h.read then begin
              if is_exposed_or_produced_by_jbi(o.lts) then begin
                mv := get_exposed_operand(addr(o), it, new, k);
                if mv.kind = 1 then begin
                  if mv.ptr <> nil then
                    q^.ptr := mv.ptr
                  else begin
                    q^.value := lir_main_c4c;
                    q^.h.kind := operand$ip_reg_like;
                  end;
                end
                else if mv.kind = 3 then begin
                  q^.h.kind := operand$immediate;
                  q^.value := mv.value;
                end
                else
                  bug_check('OLI:fill_in_live_range - unexpected materialized value kind%$');
              end
              else begin
                s := o.lts;
                d := utils_ins_$operands_instruction(s^.refs);
                q^.ptr := oli_copies^[oli_instr_v_ptr_t(d)^.unum - 1]^.
                    opnds[s^.refs^.h.num].ptr;
              end;
            end
            else if q^.h.modify then begin
              if oli_paired[i^.num] then
                case i^.opc of
                  155, 154:               { subs, adds }
                    q^.ptr := new^.opnds[2].ptr;
                  172, 171:               { subd, addd }
                    if m = 6 then
                      q^.ptr := new^.opnds[5].ptr
                    else if m = 3 then
                      q^.ptr := new^.opnds[2].ptr;
                  152:                    { truncsi }
                    q^.ptr := new^.opnds[1].ptr;
                  169:                    { truncdi }
                    if m = 4 then
                      q^.ptr := new^.opnds[3].ptr
                    else if m = 2 then
                      q^.ptr := new^.opnds[1].ptr;
                  otherwise
                end
              else begin
                for n := m - 1 downto 1 do
                  if i^.opnds[n].lts^.lr = o.lts^.lr then begin
                    r := n;
                    exit;
                  end;
                q^.ptr := new^.opnds[r].ptr;
              end;
            end
            else if q^.h.write then begin
              q^.ptr := get_write_lr(addr(o), it, new, k);
              for n := 1 to q^.h.num - 1 do
                if new^.opnds[n].h.read then
                  if new^.opnds[n].ptr = q^.ptr then begin
                    new^.opnds[n].h.intend_to_modify := true;
                    q^.h.rrp :=
                        q^.h.rrp - [rrp$write] + [rrp$modify];
                    exit;
                  end;
            end;
        end;
        s := o.lts;
        if s^.f2.first_in_bb then
          if s^.l24 <> 0 then begin
            red := oli_red_ptr_t(s^.l24);
            if red^.h.kind = 5 then
              if (q^.h.kind <> operand$fp_reg_pair) or else q^.h.fp_reg_even_only
                  then
                if k = 0 then
                  for n := 0 to oli_niters - 1 do
                    red^.sums^[oli_niters * oli_2e00 + n] := integer32(q^.ptr)
                else
                  red^.sums^[oli_niters * oli_2e00 + k - 1] :=
                      integer32(q^.ptr);
          end;
      end;
    end;
end;

{ generate_jump - a jump (opcode jump, +2 bit 6 set) at the end of bb
  along its edge to target.  0x25E4EA, 0x90 bytes. }

procedure generate_jump(
    bb: bb_ptr_t;
    target: bb_ptr_t); options(val_param); internal;
var
  j: instr_ptr_t;
  e: fg_edge_ptr_t;
begin
  j := lir_$new_instruction(69);        { jump }
  j^.bb := bb;
  j^.h.b2_6 := true;
  e := bb^.succs;
  while e^.target <> target do
    e := e^.next_succ;
  j^.opnds[1].h.kind := operand$flow_graph_edge;
  j^.opnds[1].h.num := 1;
  j^.opnds[1].ptr := e;
  if bb^.first = nil then begin
    bb^.first := j;
    bb^.last := j;
    j^.next := nil;
    j^.prev := nil;
  end
  else begin
    bb^.last^.next := j;
    j^.prev := bb^.last;
    j^.next := nil;
    bb^.last := j;
  end;
end;

{ generate_jumps - the new blocks' jumps: the preheader to the
  prologue, the prologue to the body, the body to the first epilogue
  block, the body's tail back to the body; each epilogue block to the
  next and each tail to the loop's exit (bb l58); the last epilogue
  block to its tail.  0x25E57A, 0xDA bytes. }

procedure generate_jumps; internal;
var
  k: integer32;
begin
  generate_jump(oli_preheader, oli_prolog_bb);
  generate_jump(oli_prolog_bb, oli_body);
  generate_jump(oli_body, oli_epilog^[0]);
  generate_jump(oli_body_tail, oli_body);
  for k := 1 to oli_niters - 1 do begin
    generate_jump(oli_epilog^[k - 1], oli_epilog^[k]);
    generate_jump(oli_tails^[k - 1], oli_bb^.l58);
  end;
  generate_jump(oli_epilog^[oli_niters - 1], oli_tails^[oli_niters - 1]);
  generate_jump(oli_tails^[oli_niters - 1], oli_bb^.l58);
end;

{ generate_control_flow_instructions - the pipelined loop's tests of
  the counter (oli_decr's operand 2's live range): in the preheader an
  add of -(iters + niters - 1) setting the condition codes and a blo
  (squash mode 2) to the old loop, which remains for short trip counts;
  at the prologue's head a sub of iters + niters - 2 (a modify); in the
  body a sub of niters setting the codes, after the last instruction
  (not a control transfer) whose number does not pass the decrement's
  last iteration's, numbered so, and a bhs back to the body's tail
  where the branch's last iteration goes; in each epilogue block but
  the last an add of niters + 1 - k at its end setting the codes and a
  beq at its head to its tail.  0x25E654, 0x672 bytes: opcode and the
  `after' flag pushed as one longword where constant (pattern 105). }

procedure generate_control_flow_instructions; internal;
var
  i, p: instr_ptr_t;
  e: fg_edge_ptr_t;
  n, k, m: integer32;
begin
  i := lir_$optimizer_new_instruction(oli_preheader^.last, 79, false);  { add }
  i^.h.sets_cc := true;
  for m := 1 to i^.h.nopnds do
    i^.opnds[m].h.num := m;
  with i^.opnds[1] do begin
    h.rrp := [rrp$read];
    h.kind := operand$immediate;
    value := -(oli_iters + oli_niters - 1);
    link := nil;
    h.bytes := 4;
    h.count := 0;
  end;
  with i^.opnds[2] do begin
    ptr := oli_decr^.opnds[2].lts^.lr;
    h.rrp := [rrp$read];
    h.kind := operand$ip_reg;
  end;
  with i^.opnds[3] do begin
    value := lir_main_c4c;
    h.rrp := [rrp$read];
    h.kind := operand$ip_reg_like;
  end;
  with i^.opnds[4] do begin
    ptr := oli_rtn_v_ptr_t(oli_rtn)^.ip_cc;
    h.rrp := [rrp$write];
    h.kind := operand$ip_condition_codes;
  end;
  i := lir_$optimizer_new_instruction(i, 14, true);    { blo }
  i^.h.b3_7 := true;
  i^.h.b3_6 := false;
  for m := 1 to i^.h.nopnds do
    i^.opnds[m].h.num := m;
  e := oli_preheader^.succs;
  while e^.target <> oli_bb do
    e := e^.next_succ;
  with i^.opnds[1] do begin
    ptr := e;
    h.kind := operand$flow_graph_edge;
  end;
  with i^.opnds[2] do begin
    ptr := oli_rtn_v_ptr_t(oli_rtn)^.ip_cc;
    h.rrp := [rrp$read];
    h.kind := operand$ip_condition_codes;
  end;

  i := lir_$optimizer_new_instruction(oli_prolog_bb^.first, 81, false);  { sub }
  for m := 1 to i^.h.nopnds do
    i^.opnds[m].h.num := m;
  with i^.opnds[1] do begin
    h.rrp := [rrp$read];
    h.kind := operand$immediate;
    value := oli_iters + oli_niters - 2;
    link := nil;
    h.bytes := 4;
    h.count := 0;
  end;
  with i^.opnds[2] do begin
    ptr := oli_decr^.opnds[2].lts^.lr;
    h.rrp := [rrp$read, rrp$intend_to_modify];
    h.kind := operand$ip_reg;
  end;
  with i^.opnds[3] do begin
    ptr := oli_decr^.opnds[2].lts^.lr;
    h.rrp := [rrp$modify];
    h.kind := operand$ip_reg;
  end;

  n := new_seq_num(oli_iters - 1, oli_instr_v_ptr_t(oli_decr)^.unum,
      oli_decr^.opc);
  p := oli_body^.last;
  while (p <> nil) and then
        ((instruction_attributes[p^.opc].class in
          [class$branch, class$fp_branch, class$jump]) or else
         (oli_instr_v_ptr_t(p)^.unum > n)) do
    p := p^.prev;
  if p = nil then
    i := lir_$optimizer_new_instruction(oli_body^.first, 81, false)  { sub }
  else
    i := lir_$optimizer_new_instruction(p, 81, true);
  i^.h.sets_cc := true;
  i^.num := n;
  for m := 1 to i^.h.nopnds do
    i^.opnds[m].h.num := m;
  with i^.opnds[1] do begin
    h.rrp := [rrp$read];
    h.kind := operand$immediate;
    value := oli_niters;
    link := nil;
    h.bytes := 4;
    h.count := 0;
  end;
  with i^.opnds[2] do begin
    ptr := oli_decr^.opnds[2].lts^.lr;
    h.rrp := [rrp$read, rrp$intend_to_modify];
    h.kind := operand$ip_reg;
  end;
  with i^.opnds[3] do begin
    ptr := oli_decr^.opnds[2].lts^.lr;
    h.rrp := [rrp$modify];
    h.kind := operand$ip_reg;
  end;
  with i^.opnds[4] do begin
    ptr := oli_rtn_v_ptr_t(oli_rtn)^.ip_cc;
    h.rrp := [rrp$write];
    h.kind := operand$ip_condition_codes;
  end;

  n := new_seq_num(oli_iters - 1, oli_instr_v_ptr_t(oli_branch)^.unum,
      oli_branch^.opc);
  p := oli_body^.last;
  while (instruction_attributes[p^.opc].class in
      [class$branch, class$fp_branch, class$jump]) or else
      (oli_instr_v_ptr_t(p)^.unum > n) do
    p := p^.prev;
  i := lir_$optimizer_new_instruction(p, 15, true);    { bhs }
  i^.h.b3_7 := true;
  i^.h.b3_6 := false;
  i^.num := n;
  for m := 1 to i^.h.nopnds do
    i^.opnds[m].h.num := m;
  e := oli_body^.succs;
  while e^.target <> oli_body_tail do
    e := e^.next_succ;
  with i^.opnds[1] do begin
    ptr := e;
    h.kind := operand$flow_graph_edge;
  end;
  with i^.opnds[2] do begin
    ptr := oli_rtn_v_ptr_t(oli_rtn)^.ip_cc;
    h.rrp := [rrp$read];
    h.kind := operand$ip_condition_codes;
  end;

  for k := 1 to oli_niters - 1 do begin
    i := lir_$optimizer_new_instruction(oli_epilog^[k - 1]^.last, 79, false);
    i^.h.sets_cc := true;               { add }
    for m := 1 to i^.h.nopnds do
      i^.opnds[m].h.num := m;
    with i^.opnds[1] do begin
      h.rrp := [rrp$read];
      h.kind := operand$immediate;
      value := oli_niters + 1 - k;
      link := nil;
      h.bytes := 4;
      h.count := 0;
    end;
    with i^.opnds[2] do begin
      ptr := oli_decr^.opnds[2].lts^.lr;
      h.rrp := [rrp$read];
      h.kind := operand$ip_reg;
    end;
    with i^.opnds[3] do begin
      value := lir_main_c4c;
      h.rrp := [rrp$write];
      h.kind := operand$ip_reg_like;
    end;
    with i^.opnds[4] do begin
      ptr := oli_rtn_v_ptr_t(oli_rtn)^.ip_cc;
      h.rrp := [rrp$write];
      h.kind := operand$ip_condition_codes;
    end;
  end;
  for k := 1 to oli_niters - 1 do begin
    i := lir_$optimizer_new_instruction(oli_epilog^[k - 1]^.first, 19, true);
    i^.h.b3_7 := true;                  { beq }
    i^.h.b3_6 := false;
    for m := 1 to i^.h.nopnds do
      i^.opnds[m].h.num := m;
    e := oli_epilog^[k - 1]^.succs;
    while e^.target <> oli_tails^[k - 1] do
      e := e^.next_succ;
    with i^.opnds[1] do begin
      ptr := e;
      h.kind := operand$flow_graph_edge;
    end;
    with i^.opnds[2] do begin
      ptr := oli_rtn_v_ptr_t(oli_rtn)^.ip_cc;
      h.rrp := [rrp$read];
      h.kind := operand$ip_condition_codes;
    end;
  end;
end;

{ generate_ltss - every instruction of the new blocks completed
  (utils_$complete_copied_instr: their segments): the preheader, the
  prologue, the body, the body's tail, then each epilogue block and its
  tail.  0x25ECC6, 0xF0 bytes. }

procedure generate_ltss; internal;
var
  i: instr_ptr_t;
  k: integer32;
begin
  i := oli_preheader^.first;
  while i <> nil do begin
    utils_$complete_copied_instr(i);
    i := i^.next;
  end;
  i := oli_prolog_bb^.first;
  while i <> nil do begin
    utils_$complete_copied_instr(i);
    i := i^.next;
  end;
  i := oli_body^.first;
  while i <> nil do begin
    utils_$complete_copied_instr(i);
    i := i^.next;
  end;
  i := oli_body_tail^.first;
  while i <> nil do begin
    utils_$complete_copied_instr(i);
    i := i^.next;
  end;
  for k := 1 to oli_niters do begin
    i := oli_epilog^[k - 1]^.first;
    while i <> nil do begin
      utils_$complete_copied_instr(i);
      i := i^.next;
    end;
    i := oli_tails^[k - 1]^.first;
    while i <> nil do begin
      utils_$complete_copied_instr(i);
      i := i^.next;
    end;
  end;
end;

{ generate_birthpoints - the new blocks' exposed segments given their
  birthpoints (utils_$add_birthpoint): for the preheader and the
  prologue the loop's definition of a live range exposed at the loop's
  head (utils_$locate_definition); for the body, its tail, and each
  tail and epilogue block (last first) the first segment of the live
  range after it, up to the prologue in block order, that is first in
  the prologue (for the body's tail and the tails also in the body; for
  the epilogue blocks in any block up to the preheader) and not
  exposed, else the loop's definition as before; then each register's
  final segment in the loop not exposed gives the segments of its live
  range after it, before the body, that are first in their block and
  not exposed, as the birthpoints of the exposed segments it reaches
  (l28) and of the joins it feeds (l44's records).  0x25EDB6, 0x4A2
  bytes: the blocks' orders compared unsigned. }

procedure generate_birthpoints; internal;
label
  30, 40, 50;
var
  s, t, x: lts_ptr_t;
  b: bb_ptr_t;
  k: integer32;
  d: lts_ptr_t;
  done: boolean;
  y: oli_jbi_ptr_t;
begin
  s := oli_preheader^.exposed;
  while s <> nil do begin
    x := oli_bb^.exposed;
    while x <> nil do begin
      if x^.lr = s^.lr then begin
        d := utils_$locate_definition(s^.lr, oli_bb);
        utils_$add_birthpoint(d, oli_preheader, false);
        exit;
      end;
      x := x^.next_exposed;
    end;
    s := s^.next_exposed;
  end;
  s := oli_prolog_bb^.exposed;
  while s <> nil do begin
    x := oli_bb^.exposed;
    while x <> nil do begin
      if x^.lr = s^.lr then begin
        d := utils_$locate_definition(s^.lr, oli_bb);
        utils_$add_birthpoint(d, oli_prolog_bb, false);
        exit;
      end;
      x := x^.next_exposed;
    end;
    s := s^.next_exposed;
  end;
  s := oli_body^.exposed;
  while s <> nil do begin
    t := s^.next;
    while t <> nil do begin
      if t^.bb^.order > oli_prolog_bb^.order then
        exit;
      if t^.bb = oli_prolog_bb then
        if t^.f2.first_in_bb and then not t^.f2.exposed then begin
          utils_$add_birthpoint(t, oli_body, false);
          goto 30;
        end;
      t := t^.next;
    end;
    x := oli_bb^.exposed;
    while x <> nil do begin
      if x^.lr = s^.lr then begin
        d := utils_$locate_definition(s^.lr, oli_bb);
        utils_$add_birthpoint(d, oli_body, false);
        exit;
      end;
      x := x^.next_exposed;
    end;
  30:
    s := s^.next_exposed;
  end;
  s := oli_body_tail^.exposed;
  while s <> nil do begin
    t := s^.next;
    while t <> nil do begin
      if t^.bb^.order > oli_prolog_bb^.order then
        exit;
      if t^.f2.first_in_bb and not t^.f2.exposed then
        if (t^.bb = oli_prolog_bb) or else (t^.bb = oli_body) then begin
          utils_$add_birthpoint(t, oli_body_tail, false);
          goto 40;
        end;
      t := t^.next;
    end;
    x := oli_bb^.exposed;
    while x <> nil do begin
      if x^.lr = s^.lr then begin
        d := utils_$locate_definition(s^.lr, oli_bb);
        utils_$add_birthpoint(d, oli_body_tail, false);
        exit;
      end;
      x := x^.next_exposed;
    end;
  40:
    s := s^.next_exposed;
  end;
  for k := oli_niters downto 1 do begin
    b := oli_tails^[k - 1];
    s := b^.exposed;
    while s <> nil do begin
      done := false;
      t := s^.next;
      while t <> nil do begin
        if t^.bb^.order > oli_prolog_bb^.order then
          exit;
        if t^.f2.first_in_bb and not t^.f2.exposed then
          if (t^.bb = oli_body) or else (t^.bb = oli_prolog_bb) then begin
            utils_$add_birthpoint(t, b, false);
            done := true;
            exit;
          end;
        t := t^.next;
      end;
      if not done then begin
        x := oli_bb^.exposed;
        while x <> nil do begin
          if x^.lr = s^.lr then begin
            d := utils_$locate_definition(s^.lr, oli_bb);
            utils_$add_birthpoint(d, b, false);
            exit;
          end;
          x := x^.next_exposed;
        end;
      end;
      s := s^.next_exposed;
    end;
  end;
  for k := oli_niters downto 1 do begin
    b := oli_epilog^[k - 1];
    s := b^.exposed;
    while s <> nil do begin
      done := false;
      t := s^.next;
      while t <> nil do begin
        if t^.bb^.order > oli_prolog_bb^.order then
          exit;
        if t^.bb^.order <= oli_preheader^.order then
          if t^.f2.first_in_bb and then not t^.f2.exposed then begin
            utils_$add_birthpoint(t, b, false);
            done := true;
            exit;
          end;
        t := t^.next;
      end;
      if not done then begin
        x := oli_bb^.exposed;
        while x <> nil do begin
          if x^.lr = s^.lr then begin
            d := utils_$locate_definition(s^.lr, oli_bb);
            utils_$add_birthpoint(d, b, false);
            exit;
          end;
          x := x^.next_exposed;
        end;
      end;
      s := s^.next_exposed;
    end;
  end;
  s := oli_bb^.finals;
  while s <> nil do begin
    if not s^.f2.exposed then begin
      t := s^.next;
      while (t <> nil) and then (t^.bb^.order < oli_body^.order) do begin
        if t^.f2.first_in_bb and then not t^.f2.exposed then begin
          x := s^.l28;
          while x <> nil do begin
            utils_$add_birthpoint(t, x^.bb, false);
            x := x^.l28;
          end;
          y := s^.l44;
          while y <> nil do begin
            utils_$add_birthpoint(t, y^.instr^.bb, false);
            y := y^.next;
          end;
        end;
        t := t^.next;
      end;
    end;
    s := s^.next_final;
  end;
end;

{ modify_operand - operand o of a loop instruction recorded in m (o and
  its contents) and made to read a new live range of the kind of a's
  exposed segment's definition: o taken off its segment's readers (the
  segment off the loop's exposed and final lists when none remain), its
  new segment (l24 a, exposed and final in the loop) its own.
  0x25F258, 0x19C bytes: the new live range's segment count taken back
  down (lir_$new_lifetime_segment counted it). }

procedure modify_operand(
    m: oli_mod_ptr_t;
    o: opnd_ptr_t;
    a: oli_ivadj_ptr_t); options(val_param); internal;
var
  p: lts_ptr_t;
  u: opnd_ptr_t;
  lr: lr_ptr_t;
  e: lts_ptr_t;
begin
  m^.opnd := o;
  m^.save := o^;
  if o^.h.kind in [operand$ip_reg..operand$well_behaved_memory] then begin
    u := o^.lts^.refs;
    if u = o then
      o^.lts^.refs := u^.link
    else begin
      while u^.link <> o do
        u := u^.link;
      u^.link := u^.link^.link;
    end;
    if o^.lts^.refs = nil then begin
      if o^.lts^.f2.exposed then
        if oli_bb^.exposed = o^.lts then
          oli_bb^.exposed := oli_bb^.exposed^.next_exposed
        else begin
          p := oli_bb^.exposed;
          while p^.next_exposed <> o^.lts do
            p := p^.next_exposed;
          p^.next_exposed := p^.next_exposed^.next_exposed;
        end;
      if o^.lts^.f2.first_in_bb then
        if oli_bb^.finals = o^.lts then
          oli_bb^.finals := oli_bb^.finals^.next_final
        else begin
          p := oli_bb^.finals;
          while p^.next_final <> o^.lts do
            p := p^.next_final;
          p^.next_final := p^.next_final^.next_final;
        end;
    end;
  end;
  e := a^.lts;
  lr := lir_$new_live_range_for_kind(ord(e^.refs^.h.kind));
  o^.lts := lir_$new_lifetime_segment(lr);
  o^.h.kind := e^.refs^.h.kind;
  lr^.w56 := lr^.w56 - 1;
  o^.lts^.l24 := integer32(a);
  lr^.ltss := o^.lts;
  o^.lts^.next := nil;
  o^.lts^.l24 := integer32(a);
  o^.lts^.refs := o;
  o^.link := nil;
  o^.lts^.f2.exposed := true;
  o^.lts^.next_exposed := oli_bb^.exposed;
  oli_bb^.exposed := o^.lts;
  o^.lts^.f2.first_in_bb := true;
  o^.lts^.next_final := oli_bb^.finals;
  oli_bb^.finals := o^.lts;
end;

{ post_adds_a_loop_invariant_to - i adds a loop invariant to the value
  operand o holds: a postmodified load (operands 1 and 2, the address
  register and the displacement) or store (2 and 3), or an add or addi,
  whose other addend is a constant (the kinds [0, 12..14, 16..23, 28]),
  or a register exposed and first in the loop (defined outside it).
  0x25F3F4, 0xE0 bytes. }

function post_adds_a_loop_invariant_to(
    i: instr_ptr_t;
    o: opnd_ptr_t): boolean; options(val_param); internal;
label
  99;
var
  k: integer32;
begin
  post_adds_a_loop_invariant_to := false;
  if instruction_attributes[i^.opc].class = class$load then begin
    if i^.h.modify <> 1 then
      goto 99;
    if o^.h.num = 1 then
      k := 2
    else if o^.h.num = 2 then
      k := 1
    else
      goto 99;
  end
  else if instruction_attributes[i^.opc].class = class$store then begin
    if i^.h.modify <> 1 then
      goto 99;
    if o^.h.num = 2 then
      k := 3
    else if o^.h.num = 3 then
      k := 2
    else
      goto 99;
  end
  else if (i^.opc = 79) or else (i^.opc = 137) then begin   { add, addi }
    if o^.h.num = 1 then
      k := 2
    else if o^.h.num = 2 then
      k := 1
    else
      goto 99;
  end
  else
    goto 99;
  if (i^.opnds[k].h.kind in oli_not_reg) or else
     ((i^.opnds[k].h.kind in [operand$ip_reg..operand$well_behaved_memory])
      and then i^.opnds[k].lts^.f2.exposed
      and then i^.opnds[k].lts^.f2.first_in_bb) then
    post_adds_a_loop_invariant_to := true;
99:
end;

{ adds_unscaled_loop_invariant - i, a reader of an induction variable
  through operand o, adds an unscaled loop invariant to it: a load or
  store not postmodified, or an add or addi, whose other addend (as
  post_adds_a_loop_invariant_to's) is a constant or a register defined
  outside the loop, and not scaled (+2 bits 5..4 zero).  0x25F4D4, 0xE6
  bytes. }

function adds_unscaled_loop_invariant(
    i: instr_ptr_t;
    o: opnd_ptr_t): boolean; options(val_param); internal;
label
  99;
var
  k: integer32;
begin
  adds_unscaled_loop_invariant := false;
  if instruction_attributes[i^.opc].class = class$load then begin
    if i^.h.modify = 1 then
      goto 99;
    if o^.h.num = 1 then
      k := 2
    else
      k := 1;
  end
  else if instruction_attributes[i^.opc].class = class$store then begin
    if i^.h.modify = 1 then
      goto 99;
    if o^.h.num = 2 then
      k := 3
    else
      k := 2;
  end
  else if (i^.opc = 79) or else (i^.opc = 137) then begin   { add, addi }
    if o^.h.num = 1 then
      k := 2
    else
      k := 1;
  end
  else
    goto 99;
  if not (i^.opnds[k].h.kind in oli_not_reg) then begin
    if not (i^.opnds[k].h.kind in [operand$ip_reg..
        operand$well_behaved_memory]) then
      goto 99;
    if not i^.opnds[k].lts^.f2.exposed then
      goto 99;
    if not i^.opnds[k].lts^.f2.first_in_bb then
      goto 99;
  end;
  if i^.opnds[k].h.count = 0 then
    adds_unscaled_loop_invariant := true;
99:
end;

{ find_other_addend - the operand that adds to o in i (as
  post_adds_a_loop_invariant_to finds it).  0x25F5BA, 0x90 bytes: k
  not set for another opcode (kept). }

function find_other_addend(
    i: instr_ptr_t;
    o: opnd_ptr_t): opnd_ptr_t; options(val_param); internal;
var
  k: integer32;
begin
  if instruction_attributes[i^.opc].class = class$load then
    if o^.h.num = 1 then
      k := 2
    else
      k := 1
  else if instruction_attributes[i^.opc].class = class$store then
    if o^.h.num = 2 then
      k := 3
    else
      k := 2
  else if (i^.opc = 79) or else (i^.opc = 137) then   { add, addi }
    if o^.h.num = 1 then
      k := 2
    else
      k := 1;
  find_other_addend := addr(i^.opnds[k]);
end;

{ adjust_induction_vars - for each register live range final in the
  loop (but the counter) whose segment is one of iv's confirmed
  induction lts (kind 2), an adjustment record (kind 6, on
  oli_ivadjs): its segment exposed at the loop's head (the first of
  its live range's list from the final one that is exposed, nil when
  that is not in the loop), the iteration 0 and its live range.  When
  the definition (o) adds a loop invariant to an earlier operand of the
  same induction variable after the address is used (post_adds_a_loop_
  invariant_to) and each reader adds an unscaled one, the other addends
  are modified to read new live ranges standing for the adjustment
  (mods, modify_operand: the definition's first, def); else an add (an
  addi for a floating one) after the loop's last instruction before
  the control transfers, from a new live range (exposed and final, l24
  the record) to the final segment's live range (a modify: a new final
  segment before it in the live range's list).  Without an exposed
  segment in the loop the final adjustment is the constant 0.
  0x25F64A, 0x4AC bytes: the 10 bytes of final.kind, final.value and
  mods stored from a code constant (pattern 117); the earlier operand
  (p) not set when there is none (kept). }

procedure adjust_induction_vars; internal;
label
  10, 20;
var
  s, nx, e, ns, x: lts_ptr_t;
  l: iv_lts_ptr_t;
  p: opnd_ptr_t;
  a: oli_ivadj_ptr_t;
  o, u: opnd_ptr_t;
  i, j, at, ni: instr_ptr_t;
  m: oli_mod_ptr_t;
  k: integer32;
  lr: lr_ptr_t;
begin
  oli_ivadjs := nil;
  s := oli_bb^.finals;
  while s <> nil do begin
    nx := s^.next_final;
    if s^.l24 = 0 then
      goto 20;
    if s^.lr = oli_counter then
      goto 20;
    l := iv_lts_ptr_t(s^.l24);
    if l^.h.kind <> 2 then
      goto 20;
    e := s;
    while not e^.f2.exposed and then (e^.next <> nil) do
      e := e^.next;
    a := mrh_$alloc(oli_heap, 48);
    a^.h.kind := 6;
    a^.next := oli_ivadjs;
    oli_ivadjs := a;
    a^.it := 0;
    a^.ilts := s;
    if not (e^.f2.exposed and (e^.bb = oli_bb)) then begin
      a^.lts := nil;
      a^.final.kind := 3;
      a^.final.value := 0;
      a^.mods := nil;
      goto 20;
    end;
    a^.lts := e;
    a^.lr := e^.lr;
    o := s^.refs;
    i := utils_ins_$operands_instruction(o);
    for k := o^.h.num - 1 downto 1 do
      if i^.opnds[k].h.kind in [operand$ip_reg..operand$well_behaved_memory]
          then begin
        x := i^.opnds[k].lts;
        if x^.l24 <> 0 then
          if iv_lts_ptr_t(x^.l24)^.ivar = l^.ivar then begin
            p := addr(i^.opnds[k]);
            exit;
          end;
      end;
    if not post_adds_a_loop_invariant_to(i, p) then
      goto 10;
    u := o^.link;
    while u <> nil do begin
      j := utils_ins_$operands_instruction(u);
      if not adds_unscaled_loop_invariant(j, u) then
        goto 10;
      u := u^.link;
    end;
    a^.incr := nil;
    m := mrh_$alloc(oli_heap, 32);
    m^.next := nil;
    a^.mods := m;
    m^.def := true;
    m^.done := false;
    modify_operand(m, find_other_addend(i, p), a);
    u := o^.link;
    while u <> nil do begin
      j := utils_ins_$operands_instruction(u);
      m := mrh_$alloc(oli_heap, 32);
      m^.next := a^.mods;
      a^.mods := m;
      m^.done := false;
      m^.def := false;
      modify_operand(m, find_other_addend(j, u), a);
      u := u^.link;
    end;
    goto 20;
  10:
    at := oli_bb^.last;
    while instruction_attributes[at^.opc].class in
        [class$branch, class$fp_branch, class$jump] do
      at := at^.prev;
    if o^.h.kind = operand$ip_reg then
      ni := lir_$optimizer_new_instruction(at, 79, true)     { add }
    else
      ni := lir_$optimizer_new_instruction(at, 137, true);   { addi }
    a^.incr := ni;
    a^.mods := nil;
    for k := 1 to ni^.h.nopnds do
      ni^.opnds[k].h.num := k;
    lr := lir_$new_live_range_for_kind(ord(o^.h.kind));
    ni^.opnds[1].lts := lir_$new_lifetime_segment(lr);
    ni^.opnds[1].lts^.bb := s^.bb;
    ni^.opnds[1].lts^.l24 := integer32(a);
    lr^.ltss := ni^.opnds[1].lts;
    ni^.opnds[1].lts^.refs := addr(ni^.opnds[1]);
    ni^.opnds[1].lts^.l24 := integer32(a);
    ni^.opnds[1].lts^.next_exposed := oli_bb^.exposed;
    oli_bb^.exposed := ni^.opnds[1].lts;
    ni^.opnds[1].lts^.f2.exposed := true;
    ni^.opnds[1].lts^.next_final := oli_bb^.finals;
    oli_bb^.finals := ni^.opnds[1].lts;
    ni^.opnds[1].lts^.f2.first_in_bb := true;
    ni^.opnds[1].link := nil;
    ni^.opnds[1].lts^.next := nil;
    ni^.opnds[1].h.rrp := [rrp$read];
    ni^.opnds[1].h.kind := o^.h.kind;
    ni^.opnds[2].lts := s;
    s^.f2.first_in_bb := false;
    u := s^.refs;
    while u^.link <> nil do
      u := u^.link;
    u^.link := addr(ni^.opnds[2]);
    ni^.opnds[2].link := nil;
    ni^.opnds[2].h.rrp := [rrp$read, rrp$intend_to_modify];
    ni^.opnds[2].h.kind := o^.h.kind;
    ns := lir_$new_lifetime_segment(s^.lr);
    ni^.opnds[3].lts := ns;
    ns^.refs := addr(ni^.opnds[3]);
    ni^.opnds[3].link := nil;
    ns^.l24 := s^.l24;
    ns^.f2.first_in_bb := true;
    ns^.bb := oli_bb;
    s^.f2.first_in_bb := false;
    ns^.next_final := s^.next_final;
    s^.next_final := nil;
    if oli_bb^.finals = s then
      oli_bb^.finals := ns
    else begin
      x := oli_bb^.finals;
      while x^.next_final <> s do
        x := x^.next_final;
      x^.next_final := ns;
    end;
    x := s^.lr^.ltss;
    if x = s then begin
      ns^.next := s;
      s^.lr^.ltss := ns;
    end
    else begin
      while x^.next <> s do
        x := x^.next;
      ns^.next := x^.next;
      x^.next := ns;
    end;
    ni^.opnds[3].h.rrp := [rrp$modify];
    ns^.rrp := ns^.rrp + [rrp$modify];
    ni^.opnds[3].h.kind := o^.h.kind;
  20:
    s := nx;
  end;
end;

{ restore_induction_vars - adjust_induction_vars undone: each modified
  operand's new segment taken off the loop's exposed and final lists and
  its live range off the routine's list, the operand's contents put
  back and the operand put back first among its segment's readers (the
  segment back on the lists if it had none); each add taken out of the
  loop with its new live range and segments, operand 2's segment final
  again in place of operand 3's and no longer read by it, operand 3's
  segment off its live range's list.  0x25FB04, 0x370 bytes. }

procedure restore_induction_vars; internal;
var
  a: oli_ivadj_ptr_t;
  m: oli_mod_ptr_t;
  p, s: lts_ptr_t;
  l, lr: lr_ptr_t;
  o, u: opnd_ptr_t;
  i: instr_ptr_t;
begin
  a := oli_ivadjs;
  while a <> nil do begin
    if a^.mods <> nil then begin
      m := a^.mods;
      while m <> nil do begin
        p := oli_bb^.exposed;
        if p = m^.opnd^.lts then
          oli_bb^.exposed := p^.next_exposed
        else begin
          while p^.next_exposed <> m^.opnd^.lts do
            p := p^.next_exposed;
          p^.next_exposed := p^.next_exposed^.next_exposed;
        end;
        p := oli_bb^.finals;
        if p = m^.opnd^.lts then
          oli_bb^.finals := p^.next_final
        else begin
          while p^.next_final <> m^.opnd^.lts do
            p := p^.next_final;
          p^.next_final := p^.next_final^.next_final;
        end;
        l := oli_rtn^.lrs;
        if l = m^.opnd^.lts^.lr then
          oli_rtn^.lrs := l^.next
        else begin
          while (l <> nil) and then (l^.next <> m^.opnd^.lts^.lr) do
            l := l^.next;
          if l^.next = oli_rtn^.lrs_last then
            oli_rtn^.lrs_last := l;
          l^.next := l^.next^.next;
        end;
        m^.opnd^ := m^.save;
        o := m^.opnd;
        if o^.h.kind in [operand$ip_reg..operand$well_behaved_memory] then
            begin
          s := o^.lts;
          if s^.refs = nil then begin
            if s^.f2.exposed then begin
              s^.next_exposed := oli_bb^.exposed;
              oli_bb^.exposed := o^.lts;
            end;
            s := o^.lts;
            if s^.f2.first_in_bb then begin
              s^.next_final := oli_bb^.finals;
              oli_bb^.finals := o^.lts;
            end;
          end;
          s := o^.lts;
          m^.opnd^.link := s^.refs;
          s^.refs := m^.opnd;
        end;
        m := m^.next;
      end;
    end
    else if a^.incr <> nil then begin
      i := a^.incr;
      if i^.prev <> nil then
        i^.prev^.next := i^.next
      else
        oli_bb^.first := i^.next;
      if i^.next <> nil then
        i^.next^.prev := i^.prev
      else
        oli_bb^.last := i^.prev;
      s := i^.opnds[1].lts;
      l := oli_rtn^.lrs;
      if l = s^.lr then
        oli_rtn^.lrs := l^.next
      else begin
        while (l <> nil) and then (l^.next <> s^.lr) do
          l := l^.next;
        if l^.next = oli_rtn^.lrs_last then
          oli_rtn^.lrs_last := l;
        l^.next := l^.next^.next;
      end;
      p := oli_bb^.exposed;
      if p = i^.opnds[1].lts then
        oli_bb^.exposed := oli_bb^.exposed^.next_exposed
      else begin
        while p^.next_exposed <> i^.opnds[1].lts do
          p := p^.next_exposed;
        p^.next_exposed := i^.opnds[1].lts^.next_exposed;
      end;
      p := oli_bb^.finals;
      if p = i^.opnds[1].lts then
        oli_bb^.finals := oli_bb^.finals^.next_final
      else begin
        while p^.next_final <> i^.opnds[1].lts do
          p := p^.next_final;
        p^.next_final := i^.opnds[1].lts^.next_final;
      end;
      i^.opnds[2].lts^.f2.first_in_bb := true;
      p := oli_bb^.finals;
      if p = i^.opnds[3].lts then begin
        oli_bb^.finals := i^.opnds[2].lts;
        i^.opnds[2].lts^.next_final := p^.next_final;
      end
      else begin
        while p^.next_final <> i^.opnds[3].lts do
          p := p^.next_final;
        i^.opnds[2].lts^.next_final := i^.opnds[3].lts^.next_final;
        p^.next_final := i^.opnds[2].lts;
      end;
      u := i^.opnds[2].lts^.refs;
      if u = addr(i^.opnds[2]) then
        i^.opnds[2].lts^.refs := u^.link
      else begin
        while u^.link <> addr(i^.opnds[2]) do
          u := u^.link;
        u^.link := u^.link^.link;
      end;
      s := i^.opnds[3].lts;
      lr := s^.lr;
      p := lr^.ltss;
      if p = s then
        lr^.ltss := s^.next
      else begin
        while p^.next <> s do
          p := p^.next;
        p^.next := s^.next;
      end;
    end;
    a := a^.next;
  end;
end;

{ materialize_induction_variable_increments - each adjustment with an
  exposed segment given its induction variable's increment (mv) and,
  with more than two iterations, (iters - 1) increments as its final
  adjustment (else the increment), each elaborated at the prologue's
  end (iv_utils_: a live range, an operand or a constant); then the
  prologue's instructions numbered 0, its last initialization the last
  one before its control transfers when none was added.  0x25FE74,
  0x26A bytes: the kinds by jump tables (kind 0 a nil pointer). }

procedure materialize_induction_variable_increments; internal;
var
  a: oli_ivadj_ptr_t;
  l: iv_lts_ptr_t;
  i: instr_ptr_t;
  op: opnd_ptr_t;
  value: integer32;
  lr: lr_ptr_t;
  c, m, e: iv_expr_ptr_t;
  kind: integer;
  k: 0..31;
begin
  a := oli_ivadjs;
  while a <> nil do begin
    if a^.lts <> nil then begin
      l := iv_lts_ptr_t(a^.lts^.l24);
      e := iv_utils_$duplicate_expression(l^.ivar^.incr);
      e := iv_utils_$canonicalize_expression(e);
      k := l^.ivar^.f48.kind;
      e := iv_utils_$elaborate_expression(e, k, oli_add_opc[k], 1);
      iv_utils_$live_range_from_elaborated_expression(e, oli_prolog_bb, lr,
          value, op, kind);
      a^.mv.kind := kind;
      case kind of
        1: a^.mv.ptr := lr;
        3: a^.mv.value := value;
        2: a^.mv.ptr := op;
        0: a^.mv.ptr := nil;
        otherwise
      end;
      iv_utils_$delete_expression(e);
      if oli_iters > 2 then begin
        c := iv_utils_$create_value_expression(oli_iters - 1);
        e := iv_utils_$duplicate_expression(l^.ivar^.incr);
        m := iv_utils_$create_mul_expression(e, c);
        m := iv_utils_$canonicalize_expression(m);
        k := l^.ivar^.f48.kind;
        e := iv_utils_$elaborate_expression(m, k, oli_add_opc[k], 1);
        iv_utils_$live_range_from_elaborated_expression(e, oli_prolog_bb, lr,
            value, op, kind);
        a^.final.kind := kind;
        case kind of
          1: a^.final.ptr := lr;
          3: a^.final.value := value;
          2: a^.final.ptr := op;
          0: a^.final.ptr := nil;
          otherwise
        end;
        iv_utils_$delete_expression(e);
      end
      else
        a^.final := a^.mv;
    end;
    a := a^.next;
  end;
  i := oli_prolog_bb^.first;
  while i <> nil do begin
    i^.num := 0;
    if i^.next <> nil then
      if instruction_attributes[i^.next^.opc].class in
          [class$branch, class$fp_branch, class$jump] then
        if oli_prolog_last = nil then
          if not (instruction_attributes[i^.opc].class in
              [class$branch, class$fp_branch, class$jump]) then
            oli_prolog_last := i;
    i := i^.next;
  end;
end;

{ reduce_partial_sums - an add of partial sums a and b of class cls (0
  integer add, 1 single adds, 2 double addd, a pair's halves too) after
  at, into dst (a modify of the input it is, intend to modify) or a new
  live range: the result's live range; at the new instruction.
  0x2600DE, 0x2F0 bytes: for another class the result and at take what
  the registers hold (kept). }

function reduce_partial_sums(
    a: lr_ptr_t;
    b: lr_ptr_t;
    dst: lr_ptr_t;
    cls: integer;
    var at: instr_ptr_t): lr_ptr_t; options(val_param); internal;
var
  i: instr_ptr_t;
begin
  case cls of
    0: begin
      i := lir_$optimizer_new_instruction(at, 79, true);   { add }
      with i^.opnds[1] do begin
        h.num := 1;
        h.kind := operand$ip_reg;
        h.rrp := [rrp$read];
        ptr := a;
      end;
      with i^.opnds[2] do begin
        h.num := 2;
        h.kind := operand$ip_reg;
        h.rrp := [rrp$read];
        ptr := b;
      end;
      with i^.opnds[3] do begin
        h.num := 3;
        h.kind := operand$ip_reg;
        h.rrp := [rrp$write];
      end;
      if dst = nil then
        i^.opnds[3].ptr := lir_$new_live_range_for_kind(1)
      else begin
        i^.opnds[3].ptr := dst;
        if dst = a then begin
          i^.opnds[1].h.intend_to_modify := true;
          i^.opnds[3].h.rrp := [rrp$modify];
        end
        else if dst = b then begin
          i^.opnds[2].h.intend_to_modify := true;
          i^.opnds[3].h.rrp := [rrp$modify];
        end;
      end;
      reduce_partial_sums := i^.opnds[3].ptr;
    end;
    1: begin
      i := lir_$optimizer_new_instruction(at, 154, true);  { adds }
      with i^.opnds[1] do begin
        h.num := 1;
        h.kind := operand$fp_reg;
        h.rrp := [rrp$read];
        ptr := a;
      end;
      with i^.opnds[2] do begin
        h.num := 2;
        h.kind := operand$fp_reg;
        h.rrp := [rrp$read];
        ptr := b;
      end;
      with i^.opnds[3] do begin
        h.num := 3;
        h.kind := operand$fp_reg;
        h.rrp := [rrp$write];
      end;
      if dst = nil then
        i^.opnds[3].ptr := lir_$new_live_range_for_kind(2)
      else begin
        i^.opnds[3].ptr := dst;
        if dst = a then begin
          i^.opnds[1].h.intend_to_modify := true;
          i^.opnds[3].h.rrp := [rrp$modify];
        end
        else if dst = b then begin
          i^.opnds[2].h.intend_to_modify := true;
          i^.opnds[3].h.rrp := [rrp$modify];
        end;
      end;
      reduce_partial_sums := i^.opnds[3].ptr;
    end;
    2: begin
      i := lir_$optimizer_new_instruction(at, 171, true);  { addd }
      with i^.opnds[1] do begin
        h.num := 1;
        h.kind := operand$fp_reg_pair;
        h.rrp := [rrp$fp_reg_even_only, rrp$read];
        ptr := a;
      end;
      with i^.opnds[2] do begin
        h.num := 2;
        h.kind := operand$fp_reg_pair;
        h.rrp := [rrp$fp_reg_even_only, rrp$read];
        ptr := b;
      end;
      with i^.opnds[3] do begin
        h.num := 3;
        h.kind := operand$fp_reg_pair;
        h.rrp := [rrp$fp_reg_even_only, rrp$write];
      end;
      if dst = nil then
        i^.opnds[3].ptr := lir_$new_live_range_fp_reg_pair
      else
        i^.opnds[3].ptr := dst;
      with i^.opnds[4] do begin
        h.num := 4;
        h.kind := operand$fp_reg_pair;
        h.rrp := [rrp$fp_reg_odd_only, rrp$read];
        ptr := a^.mate;
      end;
      with i^.opnds[5] do begin
        h.num := 5;
        h.kind := operand$fp_reg_pair;
        h.rrp := [rrp$fp_reg_odd_only, rrp$read];
        ptr := b^.mate;
      end;
      with i^.opnds[6] do begin
        h.num := 6;
        h.kind := operand$fp_reg_pair;
        h.rrp := [rrp$fp_reg_odd_only, rrp$write];
        ptr := lr_ptr_t(i^.opnds[3].ptr)^.mate;
      end;
      if dst <> nil then
        if (dst = a) or else (dst = b) then begin
          if dst = a then begin
            i^.opnds[1].h.intend_to_modify := true;
            i^.opnds[4].h.intend_to_modify := true;
          end
          else begin
            i^.opnds[2].h.intend_to_modify := true;
            i^.opnds[5].h.intend_to_modify := true;
          end;
          with i^.opnds[3] do begin
            h.rrp :=
                h.rrp - [rrp$write] + [rrp$modify];
          end;
          with i^.opnds[6] do begin
            h.rrp :=
                h.rrp - [rrp$write] + [rrp$modify];
          end;
        end;
      reduce_partial_sums := i^.opnds[3].ptr;
    end;
    otherwise
  end;
  at := i;
end;

{ add_reduction_partial_sums - in each tail block, after its last
  instruction before the control transfers, each reduction's partial
  sums of that column (one by iteration) added together into the
  reduction's live range: with two iterations one add; else pairwise
  into new live ranges (an odd last one carried), and the pairs again,
  until two are left for the final add.  0x2603CE, 0x250 bytes: the
  scratch table's size the iteration count's low word times 4 (pattern
  140); an odd last sum is taken from the column of the sums' count so
  far, not this tail's column (kept). }

procedure add_reduction_partial_sums; internal;
label
  10, 20, 30, 40;
var
  at: instr_ptr_t;
  v: oli_longs_ptr_t;
  c, k, j, n, src: integer32;
  r: oli_red_ptr_t;
begin
  v := mrh_$alloc(oli_heap, oli_iters * 4);
  for c := 0 to oli_niters - 1 do begin
    at := oli_tails^[c]^.last;
    while (at <> nil) and then
          (instruction_attributes[at^.opc].class in
          [class$branch, class$fp_branch, class$jump]) do
      at := at^.prev;
    r := oli_reductions;
    while r <> nil do begin
      for k := 0 to oli_iters - 1 do
        v^[k] := 0;
      if oli_iters = 2 then begin
        discard(reduce_partial_sums(lr_ptr_t(r^.sums^[c]),
            lr_ptr_t(r^.sums^[c + oli_niters]), r^.lr, r^.cls, at));
        goto 30;
      end;
      j := 0;
      n := 0;
      repeat
        if j >= oli_iters then
          exit;
        if j + 1 >= oli_iters then begin
          v^[n] := r^.sums^[j * oli_niters + n];
          n := n + 1;
          exit;
        end;
        v^[n] := integer32(reduce_partial_sums(
            lr_ptr_t(r^.sums^[j * oli_niters + c]),
            lr_ptr_t(r^.sums^[(j + 1) * oli_niters + c]),
            lir_$new_live_range_for_kind(oli_red_okind[r^.cls]), r^.cls, at));
        j := j + 2;
        n := n + 1;
      until false;
  10:
      v^[n] := 0;
  20:
      if n = 1 then
        goto 30;
      if n = 2 then begin
        discard(reduce_partial_sums(lr_ptr_t(v^[0]), lr_ptr_t(v^[1]), r^.lr,
            r^.cls, at));
        goto 30;
      end;
      src := 0;
      n := 0;
  40:
      if v^[src] = 0 then
        goto 10;
      if v^[src + 1] = 0 then begin
        v^[n] := v^[src];
        n := n + 1;
        v^[n] := 0;
        goto 20;
      end;
      v^[n] := integer32(reduce_partial_sums(lr_ptr_t(v^[src]),
          lr_ptr_t(v^[src + 1]),
          lir_$new_live_range_for_kind(oli_red_okind[r^.cls]), r^.cls, at));
      src := src + 2;
      n := n + 1;
      goto 40;
  30:
      r := r^.next;
    end;
  end;
end;

{ copy_to_end_of - the scheduled instructions copied for the overlapped
  iteration it (oli_2e24, the copy's iteration, counted on by the
  interval's iterations when it repeats): those whose stage falls in
  the prologue into the prologue, those in the body into the body, and
  the rest into each tail from the first one the copy reaches (k, 0
  the prologue and the body), each copy made five-operand when paired
  and given its live ranges.  0x26061E, 0x232 bytes. }

procedure copy_to_end_of(
    it: integer32); options(val_param); internal;
var
  x: instr_ptr_t;
  k, n, m, c: integer32;
  t: instr_ptr_t;
begin
  if it <> oli_2e00 then begin
    oli_2e00 := it;
    oli_2e24 := it;
  end
  else
    oli_2e24 := oli_2e24 + oli_iters;
  if oli_iters - 2 + oli_niters >= oli_2e24 then
    k := 1
  else
    k := oli_2e24 + 1 - (oli_iters - 2 + oli_niters);
  n := 1;
  while (oli_sched_list[n] <> nil) and then
        (oli_iter[oli_sched_list[n]^.num] + oli_2e24 <= oli_iters - 1) do begin
    t := oli_sched_list[n];
    x := add_instruction_in_sequence(oli_2e24, t, n, oli_prolog_bb);
    if oli_paired[t^.num] then
      five_oppify(x, oli_instr_v_ptr_t(t)^.unum);
    fill_in_live_ranges(x, t, oli_2e24, 0);
    n := n + 1;
  end;
  while (oli_sched_list[n] <> nil) and then
        (oli_iter[oli_sched_list[n]^.num] + oli_2e24 <=
        oli_iters - 1 + oli_niters) do begin
    t := oli_sched_list[n];
    x := add_instruction_in_sequence(oli_2e24, t, n, oli_body);
    if oli_paired[t^.num] then
      five_oppify(x, oli_instr_v_ptr_t(t)^.unum);
    fill_in_live_ranges(x, t, oli_2e24, 0);
    n := n + 1;
  end;
  m := n;
  for c := k to oli_niters do begin
    n := m;
    while oli_sched_list[n] <> nil do begin
      t := oli_sched_list[n];
      x := add_instruction_in_sequence(oli_2e24, t, n, oli_tails^[c - 1]);
      if oli_paired[t^.num] then
        five_oppify(x, oli_instr_v_ptr_t(t)^.unum);
      fill_in_live_ranges(x, t, oli_2e24, c);
      n := n + 1;
    end;
  end;
end;

{ build_bbs_and_fges - the pipelined loop's blocks and edges: a
  preheader taking the loop head's edges from outside (fg_utils_$
  separate_loop_header_edges) and an edge to the old loop, the
  prologue, the body, the body's tail (an edge back to the body), and
  for each iteration an epilogue block (from the body or the previous
  one) with an edge to its tail and each tail an edge to the loop's
  exit (bb l58); then the blocks' code order (next, +118) and the
  reverse order (next114): the preheader, the prologue, the body, its
  tail, then the epilogue blocks and tails alternating, before the old
  loop.  0x260850, 0x202 bytes: lir_$add_flow_graph_edge's result
  dropped. }

procedure build_bbs_and_fges; internal;
var
  e: fg_edge_ptr_t;
  prev, a, b, p: bb_ptr_t;
  k: integer32;
begin
  oli_preheader := lir_$new_basic_block;
  e := fg_utils_$separate_loop_header_edges(oli_bb, oli_bb, false);
  oli_preheader^.preds := e;
  while e <> nil do begin
    e^.target := oli_preheader;
    e := e^.next_pred;
  end;
  discard(lir_$add_flow_graph_edge(oli_preheader, oli_bb));
  oli_prolog_bb := lir_$new_basic_block;
  discard(lir_$add_flow_graph_edge(oli_preheader, oli_prolog_bb));
  oli_body := lir_$new_basic_block;
  discard(lir_$add_flow_graph_edge(oli_prolog_bb, oli_body));
  oli_body_tail := lir_$new_basic_block;
  discard(lir_$add_flow_graph_edge(oli_body, oli_body_tail));
  discard(lir_$add_flow_graph_edge(oli_body_tail, oli_body));
  prev := oli_body;
  for k := 1 to oli_niters do begin
    a := lir_$new_basic_block;
    b := lir_$new_basic_block;
    oli_tails^[k - 1] := b;
    oli_epilog^[k - 1] := a;
    discard(lir_$add_flow_graph_edge(prev, a));
    discard(lir_$add_flow_graph_edge(a, b));
    discard(lir_$add_flow_graph_edge(b, oli_bb^.l58));
    prev := a;
  end;
  oli_preheader^.next114 := oli_bb^.next114;
  p := oli_bb;
  for k := oli_niters downto 1 do begin
    p^.next114 := oli_tails^[k - 1];
    oli_tails^[k - 1]^.next := p;
    oli_epilog^[k - 1]^.next := oli_tails^[k - 1];
    oli_tails^[k - 1]^.next114 := oli_epilog^[k - 1];
    p := oli_epilog^[k - 1];
  end;
  oli_epilog^[0]^.next114 := oli_body_tail;
  oli_body_tail^.next := oli_epilog^[0];
  oli_body_tail^.next114 := oli_body;
  oli_body^.next := oli_body_tail;
  oli_body^.next114 := oli_prolog_bb;
  oli_prolog_bb^.next := oli_body;
  oli_prolog_bb^.next114 := oli_preheader;
  oli_preheader^.next := oli_prolog_bb;
  oli_preheader^.next114^.next := oli_preheader;
end;

{ mark_buckets - each body instruction whose sequence number less its
  unit is its successor's (the same cycle) marked grouped (+0 bit 2:
  they issue together).  0x260A52, 0x72 bytes. }

procedure mark_buckets; internal;
var
  i: instr_ptr_t;
  n: integer32;
begin
  i := oli_body^.first;
  while i <> nil do begin
    if i^.next <> nil then begin
      n := oli_instr_v_ptr_t(i)^.unum - fu_of(i^.opc);
      if oli_instr_v_ptr_t(i^.next)^.unum - fu_of(i^.next^.opc) = n then
        i^.h.grouped := true;
    end;
    i := i^.next;
  end;
end;

{ move_from_body_to_tail - the body instruction after i moved to the
  body's tail, after last (at its head when nil); last the moved one.
  0x260AC4, 0x86 bytes. }

procedure move_from_body_to_tail(
    i: instr_ptr_t;
    var last: instr_ptr_t); options(val_param); internal;
var
  n: instr_ptr_t;
begin
  n := i^.next;
  n^.next^.prev := i;
  i^.next := n^.next;
  if last = nil then begin
    oli_body_tail^.first^.prev := n;
    n^.next := oli_body_tail^.first;
    n^.prev := nil;
    oli_body_tail^.first := n;
  end
  else begin
    last^.next^.prev := n;
    n^.next := last^.next;
    n^.prev := last;
    last^.next := n;
  end;
  n^.bb := oli_body_tail;
  last := n;
end;

{ fill_in_tail - the body's instructions after the bhs's cycle up to its
  closing jump moved to the body's tail (they run once more when the
  loop goes round), a copy of each (back to its opcode, un_five_oppify;
  its register and memory operands' live ranges kept) put at the head
  of the first epilogue block.  0x260B4A, 0xF0 bytes. }

procedure fill_in_tail; internal;
var
  i, c: instr_ptr_t;
  last: instr_ptr_t;
  k: integer32;
begin
  i := oli_body^.last;
  while i^.opc <> 15 do                 { bhs }
    i := i^.prev;
  while oli_instr_v_ptr_t(i^.next)^.unum - fu_of(i^.next^.opc) =
      oli_instr_v_ptr_t(i)^.unum - fu_of(i^.opc) do
    i := i^.next;
  last := nil;
  while i^.next^.opc <> 69 do begin     { jump }
    un_five_oppify(i^.next);
    c := utils_$copy_instr_template_to_bb_head(i^.next, oli_epilog^[0]);
    for k := 1 to i^.next^.h.nopnds do
      if i^.next^.opnds[k].h.kind in [operand$ip_reg..
          operand$well_behaved_memory] then
        c^.opnds[k].ptr := i^.next^.opnds[k].ptr;
    move_from_body_to_tail(i, last);
  end;
end;

{ adjust_final_induction_vars - nothing.  0x260C3A, 2 bytes (rts). }

procedure adjust_final_induction_vars; internal;
begin
end;

{ build_pipelined_loop - the loop rebuilt: the tables, the blocks and
  edges (the postorder numbers recomputed), the memory fans, the jumps,
  the induction increments, the final live ranges' columns; each
  iteration's copies (copy_to_end_of, repeated while the copies' stage
  reaches 2 niters + iters - 3); the final induction variables linked,
  the loop's own adjustments undone, the reductions' sums added, the
  counter's tests, the body's tail; then the postorder again, the
  segments, the birthpoints, the issue groups, and the body marked
  (+17 bit 5).  0x260C3C, 0xB8 bytes. }

procedure build_pipelined_loop; internal;
var
  k, m: integer32;
begin
  build_bookkeeping_structures;
  build_bbs_and_fges;
  fg_utils_$recompute_postnum(oli_rtn^);
  build_fan_in_seq_instr;
  build_fan_out_seq_instrs;
  generate_jumps;
  materialize_induction_variable_increments;
  build_final_lr_in_col_list;
  for k := 0 to oli_iters - 1 do begin
    m := k;
    while oli_niters * 2 + oli_iters - 3 >= m do begin
      copy_to_end_of(k);
      m := m + oli_iters;
    end;
    adjust_final_induction_vars;
  end;
  link_final_induction_vars;
  restore_induction_vars;
  add_reduction_partial_sums;
  generate_control_flow_instructions;
  fill_in_tail;
  fg_utils_$recompute_postnum(oli_rtn^);
  generate_ltss;
  generate_birthpoints;
  mark_buckets;
  oli_body^.f.b17_5 := true;
end;

{ find_loop_instrs - bb's branch back (oli_branch: among the control
  transfers at its end, the one whose operand 1 is an edge to bb), which
  must be a bhs on the condition codes of a sub of the immediate 1
  (oli_decr) whose written operand's live range is the counter
  (oli_counter).  0x260CF4, 0xEC bytes. }

function find_loop_instrs(
    bb: bb_ptr_t): boolean; options(val_param); internal;
var
  ok: boolean;
  i: instr_ptr_t;
  s: lts_ptr_t;
  k: integer32;
begin
  ok := true;
  i := bb^.last;
  while instruction_attributes[i^.opc].class in
      [class$branch, class$fp_branch, class$jump] do begin
    if i^.opnds[1].h.kind = operand$flow_graph_edge then
      if fg_edge_ptr_t(i^.opnds[1].ptr)^.target = bb then begin
        oli_branch := i;
        exit;
      end;
    i := i^.prev;
  end;
  if i^.opc <> 15 then                  { bhs }
    ok := false
  else begin
    s := i^.opnds[2].lts;
    oli_decr := utils_ins_$operands_instruction(s^.refs);
    if (oli_decr^.opc <> 81) or else         { sub }
        (oli_decr^.opnds[1].h.kind <> operand$immediate) or else
        (oli_decr^.opnds[1].value <> 1) then
      ok := false
    else
      for k := 1 to oli_decr^.h.nopnds do
        if oli_decr^.opnds[k].h.rrp * [rrp$modify, rrp$write] <> [] then
          if oli_decr^.opnds[k].lts <> s then
            oli_counter := oli_decr^.opnds[k].lts^.lr;
  end;
  find_loop_instrs := ok;
end;

{ recurrence_constraints_ok - every recurrence's schedule fits its
  distance: the cycles from its first instruction to the one the given
  iterations later (stages times the interval plus the slots) not more
  than the distance times the interval; violated (+24) marked.
  0x260DE0, 0x8E bytes. }

function recurrence_constraints_ok: boolean; internal;
var
  r: oli_rec_ptr_t;
  a, b: instr_ptr_t;
  lim: integer32;
begin
  recurrence_constraints_ok := true;
  r := oli_recurrences;
  while r <> nil do begin
    a := r^.from;
    b := r^.upto;
    lim := r^.dist * oli_ii;
    if (oli_iter[a^.num] - oli_iter[b^.num]) * oli_ii + oli_slot[a^.num]
        - oli_slot[b^.num] > lim then begin
      r^.violated := true;
      recurrence_constraints_ok := false;
    end
    else
      r^.violated := false;
    r := r^.next;
  end;
end;

{ clear_walk_marks - i's walk mark (+16) cleared, and those of the
  readers of what it writes, recursively where set.  0x260E6E, 0x72
  bytes: the readers chained from the written operand's link. }

procedure clear_walk_marks(
    i: instr_ptr_t); options(val_param); internal;
var
  k: integer32;
  u: opnd_ptr_t;
  j: instr_ptr_t;
begin
  i^.l16 := 0;
  for k := 1 to i^.h.nopnds do
    if i^.opnds[k].h.rrp * [rrp$modify, rrp$write] <> [] then begin
      u := i^.opnds[k].link;
      while u <> nil do begin
        j := utils_ins_$operands_instruction(u);
        if j^.l16 <> 0 then
          clear_walk_marks(j);
        u := u^.link;
      end;
    end;
end;

{ increase_precedence - i's precedence height (+28) and those of the
  readers of what it writes, recursively, one more (each once: the walk
  mark +16), the marks cleared after.  0x260EE0, 0x7E bytes: each
  level clears from its own instruction. }

procedure increase_precedence(
    i: instr_ptr_t); options(val_param); internal;
var
  k: integer32;
  u: opnd_ptr_t;
  j: instr_ptr_t;
begin
  i^.l16 := 1;
  oli_instr_v_ptr_t(i)^.height := oli_instr_v_ptr_t(i)^.height + 1;
  for k := 1 to i^.h.nopnds do
    if i^.opnds[k].h.rrp * [rrp$modify, rrp$write] <> [] then begin
      u := i^.opnds[k].link;
      while u <> nil do begin
        j := utils_ins_$operands_instruction(u);
        if j^.l16 = 0 then
          increase_precedence(j);
        u := u^.link;
      end;
    end;
  clear_walk_marks(i);
end;

{ increase_recurrence_precedence - each violated recurrence raised fewer
  than five times has its later instruction's precedence increased:
  true when one was.  0x260F5E, 0x3E bytes. }

function increase_recurrence_precedence: boolean; internal;
var
  any: boolean;
  r: oli_rec_ptr_t;
begin
  any := false;
  r := oli_recurrences;
  while r <> nil do begin
    if r^.violated then
      if r^.raised < 5 then begin
        increase_precedence(r^.upto);
        r^.raised := r^.raised + 1;
        any := true;
      end;
    r := r^.next;
  end;
  increase_recurrence_precedence := any;
end;

{ decrease_precedence - i's precedence height and its readers', n less
  (as increase_precedence).  0x260F9C, 0x84 bytes. }

procedure decrease_precedence(
    i: instr_ptr_t;
    n: integer32); options(val_param); internal;
var
  k: integer32;
  u: opnd_ptr_t;
  j: instr_ptr_t;
begin
  i^.l16 := 1;
  oli_instr_v_ptr_t(i)^.height := oli_instr_v_ptr_t(i)^.height - n;
  for k := 1 to i^.h.nopnds do
    if i^.opnds[k].h.rrp * [rrp$modify, rrp$write] <> [] then begin
      u := i^.opnds[k].link;
      while u <> nil do begin
        j := utils_ins_$operands_instruction(u);
        if j^.l16 = 0 then
          decrease_precedence(j, n);
        u := u^.link;
      end;
    end;
  clear_walk_marks(i);
end;

{ restore_precedence - the raises taken back: each raised recurrence's
  first instruction (not the later one increase_recurrence_precedence
  raised: kept) lowered by its count, the count cleared.  0x261020,
  0x34 bytes: software_pipeline pushes a longword it does not read
  (pattern 136). }

procedure restore_precedence(
    unused: integer32); options(val_param); internal;
var
  r: oli_rec_ptr_t;
begin
  r := oli_recurrences;
  while r <> nil do begin
    if r^.raised > 0 then begin
      decrease_precedence(r^.from, r^.raised);
      r^.raised := 0;
    end;
    r := r^.next;
  end;
end;

{ software_pipeline - loop bb pipelined: the induction variables
  adjusted, the operand delays and precedence heights (sched_utils_),
  the instructions numbered, the interval found; then scheduled until
  the schedule fits the registers and the recurrences (raising the
  violated recurrences' precedence and trying again; else taking the
  raises back and the interval one more, a floating pair fewer, up to
  twice the first interval); a schedule of more than one stage is
  built (the bit vectors released first, once), else the adjustments
  undone.  0x261054, 0xCA bytes. }

procedure software_pipeline(
    bb: bb_ptr_t); options(val_param); internal;
label
  10, 20;
var
  rp: integer32;
  ii0: integer32;
begin
  init_software_pipelining;
  adjust_induction_vars;
  sched_utils_$fill_in_operand_delays(bb, [0], false);
  sched_utils_$calculate_precedence(bb, false);
  assign_sequence_numbers(oli_bb);
  oli_ii := iteration_interval;
  ii0 := oli_ii;
  rp := 0;
10:
  if schedule then
    if not excess_register_pressure then begin
      if recurrence_constraints_ok then
        goto 20;
      if increase_recurrence_precedence then
        goto 10;
      restore_precedence(rp);
    end;
  rp := 0;
  oli_ii := oli_ii + 1;
  if oli_fp_spare > 0 then
    oli_fp_spare := oli_fp_spare - 1;
  if ii0 * 2 > oli_ii then
    goto 10;
  restore_induction_vars;
  return;
20:
  if oli_iters > 1 then begin
    if not oli_cfg_changed then begin
      bv_$release_bit_vectors(oli_rtn^);
      oli_cfg_changed := true;
    end;
    build_pipelined_loop;
  end
  else
    restore_induction_vars;
end;

{ init_depend - the reductions forgotten.  0x26111E, 0xA bytes, no
  frame (a longword store of 0). }

procedure init_depend; internal;
begin
  oli_reductions := nil;
end;

{ overlap_loop_iterations - loop bb pipelined when it is one oli takes,
  its branch and counter are found and its dependences allow it
  (analyze_dependencies 0 or 1).  0x261128, 0x44 bytes. }

procedure overlap_loop_iterations(
    bb: bb_ptr_t); options(val_param); internal;
begin
  if size_and_shape_ok(bb) then begin
    init_depend;
    if find_loop_instrs(bb) then begin
      oli_dep := analyze_dependencies(bb);
      if oli_dep <= 1 then
        software_pipeline(bb);
    end;
  end;
end;

{ mem_refs_good_for_align_unroll - false.  0x26116C, 4 bytes, no
  frame. }

function mem_refs_good_for_align_unroll(
    bb: bb_ptr_t): boolean; options(val_param); internal;
begin
  mem_refs_good_for_align_unroll := false;
end;

{ unroll_for_alignment - nothing: size_and_shape_ok is asked (its answer
  dropped) only when mem_refs_good_for_align_unroll is true, which it
  never is.  0x261170, 0x1E bytes. }

procedure unroll_for_alignment(
    bb: bb_ptr_t); options(val_param); internal;
begin
  if mem_refs_good_for_align_unroll(bb) then
    discard(size_and_shape_ok(bb));
end;

{ oli_$process_routine - the OLI phase: at -OPT 6 and above, unless
  the phase's switch sw15 or -SUBCHK, with oli_$compare_memory_
  references as mmt_utils' comparison (reporting), the routine checked
  (lir_utils_$sanity_check), each outermost loop head's (+18 bit 6,
  depth 1) innermost loops given unroll_for_alignment, then
  overlap_loop_iterations; after a rebuilt loop the dominators and the
  hammocks recomputed; the bookkeeping heap emptied and the comparison
  taken back.  0x26118E, 0x112 bytes. }

procedure oli_$process_routine(
    var rtn: rtn_t); options(val_param);
var
  l: bb_ptr_t;
  bb: bb_ptr_t;
begin
  if cargs_$options.opt < 6 then
    return;
  if at_backend_switches.sw15 then
    return;
  if cargs_$options.subchk then
    return;
  mmt_utils_$set_address_comparison_function(
      addr(oli_$compare_memory_references), true);
  lir_utils_$sanity_check(addr(rtn));
  oli_rtn := addr(rtn);
  bb := rtn.bbs;
  oli_cfg_changed := false;
  while bb <> nil do begin
    if bb^.f.distinguished_entry then
      if bb^.f.depth = 1 then begin
        l := nil;
        while next_inner_loop(bb, l) do
          unroll_for_alignment(l);
        l := nil;
        while next_inner_loop(bb, l) do
          overlap_loop_iterations(l);
      end;
    bb := bb^.next;
  end;
  if oli_cfg_changed then begin
    fg_utils_$recompute_dominators_and_dfs_lists(addr(rtn), 1, 0);
    hal_$find_hammocks(oli_rtn);
  end;
  mrh_$release_all(oli_heap);
  mmt_utils_$set_address_comparison_function(nil, false);
end;

{ oli_$end_routine - nothing.  0x2612A0, 2 bytes (no A5). }

procedure oli_$end_routine(
    rtn: rtn_ptr_t); options(val_param);
begin
end;
