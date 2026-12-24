# dcc: the reconstructed cc 6.9 as a program

dcc is this repository's C compiler, built from the Pascal sources as they are.
There are two builds:

- **macOS** (`build_mac.py`): an arm64 program, compiled with dpc's `--m68k-data`
  mode, which keeps the m68k's data model on macOS.
- **m68k** (`build.py`): the same sources as an m68k program in an emulator. It is
  the test build. Where the two differ, the fault is in dpc or in the run time;
  where both differ from Apollo's cc 6.9, it is in the reconstruction.

**State, 2026-12-24.** The front end works in both. Their trees equal Apollo's for
all 13 files of `ref/`, 13,473 lines. The back end
runs but writes no object yet: dpc refuses nested routines as parameters
(`docs/dpc-gaps.md` 21), and every object needs one.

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
| `rt/mac.c` | the macOS frame: start-up, clean-up handlers, floating-point faults, the library's few assembly routines |
| `rt/emu.c`, `rt/m68k.ld` | the m68k frame: loads the program, turns a call of an outside name into a call of `rt.c` |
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

- `fpp.s` signals its errors with `trap #14` and the status in `d0`; `emu.c` runs the
  clean-up handler then. `floatop` relies on it for a constant no longword holds.
- `LIB_$CV_FP_IN`, a constant's digits to a double, is `rt.c`'s in both builds. The
  library's works in the 68881's registers, whose fractions have 64 bits, and the last
  digit depends on that: cc 6.9's `1e289` is not the nearest double.
- `SYSTYPE` in the environment (`bsd4.3`) goes into the object's `.sri`. The object's
  `.mir` has the time 0, as cc 6.9's has.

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
- **The back end:** the names of `LOC_BUILD__` and others have no function yet.
- **The preprocessor** has no reconstruction.
