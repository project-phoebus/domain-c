# dcc: the reconstructed cc 6.9 as a program

dcc is this repository's C compiler, built from the Pascal sources as they are.
There are two builds:

- **macOS** (`build_mac.py`): an arm64 program, compiled with dpc's `--m68k-data`
  mode, which keeps the m68k's data model on macOS.
- **m68k** (`build.py`): the same sources as an m68k program in an emulator. It is
  the test build. Where the two differ, the fault is in dpc or in the run time;
  where both differ from Apollo's cc 6.9, it is in the reconstruction.

**State, 2026-12-24.** Both make trees, listings and m68k objects.

- The trees equal Apollo's for all 13 files of `ref/`, 13,473 lines.
- Over the source repository's 1519 C files, at `-opt 0` and `-opt 3`, the macOS
  program was compared with Apollo's own `cc.m68k` in the emulator: 2370 objects are
  equal, 8 differ, and both refuse the other 660 compilations (330 files).
  For 240 or so of these files the preprocessor stops, at a header not found in 160.
- The 8 are all at `-opt 3`: Apollo's code compares records with unset fields there
  (see "The macOS build"). With cleared frames on both sides, none differs.

```sh
python3 dcc/build_mac.py                    # the macOS program: dcc/build-mac/dcc
OUT=dcc/build-mac python3 dcc/check.py      # compare its trees with Apollo's
dcc/build-mac/dcc FILE.c -tree af -l -opt 0

python3 dcc/build.py                        # the same for the m68k: dcc/build
python3 dcc/check.py
```

`build.py` names the environment variables that both read. Both need clang and the
`m68k-elf-` binutils. The m68k build also needs the Musashi 68k emulator (`MUSASHI`),
which is not kept here.

## What is here

| File | What it is |
|---|---|
| `units.txt` | the 95 Pascal units of the program, about 124,000 lines |
| `build_mac.py` | compiles and links the macOS program |
| `build.py` | compiles and links the m68k test build |
| `check.py` | runs dcc on `ref/*.c` and compares the listings |
| `ref/` | C files, and Apollo's own cc 6.9 listing of each |
| `rt/rt.c`, `rt/rt.h` | the run time: Domain/OS's names, in C on macOS |
| `rt/heap.c` | the heap: SR10.2's own algorithm, as the compiler's work depends on addresses |
| `rt/mac.c` | the macOS frame: start-up, clean-up handlers, floating-point faults, the library's few assembly routines |
| `rt/emu.c`, `rt/m68k.ld` | the m68k frame: loads the program, turns a call of an outside name into a call of `rt.c` |
| `compare/` | runs Apollo's own cc 6.9 in the emulator, and compares objects |
| `a64/` | the aarch64_be back end, its command and its tests |
| `kgt.py`, `kgt.txt` | the names SR10.2's installed libraries define |

## The references

`ref/*.lst` were made by Apollo's cc 6.9 on SR10.2 under MAME:

```sh
/bsd4.3/bin/cc -c -W0,-tree,af,-l FILE.c
```

- `-tree af` works as the source reads: the tree is listed after the front end, and
  the compiler returns before any pass of the back end. So the comparison covers
  the front end, constant folding and tree building, and nothing after them.
- dcc's options for the same listing are `-tree af -l -opt 0 -bss -umsg`; the
  `cc` command adds the others.
- `t1` to `t3` are run with a preprocessor. The other files are preprocessed
  already. Apollo's `cc` refuses `# line` lines through this option, so they were
  blanked.
- The files are library sources from the source repository (`bsearch`, `crypt`,
  `ctime`, `drand48`, `getopt`, `unix_fu`) and files written for the test. `v2.c`
  has a syntax error on line 5, left in: the messages are compared too.
- `check.py` numbers node addresses in order of appearance and leaves out the
  summary of times. Nothing else is adjusted.

## Comparing objects

```sh
python3 dcc/build.py                 # the emulator, the library, the stubs
python3 dcc/compare/apollo.py        # Apollo's cc.m68k: dcc/build/apollo/dcc
python3 dcc/compare/duel.py gen 60 1000     # random programs, from seed 1000
python3 dcc/compare/duel.py files LIST      # C files of the source repository
```

