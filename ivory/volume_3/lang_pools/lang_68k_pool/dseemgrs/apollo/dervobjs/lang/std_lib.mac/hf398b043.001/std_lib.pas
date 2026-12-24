{ std_lib - the run-time library routines the code generators call: a
  descriptor for each (an IL node of kind 159, LIB_DSC) in the section
  libdsc, and in the section std_lib a pointer to each.  A DSEE derived
  object, built from std_lib.mac (a macro file: one entry per routine).

  Image addresses (DOMAIN C 6.9; the unit is in both binaries with no
  routines): its .blocks record names the module std_lib and
  stdlib_dummy (no block: not a routine; perhaps a variable of the
  generated source, or the macro's dummy).  Its file record lists:
    the code start  cc.m68k 0x0B3E9C, cc.a88k 0x0B2640 (inside cargs.pas's
                    code: the unit has none);
    A5              cc.m68k 0x19DB88, cc.a88k 0x31DBF8 (sortidntk.pas's:
                    no module data in .data);
    libdsc          cc.m68k 0x0ED4C0, cc.a88k 0x2B3ED8, 0x138C bytes (a
                    read-only section beside the code; the same bytes
                    in both binaries);
    std_lib         cc.m68k 0x2D2B68, cc.a88k 0x493514, 0x2DC bytes:
                    globals_from_backend.ins.pas's std_lib_rtns.
  The survey's 4488 and 6408 bytes are spans to the next unit.

  A descriptor (all 176 with +0 0 and +2 159): +4 a longword of
  register bits (the registers the call kills, by its use: 00FFFEFE
  for the integer routines, 00FCFCC0 / 00FCF800 for fpp_$, ...); +8 the
  name's length; +10 the number of arguments n; +12 n words, each
  argument's size (1 a word, 2 a longword; 9, 11 the vector routines'
  kinds); then the name, padded to a longword.  std_lib_rtns[k] (+4k) is
  the address of descriptor k (.rwdi, in descriptor order); +704..+731
  (14 words, add_node's copy_tree reads +706 + 2 * a result class) are
  not set by .rwdi.  The descriptors (k, cc.m68k address, name, register
  bits, argument sizes: w word, l longword):
  0  0x0ED4C0  m$mis$llw       00FFFEFE  l w
  1  0x0ED4DC  m$mis$lll       00FFFEFE  l l
  2  0x0ED4F8  m$miu$llw       00FFFEFE  l w
  3  0x0ED514  m$miu$lll       00FFFEFE  l l
  4  0x0ED530  m$dis$llw       00FFFEFE  l w
  5  0x0ED54C  m$dis$lll       00FFFEFE  l l
  6  0x0ED568  m$diu$llw       00FFFEFE  l w
  7  0x0ED584  m$diu$lll       00FFFEFE  l l
  8  0x0ED5A0  m$ois$wlw       00FFFEFE  l w
  9  0x0ED5BC  m$ois$lll       00FFFEFE  l l
     10  0x0ED5D8  m$oiu$wlw       00FFFEFE  l w
     11  0x0ED5F4  m$oiu$lll       00FFFEFE  l l
     12  0x0ED610  m$dis$wwl       00FFFEFE  w l
     13  0x0ED62C  m$ois$wwl       00FFFEFE  w l
     14  0x0ED648  m$eis$www       00FFFEFE  w w
     15  0x0ED664  m$eis$lll       00FFFEFE  l l
     16  0x0ED680  s$bit_set       00FFFEFE  w w w
     17  0x0ED69C  pas_$nlg2       00FFFFFF  
     18  0x0ED6B4  fpp_$           00FCFCC0  
     19  0x0ED6C8  fpp_$eslv       00FCFCC0  
     20  0x0ED6E0  fpp_$esla       00FCFCC0  
     21  0x0ED6F8  fpp_$           00FCF800  
     22  0x0ED70C  fpp_$eslc       00FCFCC0  
     23  0x0ED724  m$iis$wlw       00FFFEFE  l w
     24  0x0ED740  m$iis$wwl       00FFFEFE  w l
     25  0x0ED75C  m$iis$lll       00FFFEFE  l l
     26  0x0ED778  vec_$add_constant  00FCFCFC  9 9 9 11
     27  0x0ED7A0  vec_$dadd_constant  00FCFCFC  9 9 9 11
     28  0x0ED7C8  vec_$iadd_constant  00FCFCFC  9 9 9 11
     29  0x0ED7F0  vec_$iadd_constant16  00FCFCFC  9 9 9 11
     30  0x0ED818  vec_$add_vector  00FCFCFC  9 9 9 11
     31  0x0ED83C  vec_$dadd_vector  00FCFCFC  9 9 9 11
     32  0x0ED860  vec_$iadd_vector  00FCFCFC  9 9 9 11
     33  0x0ED884  vec_$iadd_vector16  00FCFCFC  9 9 9 11
     34  0x0ED8AC  vec_$mult_add   00FCFCFC  9 9 9 9 11
     35  0x0ED8D0  vec_$dmult_add  00FCFCFC  9 9 9 9 11
     36  0x0ED8F4  vec_$imult_add  00FCFCFC  9 9 9 9 11
     37  0x0ED918  vec_$imult_add16  00FCFCFC  9 9 9 9 11
     38  0x0ED940  vec_$mult_constant  00FCFCFC  9 9 9 11
     39  0x0ED968  vec_$dmult_constant  00FCFCFC  9 9 9 11
     40  0x0ED990  vec_$imult_constant  00FCFCFC  9 9 9 11
     41  0x0ED9B8  vec_$imult_constant16  00FCFCFC  9 9 9 11
     42  0x0ED9E4  vec_$sum        00FCFCFC  9 9
     43  0x0ED9FC  vec_$dsum       00FCFCFC  9 9
     44  0x0EDA18  vec_$dot        00FCFCFC  9 9 9
     45  0x0EDA34  vec_$ddot       00FCFCFC  9 9 9
     46  0x0EDA50  vec_$copy       00FCFCFC  9 11 9
     47  0x0EDA6C  vec_$dcopy      00FCFCFC  9 11 9
     48  0x0EDA88  vec_$init       00FCFCFC  11 9 9
     49  0x0EDAA4  vec_$dinit      00FCFCFC  11 9 9
     50  0x0EDAC0  vec_$sub        00FCFCFC  9 9 9 11
     51  0x0EDADC  vec_$dsub       00FCFCFC  9 9 9 11
     52  0x0EDAFC  vec_$zero       00FCFCFC  11 9
     53  0x0EDB18  vec_$dzero      00FCFCFC  11 9
     54  0x0EDB34  fpa_$cos        00FCFCC0  
     55  0x0EDB48  fpa_$dcos       00FCFCC0  
     56  0x0EDB60  fpa_$sin        00FCFCC0  
     57  0x0EDB74  fpa_$dsin       00FCFCC0  
     58  0x0EDB8C  fpa_$tan        00FCFCC0  
     59  0x0EDBA0  fpa_$dtan       00FCFCC0  
     60  0x0EDBB8  fpa_$atan       00FCFCC0  
     61  0x0EDBD0  fpa_$datan      00FCFCC0  
     62  0x0EDBE8  fpa_$exp        00FCFCC0  
     63  0x0EDBFC  fpa_$dexp       00FCFCC0  
     64  0x0EDC14  fpa_$logn       00FCFCC0  
     65  0x0EDC2C  fpa_$dlogn      00FCFCC0  
     66  0x0EDC44  fpa_$log10      00FCFCC0  
     67  0x0EDC5C  fpa_$dlog10     00FCFCC0  
     68  0x0EDC74  fpa_$cadd       00FCFCC0  
     69  0x0EDC8C  fpa_$csub       00FCFCC0  
     70  0x0EDCA4  fpa_$cisub      00FCFCC0  
     71  0x0EDCBC  fpa_$cmul       00FCFCC0  
     72  0x0EDCD4  fpa_$cdiv       00FCFCC0  
     73  0x0EDCEC  fpa_$cidiv      00FCFCC0  
     74  0x0EDD04  fpa_$cconj      00FCFCC0  
     75  0x0EDD1C  fpa_$ccmp_gt    00FCFCC0  
     76  0x0EDD34  fpa_$ccmp_lt    00FCFCC0  
     77  0x0EDD4C  fpa_$ccmp_eq    00FCFCC0  
     78  0x0EDD64  fpa_$cdadd      00FCFCC0  
     79  0x0EDD7C  fpa_$cdsub      00FCFCC0  
     80  0x0EDD94  fpa_$cdisub     00FCFCC0  
     81  0x0EDDAC  fpa_$cdmul      00FCFCC0  
     82  0x0EDDC4  fpa_$cddiv      00FCFCC0  
     83  0x0EDDDC  fpa_$cdidiv     00FCFCC0  
     84  0x0EDDF4  fpa_$cdconj     00FCFCC0  
     85  0x0EDE0C  fpa_$cdcmp_gt   00FCFCC0  
     86  0x0EDE28  fpa_$cdcmp_lt   00FCFCC0  
     87  0x0EDE44  fpa_$cdcmp_eq   00FCFCC0  
     88  0x0EDE60  fpa_$fintrnd    00FCFCC0  
     89  0x0EDE78  fpa_$dintrnd    00FCFCC0  
     90  0x0EDE90  fpa_$fintrz     00FCFCC0  
     91  0x0EDEA8  fpa_$dintrz     00FCFCC0  
     92  0x0EDEC0  fpa_$float      00FCFCC0  
     93  0x0EDED8  fpa_$dfloat     00FCFCC0  
     94  0x0EDEF0  fpa_$floatu     00FCFCC0  
     95  0x0EDF08  fpa_$dfloatu    00FCFCC0  
     96  0x0EDF20  fpa_$e22        00FCFCC0  
     97  0x0EDF34  fpa_$e21        00FCFCC0  
     98  0x0EDF48  fpa_$e61        00FCFCC0  
     99  0x0EDF5C  fpa_$e66        00FCFCC0  
    100  0x0EDF70  fpa_$e62        00FCFCC0  
    101  0x0EDF84  fpa_$atan2      00FCFCC0  
    102  0x0EDF9C  fpa_$datan2     00FCFCC0  
    103  0x0EDFB4  fpa_$add        00FCFCC0  
    104  0x0EDFC8  fpa_$dadd       00FCFCC0  
    105  0x0EDFE0  fpa_$isub       00FCFCC0  
    106  0x0EDFF8  fpa_$disub      00FCFCC0  
    107  0x0EE010  fpa_$div        00FCFCC0  
    108  0x0EE024  fpa_$ddiv       00FCFCC0  
    109  0x0EE03C  fpa_$fixl       00FCFCC0  
    110  0x0EE054  fpa_$dfixl      00FCFCC0  
    111  0x0EE06C  fpa_$cfixl      00FCFCC0  
    112  0x0EE084  fpa_$cdfixl     00FCFCC0  
    113  0x0EE09C  fpa_$sutlx      00FCFCC0  
    114  0x0EE0B4  fpa_$dutlx      00FCFCC0  
    115  0x0EE0CC  fp040_$sin      007CFEFC  
    116  0x0EE0E4  fp040_$dsin     007CFEFC  
    117  0x0EE0FC  fp040_$cos      007CFEFC  
    118  0x0EE114  fp040_$dcos     007CFEFC  
    119  0x0EE12C  fp040_$tan      007CFFFC  
    120  0x0EE144  fp040_$dtan     007CFFFC  
    121  0x0EE15C  fp040_$atan     007CFEFC  
    122  0x0EE174  fp040_$datan    007CFEFC  
    123  0x0EE18C  fp040_$atan2    007CFEFC  
    124  0x0EE1A4  fp040_$datan2   007CFEFC  
    125  0x0EE1C0  fp040_$exp      007CFEFC  
    126  0x0EE1D8  fp040_$dexp     007CFEFC  
    127  0x0EE1F0  fp040_$logn     007CFEFC  
    128  0x0EE208  fp040_$dlogn    007CFEFC  
    129  0x0EE220  fp040_$log10    007CFEFC  
    130  0x0EE238  fp040_$dlog10   007CFEFC  
    131  0x0EE254  fp040_$e21      00FCFFFE  
    132  0x0EE26C  fp040_$e22      007CFEFC  
    133  0x0EE284  fp040_$e61      00FCFFFE  
    134  0x0EE29C  fp040_$e66      007CFEFC  
    135  0x0EE2B4  fp040_$sinh     00FCFFFC  
    136  0x0EE2CC  fp040_$dsinh    007CFFFC  
    137  0x0EE2E4  fp040_$cosh     007CFFFC  
    138  0x0EE2FC  fp040_$dcosh    007CFFFC  
    139  0x0EE314  fp040_$tanh     00FCFFFC  
    140  0x0EE32C  fp040_$dtanh    007CFFFC  
    141  0x0EE344  fp040_$atanh    007CFFFC  
    142  0x0EE35C  fp040_$datanh   007CFFFC  
    143  0x0EE378  fp040_$fixl     00FCFFFE  
    144  0x0EE390  fp040_$futlx    00FEFFFE  
    145  0x0EE3A8  fp040_$fintrz   00FCFFFE  
    146  0x0EE3C4  fp040_$fint     00FCFFFE  
    147  0x0EE3DC  cache_$clear    00FFFEFE  
    148  0x0EE3F4  vec_$add_constant_i  00FCFCFC  9 9 9 9 11 9
    149  0x0EE420  vec_$dadd_constant_i  00FCFCFC  9 9 9 9 11 9
    150  0x0EE44C  vec_$iadd_constant_i  00FCFCFC  9 9 9 9 11 9
    151  0x0EE478  vec_$iadd_constant16_i  00FCFCFC  9 9 9 9 11 9
    152  0x0EE4A8  vec_$add_vector_i  00FCFCFC  9 9 9 9 9 11 9
    153  0x0EE4D4  vec_$dadd_vector_i  00FCFCFC  9 9 9 9 9 11 9
    154  0x0EE500  vec_$iadd_vector_i  00FCFCFC  9 9 9 9 9 11 9
    155  0x0EE52C  vec_$iadd_vector16_i  00FCFCFC  9 9 9 9 9 11 9
    156  0x0EE55C  vec_$mult_add_i  00FCFCFC  9 9 9 9 9 9 11 9
    157  0x0EE588  vec_$dmult_add_i  00FCFCFC  9 9 9 9 9 9 11 9
    158  0x0EE5B4  vec_$imult_add_i  00FCFCFC  9 9 9 9 9 9 11 9
    159  0x0EE5E0  vec_$imult_add16_i  00FCFCFC  9 9 9 9 9 9 11 9
    160  0x0EE610  vec_$mult_constant_i  00FCFCFC  9 9 9 9 11 9
    161  0x0EE63C  vec_$dmult_constant_i  00FCFCFC  9 9 9 9 11 9
    162  0x0EE66C  vec_$imult_constant_i  00FCFCFC  9 9 9 9 11 9
    163  0x0EE69C  vec_$imult_constant16_i  00FCFCFC  9 9 9 9 11 9
    164  0x0EE6CC  vec_$sum_i      00FCFCFC  9 9 9
    165  0x0EE6E8  vec_$dsum_i     00FCFCFC  9 9 9
    166  0x0EE708  vec_$dot_i      00FCFCFC  9 9 9 9 9
    167  0x0EE728  vec_$ddot_i     00FCFCFC  9 9 9 9 9
    168  0x0EE74C  vec_$copy_i     00FCFCFC  9 9 11 9 9
    169  0x0EE770  vec_$dcopy_i    00FCFCFC  9 9 11 9 9
    170  0x0EE794  vec_$sub_i      00FCFCFC  9 9 9 9 9 11 9
    171  0x0EE7B8  vec_$dsub_i     00FCFCFC  9 9 9 9 9 11 9
    172  0x0EE7E0  vec_$zero_i     00FCFCFC  11 9 9
    173  0x0EE800  vec_$dzero_i    00FCFCFC  11 9 9
    174  0x0EE820  mcount          00FFFEFE  9
    175  0x0EE834  monexit         00FFFEFE  9

  Each descriptor is a record of its own, named after its routine, and
  std_lib_rtns (declared by the prelude, globals_from_backend.ins.pas)
  gets their addresses here.  Checked: dpc's section LIBDSC is the
  image's 5004 bytes, and the 176 pointers are the image's.

  Not known from the original: the variables' names and types (one
  record per routine, most likely, of a length set by its name and
  arguments); the meaning of the register bits and of the vector
  routines' argument kinds 9 and 11; what stdlib_dummy was.
}