- `apollo.py` runs the bytes of Apollo's image, not a reconstruction of them, so it is
  a quick reference: seconds, where MAME takes a minute or two to start.
- When it disagrees with dcc, suspect the run time first: both use `rt.c`.
- One known difference: the last bit of a folded floating-point constant. In the
  emulator the library's software arithmetic does the folding (`0.1 * 0.1` ends in
  `7b`). A 68881 gives `7c`, and so does the macOS program.

## What the program needs from outside

The units use 146 names they do not define.

| Group | What it does on macOS |
|---|---|
| `VFMT_$`, `STRL_$`, `ERROR_$`, `CAL_$` (most), `LIB_$CV_`, `FPP_$`, `UID` cells, `PAS_$` strings and output | nothing: Apollo's own library units, from the source repository, are compiled and linked in |
| `M$` | long arithmetic: dpc's run time |
| `PAS_$NEW`, `PAS_$DISPOSE`, `RWS_$` | memory from the run time's heap |
| `IOS_$`, `STREAM_$` | files, held in memory and written when closed. `IOS_$LOCATE` lends a pointer into the buffer |
| `MS_$`, `MST_$`, `FILE_$` | mapped files: heap memory, written at the end. A file is known by a UID, so that two mappings share one region |
| `NAME_$`, `EV_$`, `PGM_$` | path names, environment, arguments, status |
| `TIME_$`, `TIME`, `INITDATE`, `PROC1_$`, `PROC2_$`, some `CAL_$` | clock, date, processor time |
| `PFM_$` | clean-up handlers and signals. `PFM_$CLEANUP` returns twice |
| `FTN_$DLOG10`, `R8_EXPON`, `R8I4_EXPON` | the C library's `log10` and `pow` |
| `C_CPP_PRESENT`, `C_RUN_ACPP`, `C_DELETE_TEMP` | the preprocessor, see below |
| `LOADER_$KG_LOOKUP` | is this name in an installed library: `kgt.txt` |
| `LOC_BUILD__` (11 names), `CMPEXE_$`, `ERRLOG_$TRACEBACK`, `HELP_$PRINT_OPTS`, `UNIX_TIME_$` and a few others | not written yet. The front end does not reach them; reaching one stops the program with its name |

`build.py` prints the names still without a function.

**The preprocessor.** ANSI mode is cc 6.9's default, and in it the compiler starts
a separate program, `/usr/apollo/lib/cpp`. That has no reconstruction. dcc uses
clang's, or the program `$DCC_CPP` names. Without `-xansi` the compiler uses its own.

**Installed libraries.** cc 6.9 asks the loader whether a name is in an installed
library, and marks its address differently (`addr_con`, not
`reloc_abs_addr_con`). So the output depends on the machine. `kgt.txt` is SR10.2's,
as `sys.conf` lists them. `shlib` is left out (an older object format), and so are
libraries that `sys.conf` names and that disk does not have.

## Link order

The units have no order: every external name is defined once, and the program
starts at `CC` in `c_main`. Only the library matters:

1. the stubs of the names `rt.c` serves (test build only);
2. the 95 units and `c_data.asm`;
3. Apollo's library units, as weak names, so that a unit's own routine wins;
4. dpc's arithmetic library.

External names are in capitals in dpc's output. The assembler units' names are
changed to match.

## The macOS build

The data model is domain-pascal's (their `docs/dcc-data-model.md`): data as on the
m68k, big-endian, and a pointer is the lower half of the host address.

- `rt.c` is the same in both builds. It reaches the program's memory only through
  `arena`, `rd16`, `rd32` and the like. On macOS `arena` is `0x100000000`.
- What it gives to Pascal comes from its own heap, never from `malloc`.
- `PFM_$CLEANUP` returns twice. Its registers are kept in `mac.c`, since the record
  of 64 bytes is too small for them.
- `kfold` and `c_expr_sem` rely on floating-point faults. `mac.c` turns arm64's traps
  on. macOS delivers them as SIGILL, and the handler makes `fault_$` statuses of them.
- `build_mac.py` compiles a copy of each unit that says `and then` for `and` and `or else`
  for `or`. The m68k compiler skips the right side of the plain ones when the left
  decides, and the sources rely on it (`(p.f1 = 3) and q^.ok`).