module std_lib;

%include 'lang/lang/source/globals.ins.pas';

var (libdsc)
  m$mis$llw: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 1], 'm$mis$llw'];
  m$mis$lll: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 2], 'm$mis$lll'];
  m$miu$llw: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 1], 'm$miu$llw'];
  m$miu$lll: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 2], 'm$miu$lll'];
  m$dis$llw: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 1], 'm$dis$llw'];
  m$dis$lll: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 2], 'm$dis$lll'];
  m$diu$llw: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 1], 'm$diu$llw'];
  m$diu$lll: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 2], 'm$diu$lll'];
  m$ois$wlw: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 1], 'm$ois$wlw'];
  m$ois$lll: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 2], 'm$ois$lll'];
  m$oiu$wlw: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 1], 'm$oiu$wlw'];
  m$oiu$lll: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 2], 'm$oiu$lll'];
  m$dis$wwl: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [1, 2], 'm$dis$wwl'];
  m$ois$wwl: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [1, 2], 'm$ois$wwl'];
  m$eis$www: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [1, 1], 'm$eis$www'];
  m$eis$lll: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 2], 'm$eis$lll'];
  s$bit_set: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 3, [1, 1, 1], 's$bit_set'];
  pas_$nlg2: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFFFF, 9, 0, 'pas_$nlg2'];
  fpp_$: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..5] of char;
    end := [0, 159, 16#FCFCC0, 5, 0, 'fpp_$'];
  fpp_$eslv: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpp_$eslv'];
  fpp_$esla: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpp_$esla'];
  fpp_$_2: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..5] of char;
    end := [0, 159, 16#FCF800, 5, 0, 'fpp_$'];
  fpp_$eslc: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpp_$eslc'];
  m$iis$wlw: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 1], 'm$iis$wlw'];
  m$iis$wwl: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [1, 2], 'm$iis$wwl'];
  m$iis$lll: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FFFEFE, 9, 2, [2, 2], 'm$iis$lll'];
  vec_$add_constant: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..17] of char;
    end := [0, 159, 16#FCFCFC, 17, 4, [9, 9, 9, 11], 'vec_$add_constant'];
  vec_$dadd_constant: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..18] of char;
    end := [0, 159, 16#FCFCFC, 18, 4, [9, 9, 9, 11], 'vec_$dadd_constant'];
  vec_$iadd_constant: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..18] of char;
    end := [0, 159, 16#FCFCFC, 18, 4, [9, 9, 9, 11], 'vec_$iadd_constant'];
  vec_$iadd_constant16: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..20] of char;
    end := [0, 159, 16#FCFCFC, 20, 4, [9, 9, 9, 11], 'vec_$iadd_constant16'];
  vec_$add_vector: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..15] of char;
    end := [0, 159, 16#FCFCFC, 15, 4, [9, 9, 9, 11], 'vec_$add_vector'];
  vec_$dadd_vector: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..16] of char;
    end := [0, 159, 16#FCFCFC, 16, 4, [9, 9, 9, 11], 'vec_$dadd_vector'];
  vec_$iadd_vector: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..16] of char;
    end := [0, 159, 16#FCFCFC, 16, 4, [9, 9, 9, 11], 'vec_$iadd_vector'];
  vec_$iadd_vector16: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..18] of char;
    end := [0, 159, 16#FCFCFC, 18, 4, [9, 9, 9, 11], 'vec_$iadd_vector16'];
  vec_$mult_add: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..5] of integer;
      name: array [1..13] of char;
    end := [0, 159, 16#FCFCFC, 13, 5, [9, 9, 9, 9, 11], 'vec_$mult_add'];
  vec_$dmult_add: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..5] of integer;
      name: array [1..14] of char;
    end := [0, 159, 16#FCFCFC, 14, 5, [9, 9, 9, 9, 11], 'vec_$dmult_add'];
  vec_$imult_add: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..5] of integer;
      name: array [1..14] of char;
    end := [0, 159, 16#FCFCFC, 14, 5, [9, 9, 9, 9, 11], 'vec_$imult_add'];
  vec_$imult_add16: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..5] of integer;
      name: array [1..16] of char;
    end := [0, 159, 16#FCFCFC, 16, 5, [9, 9, 9, 9, 11], 'vec_$imult_add16'];
  vec_$mult_constant: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..18] of char;
    end := [0, 159, 16#FCFCFC, 18, 4, [9, 9, 9, 11], 'vec_$mult_constant'];
  vec_$dmult_constant: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..19] of char;
    end := [0, 159, 16#FCFCFC, 19, 4, [9, 9, 9, 11], 'vec_$dmult_constant'];
  vec_$imult_constant: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..19] of char;
    end := [0, 159, 16#FCFCFC, 19, 4, [9, 9, 9, 11], 'vec_$imult_constant'];
  vec_$imult_constant16: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..21] of char;
    end := [0, 159, 16#FCFCFC, 21, 4, [9, 9, 9, 11], 'vec_$imult_constant16'];
  vec_$sum: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCFC, 8, 2, [9, 9], 'vec_$sum'];
  vec_$dsum: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCFC, 9, 2, [9, 9], 'vec_$dsum'];
  vec_$dot: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCFC, 8, 3, [9, 9, 9], 'vec_$dot'];
  vec_$ddot: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCFC, 9, 3, [9, 9, 9], 'vec_$ddot'];
  vec_$copy: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCFC, 9, 3, [9, 11, 9], 'vec_$copy'];
  vec_$dcopy: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCFC, 10, 3, [9, 11, 9], 'vec_$dcopy'];
  vec_$init: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCFC, 9, 3, [11, 9, 9], 'vec_$init'];
  vec_$dinit: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCFC, 10, 3, [11, 9, 9], 'vec_$dinit'];
  vec_$sub: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCFC, 8, 4, [9, 9, 9, 11], 'vec_$sub'];
  vec_$dsub: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..4] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCFC, 9, 4, [9, 9, 9, 11], 'vec_$dsub'];
  vec_$zero: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCFC, 9, 2, [11, 9], 'vec_$zero'];
  vec_$dzero: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..2] of integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCFC, 10, 2, [11, 9], 'vec_$dzero'];
  fpa_$cos: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$cos'];
  fpa_$dcos: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$dcos'];
  fpa_$sin: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$sin'];
  fpa_$dsin: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$dsin'];
  fpa_$tan: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$tan'];
  fpa_$dtan: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$dtan'];
  fpa_$atan: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$atan'];
  fpa_$datan: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$datan'];
  fpa_$exp: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$exp'];
  fpa_$dexp: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$dexp'];
  fpa_$logn: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$logn'];
  fpa_$dlogn: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$dlogn'];
  fpa_$log10: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$log10'];
  fpa_$dlog10: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$dlog10'];
  fpa_$cadd: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$cadd'];
  fpa_$csub: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$csub'];
  fpa_$cisub: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$cisub'];
  fpa_$cmul: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$cmul'];
  fpa_$cdiv: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$cdiv'];
  fpa_$cidiv: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$cidiv'];
  fpa_$cconj: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$cconj'];
  fpa_$ccmp_gt: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FCFCC0, 12, 0, 'fpa_$ccmp_gt'];
  fpa_$ccmp_lt: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FCFCC0, 12, 0, 'fpa_$ccmp_lt'];
  fpa_$ccmp_eq: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FCFCC0, 12, 0, 'fpa_$ccmp_eq'];
  fpa_$cdadd: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$cdadd'];
  fpa_$cdsub: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$cdsub'];
  fpa_$cdisub: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$cdisub'];
  fpa_$cdmul: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$cdmul'];
  fpa_$cddiv: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$cddiv'];
  fpa_$cdidiv: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$cdidiv'];
  fpa_$cdconj: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$cdconj'];
  fpa_$cdcmp_gt: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..13] of char;
    end := [0, 159, 16#FCFCC0, 13, 0, 'fpa_$cdcmp_gt'];
  fpa_$cdcmp_lt: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..13] of char;
    end := [0, 159, 16#FCFCC0, 13, 0, 'fpa_$cdcmp_lt'];
  fpa_$cdcmp_eq: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..13] of char;
    end := [0, 159, 16#FCFCC0, 13, 0, 'fpa_$cdcmp_eq'];
  fpa_$fintrnd: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FCFCC0, 12, 0, 'fpa_$fintrnd'];
  fpa_$dintrnd: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FCFCC0, 12, 0, 'fpa_$dintrnd'];
  fpa_$fintrz: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$fintrz'];
  fpa_$dintrz: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$dintrz'];
  fpa_$float: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$float'];
  fpa_$dfloat: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$dfloat'];
  fpa_$floatu: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$floatu'];
  fpa_$dfloatu: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FCFCC0, 12, 0, 'fpa_$dfloatu'];
  fpa_$e22: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$e22'];
  fpa_$e21: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$e21'];
  fpa_$e61: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$e61'];
  fpa_$e66: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$e66'];
  fpa_$e62: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$e62'];
  fpa_$atan2: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$atan2'];
  fpa_$datan2: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$datan2'];
  fpa_$add: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$add'];
  fpa_$dadd: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$dadd'];
  fpa_$isub: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$isub'];
  fpa_$disub: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$disub'];
  fpa_$div: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..8] of char;
    end := [0, 159, 16#FCFCC0, 8, 0, 'fpa_$div'];
  fpa_$ddiv: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$ddiv'];
  fpa_$fixl: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..9] of char;
    end := [0, 159, 16#FCFCC0, 9, 0, 'fpa_$fixl'];
  fpa_$dfixl: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$dfixl'];
  fpa_$cfixl: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$cfixl'];
  fpa_$cdfixl: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCC0, 11, 0, 'fpa_$cdfixl'];
  fpa_$sutlx: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$sutlx'];
  fpa_$dutlx: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCC0, 10, 0, 'fpa_$dutlx'];
  fp040_$sin: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#7CFEFC, 10, 0, 'fp040_$sin'];
  fp040_$dsin: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#7CFEFC, 11, 0, 'fp040_$dsin'];
  fp040_$cos: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#7CFEFC, 10, 0, 'fp040_$cos'];
  fp040_$dcos: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#7CFEFC, 11, 0, 'fp040_$dcos'];
  fp040_$tan: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#7CFFFC, 10, 0, 'fp040_$tan'];
  fp040_$dtan: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#7CFFFC, 11, 0, 'fp040_$dtan'];
  fp040_$atan: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#7CFEFC, 11, 0, 'fp040_$atan'];
  fp040_$datan: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#7CFEFC, 12, 0, 'fp040_$datan'];
  fp040_$atan2: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#7CFEFC, 12, 0, 'fp040_$atan2'];
  fp040_$datan2: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..13] of char;
    end := [0, 159, 16#7CFEFC, 13, 0, 'fp040_$datan2'];
  fp040_$exp: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#7CFEFC, 10, 0, 'fp040_$exp'];
  fp040_$dexp: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#7CFEFC, 11, 0, 'fp040_$dexp'];
  fp040_$logn: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#7CFEFC, 11, 0, 'fp040_$logn'];
  fp040_$dlogn: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#7CFEFC, 12, 0, 'fp040_$dlogn'];
  fp040_$log10: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#7CFEFC, 12, 0, 'fp040_$log10'];
  fp040_$dlog10: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..13] of char;
    end := [0, 159, 16#7CFEFC, 13, 0, 'fp040_$dlog10'];
  fp040_$e21: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFFFE, 10, 0, 'fp040_$e21'];
  fp040_$e22: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#7CFEFC, 10, 0, 'fp040_$e22'];
  fp040_$e61: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFFFE, 10, 0, 'fp040_$e61'];
  fp040_$e66: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..10] of char;
    end := [0, 159, 16#7CFEFC, 10, 0, 'fp040_$e66'];
  fp040_$sinh: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFFFC, 11, 0, 'fp040_$sinh'];
  fp040_$dsinh: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#7CFFFC, 12, 0, 'fp040_$dsinh'];
  fp040_$cosh: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#7CFFFC, 11, 0, 'fp040_$cosh'];
  fp040_$dcosh: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#7CFFFC, 12, 0, 'fp040_$dcosh'];
  fp040_$tanh: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFFFC, 11, 0, 'fp040_$tanh'];
  fp040_$dtanh: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#7CFFFC, 12, 0, 'fp040_$dtanh'];
  fp040_$atanh: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#7CFFFC, 12, 0, 'fp040_$atanh'];
  fp040_$datanh: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..13] of char;
    end := [0, 159, 16#7CFFFC, 13, 0, 'fp040_$datanh'];
  fp040_$fixl: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFFFE, 11, 0, 'fp040_$fixl'];
  fp040_$futlx: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FEFFFE, 12, 0, 'fp040_$futlx'];
  fp040_$fintrz: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..13] of char;
    end := [0, 159, 16#FCFFFE, 13, 0, 'fp040_$fintrz'];
  fp040_$fint: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFFFE, 11, 0, 'fp040_$fint'];
  cache_$clear: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FFFEFE, 12, 0, 'cache_$clear'];
  vec_$add_constant_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..6] of integer;
      name: array [1..19] of char;
    end := [0, 159, 16#FCFCFC, 19, 6, [9, 9, 9, 9, 11, 9], 'vec_$add_constant_i'];
  vec_$dadd_constant_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..6] of integer;
      name: array [1..20] of char;
    end := [0, 159, 16#FCFCFC, 20, 6, [9, 9, 9, 9, 11, 9], 'vec_$dadd_constant_i'];
  vec_$iadd_constant_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..6] of integer;
      name: array [1..20] of char;
    end := [0, 159, 16#FCFCFC, 20, 6, [9, 9, 9, 9, 11, 9], 'vec_$iadd_constant_i'];
  vec_$iadd_constant16_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..6] of integer;
      name: array [1..22] of char;
    end := [0, 159, 16#FCFCFC, 22, 6, [9, 9, 9, 9, 11, 9], 'vec_$iadd_constant16_i'];
  vec_$add_vector_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..7] of integer;
      name: array [1..17] of char;
    end := [0, 159, 16#FCFCFC, 17, 7, [9, 9, 9, 9, 9, 11, 9], 'vec_$add_vector_i'];
  vec_$dadd_vector_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..7] of integer;
      name: array [1..18] of char;
    end := [0, 159, 16#FCFCFC, 18, 7, [9, 9, 9, 9, 9, 11, 9], 'vec_$dadd_vector_i'];
  vec_$iadd_vector_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..7] of integer;
      name: array [1..18] of char;
    end := [0, 159, 16#FCFCFC, 18, 7, [9, 9, 9, 9, 9, 11, 9], 'vec_$iadd_vector_i'];
  vec_$iadd_vector16_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..7] of integer;
      name: array [1..20] of char;
    end := [0, 159, 16#FCFCFC, 20, 7, [9, 9, 9, 9, 9, 11, 9], 'vec_$iadd_vector16_i'];
  vec_$mult_add_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..8] of integer;
      name: array [1..15] of char;
    end := [0, 159, 16#FCFCFC, 15, 8, [9, 9, 9, 9, 9, 9, 11, 9], 'vec_$mult_add_i'];
  vec_$dmult_add_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..8] of integer;
      name: array [1..16] of char;
    end := [0, 159, 16#FCFCFC, 16, 8, [9, 9, 9, 9, 9, 9, 11, 9], 'vec_$dmult_add_i'];
  vec_$imult_add_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..8] of integer;
      name: array [1..16] of char;
    end := [0, 159, 16#FCFCFC, 16, 8, [9, 9, 9, 9, 9, 9, 11, 9], 'vec_$imult_add_i'];
  vec_$imult_add16_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..8] of integer;
      name: array [1..18] of char;
    end := [0, 159, 16#FCFCFC, 18, 8, [9, 9, 9, 9, 9, 9, 11, 9], 'vec_$imult_add16_i'];
  vec_$mult_constant_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..6] of integer;
      name: array [1..20] of char;
    end := [0, 159, 16#FCFCFC, 20, 6, [9, 9, 9, 9, 11, 9], 'vec_$mult_constant_i'];
  vec_$dmult_constant_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..6] of integer;
      name: array [1..21] of char;
    end := [0, 159, 16#FCFCFC, 21, 6, [9, 9, 9, 9, 11, 9], 'vec_$dmult_constant_i'];
  vec_$imult_constant_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..6] of integer;
      name: array [1..21] of char;
    end := [0, 159, 16#FCFCFC, 21, 6, [9, 9, 9, 9, 11, 9], 'vec_$imult_constant_i'];
  vec_$imult_constant16_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..6] of integer;
      name: array [1..23] of char;
    end := [0, 159, 16#FCFCFC, 23, 6, [9, 9, 9, 9, 11, 9], 'vec_$imult_constant16_i'];
  vec_$sum_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCFC, 10, 3, [9, 9, 9], 'vec_$sum_i'];
  vec_$dsum_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCFC, 11, 3, [9, 9, 9], 'vec_$dsum_i'];
  vec_$dot_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..5] of integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCFC, 10, 5, [9, 9, 9, 9, 9], 'vec_$dot_i'];
  vec_$ddot_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..5] of integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCFC, 11, 5, [9, 9, 9, 9, 9], 'vec_$ddot_i'];
  vec_$copy_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..5] of integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCFC, 11, 5, [9, 9, 11, 9, 9], 'vec_$copy_i'];
  vec_$dcopy_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..5] of integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FCFCFC, 12, 5, [9, 9, 11, 9, 9], 'vec_$dcopy_i'];
  vec_$sub_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..7] of integer;
      name: array [1..10] of char;
    end := [0, 159, 16#FCFCFC, 10, 7, [9, 9, 9, 9, 9, 11, 9], 'vec_$sub_i'];
  vec_$dsub_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..7] of integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCFC, 11, 7, [9, 9, 9, 9, 9, 11, 9], 'vec_$dsub_i'];
  vec_$zero_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..11] of char;
    end := [0, 159, 16#FCFCFC, 11, 3, [11, 9, 9], 'vec_$zero_i'];
  vec_$dzero_i: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..3] of integer;
      name: array [1..12] of char;
    end := [0, 159, 16#FCFCFC, 12, 3, [11, 9, 9], 'vec_$dzero_i'];
  mcount: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..1] of integer;
      name: array [1..6] of char;
    end := [0, 159, 16#FFFEFE, 6, 1, [9], 'mcount'];
  monexit: record
      unused_0, kind: integer;  regs: integer32;  len, nargs: integer;
      args: array [1..1] of integer;
      name: array [1..7] of char;
    end := [0, 159, 16#FFFEFE, 7, 1, [9], 'monexit'];

define
  std_lib_rtns := [
      addr(m$mis$llw), addr(m$mis$lll), addr(m$miu$llw), addr(m$miu$lll),
      addr(m$dis$llw), addr(m$dis$lll), addr(m$diu$llw), addr(m$diu$lll),
      addr(m$ois$wlw), addr(m$ois$lll), addr(m$oiu$wlw), addr(m$oiu$lll),
      addr(m$dis$wwl), addr(m$ois$wwl), addr(m$eis$www), addr(m$eis$lll),
      addr(s$bit_set), addr(pas_$nlg2), addr(fpp_$), addr(fpp_$eslv),
      addr(fpp_$esla), addr(fpp_$_2), addr(fpp_$eslc), addr(m$iis$wlw),
      addr(m$iis$wwl), addr(m$iis$lll), addr(vec_$add_constant),
      addr(vec_$dadd_constant), addr(vec_$iadd_constant),
      addr(vec_$iadd_constant16), addr(vec_$add_vector),
      addr(vec_$dadd_vector), addr(vec_$iadd_vector),
      addr(vec_$iadd_vector16), addr(vec_$mult_add), addr(vec_$dmult_add),
      addr(vec_$imult_add), addr(vec_$imult_add16), addr(vec_$mult_constant),
      addr(vec_$dmult_constant), addr(vec_$imult_constant),
      addr(vec_$imult_constant16), addr(vec_$sum), addr(vec_$dsum),
      addr(vec_$dot), addr(vec_$ddot), addr(vec_$copy), addr(vec_$dcopy),
      addr(vec_$init), addr(vec_$dinit), addr(vec_$sub), addr(vec_$dsub),
      addr(vec_$zero), addr(vec_$dzero), addr(fpa_$cos), addr(fpa_$dcos),
      addr(fpa_$sin), addr(fpa_$dsin), addr(fpa_$tan), addr(fpa_$dtan),
      addr(fpa_$atan), addr(fpa_$datan), addr(fpa_$exp), addr(fpa_$dexp),
      addr(fpa_$logn), addr(fpa_$dlogn), addr(fpa_$log10), addr(fpa_$dlog10),
      addr(fpa_$cadd), addr(fpa_$csub), addr(fpa_$cisub), addr(fpa_$cmul),
      addr(fpa_$cdiv), addr(fpa_$cidiv), addr(fpa_$cconj),
      addr(fpa_$ccmp_gt), addr(fpa_$ccmp_lt), addr(fpa_$ccmp_eq),
      addr(fpa_$cdadd), addr(fpa_$cdsub), addr(fpa_$cdisub),
      addr(fpa_$cdmul), addr(fpa_$cddiv), addr(fpa_$cdidiv),
      addr(fpa_$cdconj), addr(fpa_$cdcmp_gt), addr(fpa_$cdcmp_lt),
      addr(fpa_$cdcmp_eq), addr(fpa_$fintrnd), addr(fpa_$dintrnd),
      addr(fpa_$fintrz), addr(fpa_$dintrz), addr(fpa_$float),
      addr(fpa_$dfloat), addr(fpa_$floatu), addr(fpa_$dfloatu),
      addr(fpa_$e22), addr(fpa_$e21), addr(fpa_$e61), addr(fpa_$e66),
      addr(fpa_$e62), addr(fpa_$atan2), addr(fpa_$datan2), addr(fpa_$add),
      addr(fpa_$dadd), addr(fpa_$isub), addr(fpa_$disub), addr(fpa_$div),
      addr(fpa_$ddiv), addr(fpa_$fixl), addr(fpa_$dfixl), addr(fpa_$cfixl),
      addr(fpa_$cdfixl), addr(fpa_$sutlx), addr(fpa_$dutlx),
      addr(fp040_$sin), addr(fp040_$dsin), addr(fp040_$cos),
      addr(fp040_$dcos), addr(fp040_$tan), addr(fp040_$dtan),
      addr(fp040_$atan), addr(fp040_$datan), addr(fp040_$atan2),
      addr(fp040_$datan2), addr(fp040_$exp), addr(fp040_$dexp),
      addr(fp040_$logn), addr(fp040_$dlogn), addr(fp040_$log10),
      addr(fp040_$dlog10), addr(fp040_$e21), addr(fp040_$e22),
      addr(fp040_$e61), addr(fp040_$e66), addr(fp040_$sinh),
      addr(fp040_$dsinh), addr(fp040_$cosh), addr(fp040_$dcosh),
      addr(fp040_$tanh), addr(fp040_$dtanh), addr(fp040_$atanh),
      addr(fp040_$datanh), addr(fp040_$fixl), addr(fp040_$futlx),
      addr(fp040_$fintrz), addr(fp040_$fint), addr(cache_$clear),
      addr(vec_$add_constant_i), addr(vec_$dadd_constant_i),
      addr(vec_$iadd_constant_i), addr(vec_$iadd_constant16_i),
      addr(vec_$add_vector_i), addr(vec_$dadd_vector_i),
      addr(vec_$iadd_vector_i), addr(vec_$iadd_vector16_i),
      addr(vec_$mult_add_i), addr(vec_$dmult_add_i), addr(vec_$imult_add_i),
      addr(vec_$imult_add16_i), addr(vec_$mult_constant_i),
      addr(vec_$dmult_constant_i), addr(vec_$imult_constant_i),
      addr(vec_$imult_constant16_i), addr(vec_$sum_i), addr(vec_$dsum_i),
      addr(vec_$dot_i), addr(vec_$ddot_i), addr(vec_$copy_i),
      addr(vec_$dcopy_i), addr(vec_$sub_i), addr(vec_$dsub_i),
      addr(vec_$zero_i), addr(vec_$dzero_i), addr(mcount), addr(monexit)];