- It also clears each routine's frame. Apollo's code reads a few local variables before
  they are set, and compares records with unset fields. The m68k program finds what an
  earlier call left on its stack. That is usually the same each time, but part of it is
  an address, so cc 6.9 itself can make other code for the same file in another place.
  The native build always finds 0, or the value in `UNSET` where 0 would be wrong.
- The heap is laid out as on SR10.2 (`rt/heap.c`), and files are mapped on 32 KB
  segments. `mrh_$alloc` adds to the lower word of its pointer alone, so a mapped window
  must not cross 64 KB.
- `fpp.s` signals its errors with `trap #14` and the status in `d0`; `emu.c` runs the
  clean-up handler then. `floatop` relies on it for a constant no longword holds.
- `LIB_$CV_FP_IN`, a constant's digits to a double, is `rt.c`'s in both builds. The
  library's works in the 68881's registers, whose fractions have 64 bits, and the last
  digit depends on that: cc 6.9's `1e289` is not the nearest double.
- A file to read that this machine lacks is looked for under `$DCC_ROOT`.
- `$DCC_DIR` is the name the object and the listing give the working directory.
- In the test build, `$DCC_AT=HEX,...` prints the registers whenever one of these
  addresses is reached, and `$DCC_MEM=HEX,LENGTH` the memory there too. `$DCC_FILL`
  is the byte that new storage and the stack hold at first.
- `SYSTYPE` in the environment (`bsd4.3`) goes into the object's `.sri`. The object's
  `.mir` has the time 0, as cc 6.9's has.

## Native code: aarch64_be

    dcc/a64/dcc64 FILE.c -o FILE.o -nbss -pic

makes an ELF object for Domain/OS on SAU31, in the format of the source
repository's `docs/sau31-native-format.md`. Only the macOS build has this back end.

- `a64/a64_gen.pas` takes `run_backend`'s place when `$DCC_TARGET` is set. It gets the
  same trees as the m68k back end, before any optimization. `build_mac.py` renames
  `runbackend.pas`'s routine for it; the reconstruction itself is unchanged.
- It writes assembler text to `$DCC_S`. A construct it cannot do is reported
  (`aarch64 back end: ROUTINE: cannot do ...`) and leaves no file.
- It reads nodes, not C. What a tree does not say (does the heading end in `...`, what
  is in a structure) it asks `a64/a64_c.pas`. Another front end brings its own.
- There is no optimizer: every variable is in the frame, at the m68k's displacement. The
  code is short by the choice of instructions: a value goes straight to the register
  where it is needed, an address is part of the load or store, a constant part of the
  operation, and cells (3.1 to 3.3 of the format) are shared in a unit. A longword that
  was just stored in the frame is not loaded again, unless the object is volatile.
- Without `-bss` or `-nbss` it is `-nbss`, as in Apollo's compiler proper; the `cc` command
  gives that one `-bss`.
- A call under a heading with `...` has its arguments in the block and in the registers, for
  a routine that is defined without the `...`.
- `a64/cpp.py` is the preprocessor: clang's, with SR10.2's `/sys/ins` from `$DCC_ROOT`.
  Like SR10.2's `/usr/lib/cpp` it puts a macro's argument inside quotes too (`'x'`, `"x"`):
  as written, with its blanks, not expanded. `_IOR`, `CTRL` and the old `assert` need it.
  So does the `n` of `"\n"` when a parameter is called `n`, as there.

`dcc64 -returns FILE.c` makes no code. It lists the functions that are not void and can
end without a return value, whether they return one elsewhere, and where the file uses
the value (`a64/returns.py`). An old-style function without a type counts as `int`, so
most of the list is harmless; look at those whose value is used. Uses in other files are
not known. Conditions are not evaluated. In 437 files of the source repository it was
compared with clang's `-Wreturn-type`; they agree but for a function that ends in
`_exit` or `abort`, which is not listed.

`#section (code, data)` and `#module name, code, data` work as in cc 6.9: a routine after
the line goes to the code section, its static variables, strings and other constants to
the data section. A variable of the file stays in the unit's own section. The output has
dpc's names and flags for them: `.text.DCC.CODE`, `.moddata.DCC.DATA` with initial values
or `.bss.moddata.DCC.DATA` without. A section that is not pure (10.2 of the format) is
reached through a cell. clang's preprocessor refuses these lines, so `cpp.py` carries
them past it as pragmas.

`dcc64 -block NAME` (or `NAME,NAME`, or more than once; `$DCC_BLOCK` for the compiler
itself) names a function that takes the address of its last parameter for a list of
arguments, though its heading does not say so. Its arguments go in a block (4.3 of the
format). Give it where the function is defined and where it is called. `lists_last` in
`a64_gen.pas` has the libraries' own: `glb_print`, `glb_print_st`, `drml_printf`,
`rpc_$printf`, `strlog`, `execl`, `execle`, `execlp`, `invokel`, `invokele`, `invokelp`,
`regcmp`, `regex` and `ftn_$cs_concat`. A name of one program goes by the option, as another
program may have a plain function of that name.

`alloca` is a built-in when the unit does not define it: the stack goes down by the size,
rounded up to 16, until the function returns; a size of 0 gives 0. In such a function
the frame is reached from x29.

`a64/test/run.py` runs its programs on QEMU, with `-bss`, `-nbss` and `-nbss -pic`, and compares the
output with clang's for this machine. `--random N` does the same with random programs,
and `--calls N` with random argument lists: each goes to functions that take it from the
registers and from the block, with and without a heading. Run both after a change to calls.

The code does what cc 6.9's trees say, so its rules and its faults are the m68k's too:

- A short unsigned operand makes an expression `unsigned`, and so does a shift count.
- An `int` bit field is unsigned.
- `(7 - uc) * (3 - uc)`, unsigned, is one multiplication of the low halves (`mulu.w`),
  and wrong when a difference is below 0. Apollo's cc 6.9 makes the same.
- `(unsigned short)x` and `(unsigned char)x` keep the sign when `x` is a call's result,
  or an array or structure whose address was taken before. cc 6.9 makes `ext.l` too.
- In `x = !(2 > !c)` or `x = !(a ? b : c)` the variable `x` is the temporary for the inner
  value, and is read as a longword (or, a bit field, as its whole word) even when it is
  narrower. cc 6.9 makes `cmpi.l #2` of a `short` too. Assign through an `int`.
- Two values of `&&`, `||` or `!` in one operation can share a temporary:
  `(a && b) * (c || 5)`, inside a further `||`, multiplies the second by itself. Apollo's
  cc 6.9 makes the same object.
- `-c` of a `char` is done in a byte (`neg.b`): for -128 it is -128 again.
- `static int t[];`, then a routine with another data section (`#section`) that uses `t`,
  and only then its size: the routine gets the start of the file's data, not `t`.
  Apollo's cc 6.9 makes the same object. It warns that the size of `t` was zero.

Arguments of routines without a prototype go by their C type, which decides the
register. The tree does not have it: the front end notes it when it builds the call
(`a64_$note`). `build_mac.py` puts these lines into its copies of `c_expr_sem.pas` and
`add_node.pas`; the reconstruction is unchanged, and so are the m68k objects.

Of such an argument of 4 bytes, not a real number, both halves of the register (or of the
8 bytes on the stack) have the value. Old C lets a longword meet a parameter that is a
structure of 4 bytes (`leave("vcomp", SH_$INTERNAL)`), which on the m68k is the same.

## The heap's place matters

cc 6.9 has a slip that both images show: `distribute` in `add_node.pas` tests a
node's phase bit 21 before it looks at the node's kind. For a variable that word is
its type's address. So whether `(a + 1)[i]` becomes `a+1` indexed by `i` depends on
bit 21 of a heap address, on Domain/OS too. The source keeps the slip. `RT_HEAP` in
`rt.h` puts the heap where it was on the machine that made `ref/`, modulo 4 MB.

## Open

- **Overflow while folding** (`1e300*1e300`): dcc gives an error in both builds.
  cc 6.9 under MAME gives infinity, but that is no reference: a
  Domain/OS program starts with the overflow trap enabled (FPCR `F400`), and MAME
  seems not to raise it. What a real node did is not known.
- **`-tree af` leaves an empty `.bin`.** The next run then refuses to replace it, as
  it is not an object module. Delete it first; `check.py` does.
