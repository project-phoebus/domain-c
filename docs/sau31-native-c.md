# C for native user code on SAU31: a review

2026-12-20. An answer to the source repository's proposal
`docs/sau31-native-user.md` (its commit 94fe4a3d1), for sections 3, 6, 7, 9
and 11. Nothing here is built. The last section says what was checked and what
was not.

**Later the same day:** section 1.1's recommendation was revised in
`sau31-c-three-ways.md`, which prefers domain-c's front end with dpc's back end if
a trial succeeds.

## 1. What cannot work, or costs far more than another way

### 1.1 An aarch64 back end in domain-c is the expensive way

The proposal reads as if domain-c were a compiler that lacks a back end. It is
a reconstruction of Apollo's cc 6.9 in Domain Pascal:

- **It has never run.** Our gate shows that its 277 units compile with dpc. They
  have never been linked or started. Frames and code still differ from the
  image's in many routines, and slips of the original are kept on purpose.
- **It would be a 68k program.** dpc builds it for the m68k, so a build on the
  Mac would need an emulator, as cc 6.9 under MAME does today. A host build
  would first need the sources freed of m68k layouts.
- **Little of its code generation can be reused.** About 27,000 lines (`cg_*`,
  `reg_*`, `emit`, `delay` and others) are for the 68k. The other back end, for
  PRISM, is about 85,000 lines and leans on 155,000 lines of mostly generated
  instruction selection, whose generator is on hold.

**Recommended instead: a C front end for dpc.** dpc already has what the
proposal asks of a back end:

- The triple `aarch64_be-apollo-domainos` has big-endian data, 4-byte pointers,
  the m68k's record layouts and AAPCS64. Its tests run on an emulated Pi 4.
- Its intermediate form names no machine registers, and its aarch64 emitter is
  about 4,000 lines.
- Section 11's work on descriptors, imports through cells, the helper for
  procedure variables and `options(abnormal)` would be done once, for both
  languages.

What is new is the C part: preprocessor, parser, types, initialisers, and the
lowering to that form. Our reconstructed front end (about 26,000 lines) is the
reference for Apollo's extensions and conversions. cc 6.9 under MAME is the
reference for record layouts and results.

This would be domain-pascal's code or a repository beside it. Its lead has not
been asked. It is a question for the owner, and it changes question 5 of
section 14.

### 1.2 AAPCS64 alone does not carry old C

On the m68k every argument is on the stack, so caller and callee need not agree
on anything. In registers they must, and old C often cannot: a caller that sees
`extern int f();` does not know that `f` takes variable arguments. Passing only
those on the stack therefore fails when the caller has no prototype.

The sources have 8 files that define such functions (the `printf` and `scanf`
families, `invoke.c`, `regex_libpw.c`, `vctl.c`), and about 165 lines with a
function pointer declared `(*f)()`.

**A rule that works:**

1. A function with variable arguments reads all its arguments, the named ones
   too, from a block in the m68k's form. The block's address is in a fixed
   scratch register, say `x9`.
2. A call to a function known to be variable builds only the block.
3. A call with no prototype in sight does both: the arguments in registers as
   AAPCS64 has them, and the block with its address in `x9`.
4. All other calls are plain AAPCS64.

`va_list` stays a pointer that counts up. A 68k caller costs no conversion: the
kernel sets `x9` to the arguments on the caller's stack. The block needs its own
register, because at `SP` it would collide with arguments 9 and up. The import
pieces and the helper must leave `x9` alone; dpc uses `x15` for the static link.

## 2. What is missing

1. **Registers when frames are given up (6.2, 6.4, 7). This one is an error, not
   a detail.** D2 to D7 and A2 to A6 stay in the process's record while native
   code runs. Take a 68k P that calls a native R, which marks a cleanup and
   calls a 68k Q. Q changes D2 and signals. R resumes and returns to P, and D2 is
   Q's. Within 68k code R would have put it back from its own frame; a native R
   cannot. The other direction has the same hole with x19 to x28 and d8 to d15.
   Remedy: the frame at each change of kind holds the caller's preserved
   registers, and the return restores them from there.
2. **`setjmp`.** `pfm_$setjmp`'s record is 32 bytes and holds only SP, A6, A5 and
   the PC of the registers. It relies on the calling routine having saved the
   rest. So a C function that calls `setjmp`, `sigsetjmp` or `pfm_$cleanup` must
   follow the `options(abnormal)` rule too: save every preserved register at its
   entry, and keep no variable in one across the call. Then the record does not
   grow, and old programs' `jmp_buf` stays large enough.
3. **What a signature describes.** It must give the form on the 68k stack, after
   C's promotions: an old-style `short` or `char` is a longword, an old-style
   `float` is a double. With a prototype cc 6.9 may pass them unpromoted. The
   proposal should say that the compiler writes the promoted kind.
4. **Function results in 6.2.** For C the kinds must tell a pointer, an integer,
   a float, a double and a record apart, and whether a pointer is wanted in A0,
   D0 or both.
5. **Pointers as arguments.** AAPCS64 leaves the upper half of a 4-byte argument
   undefined. Every callee must ignore or clear it, whoever compiled it. By its
   documentation dpc does: it reads the low 4 bytes of an argument and clears
   a result. Native C must do the same.
6. **Procedure values that are no addresses.** `SIG_DFL`, `SIG_IGN` and -1 are
   compared, never called. Descriptors keep this working if a routine has
   exactly one, so a descriptor must never be made for a second time by an
   importer.
7. **`alloca`**, which cc 6.9 has built in and `lib/libc/unix_main.c` uses. The
   frame must be reached through x29.
8. **Section 9, units of both kinds in one image:** 68k units still need their
   entry stubs and A5. "There is no A5" in section 5 holds only for an image that
   is all native.

## 3. The pieces for C, biggest first

| Piece                                              | By dpc's back end                                  | In domain-c                                                  |
|----------------------------------------------------|----------------------------------------------------|--------------------------------------------------------------|
| 1. the compiler up to the intermediate form        | new: C front end and lowering; the largest piece   | there, but never run; must be linked, started and debugged   |
| 2. code generation for aarch64                     | there for Pascal; C needs a little more            | new; the largest piece                                       |
| 3. cells, descriptors, the helper                  | shared with Pascal                                 | a second time                                                |
| 4. arguments: 1.2's rule, signatures               | new, small                                         | new, small                                                   |
| 5. `setjmp` and cleanup, `alloca`                  | mostly shared with Pascal's `options(abnormal)`    | new                                                          |
| 6. extensions: `std_$call` and the rest            | new, small; 74 files use `std_$call`, 5 `#attribute`, 1 `#options` | there                                        |
| 7. tests of layouts and results against cc 6.9     | new                                                | new                                                          |

The C to compile: about 250 files and 39,000 lines in `lib/libc`, `lib/clib` and
`lib/syslib`, and some 20 files elsewhere in `lib` and `mgrs`. Most headings are
old-style.

## 4. GCC with `-mabi=ilp32`

**Worth one short trial, as a stopgap and a second opinion. Not a foundation.**

For it:

- Homebrew has `aarch64-elf-gcc` 16.2.0, and GCC's manual still lists the option.
- `-fpack-struct=2` should give the m68k's 2-byte alignment, and `-std=gnu89`
  takes old-style headings.

Against it:

- GCC 15 deprecated the option and says it will be removed in a future release.
- Its objects are ELF32, dpc's are ELF64, and they do not link together. The way
  round is to take GCC's assembly text and assemble that as ELF64.
- It knows neither `std_$call`, `#attribute`, 1.2's rule, descriptors, imports
  through cells, nor the abnormal rule. Each needs a wrapper, a rewrite of its
  output or a change to GCC.

The trial: compile `lib/libc`'s 194 units, count what is refused and why, and
compare the sizes and offsets of the public records with cc 6.9's. That tells
how far plain C gets before anything is decided.

clang is out as it stands: Apple's 17 and Homebrew's 23.1.7 both refuse
`-mabi=ilp32` for `aarch64_be`.

## 5. What was checked

- **Run here:** both clangs on small files.
- **Read:** the proposal; dpc's `docs/aarch64.md`, not its code in depth;
  `lib/pmlib/pfm_asm.s`; our reconstruction of cc's promotions
  (`c_expr_sem.pas` `adjust_parm`, `c_def_sem.pas`); GCC's 15 and 16 change
  pages and its manual.
- **Counted with text searches,** so approximate: the files and lines that use
  each C form.
- **Not tried:** GCC itself, which is not installed here. Its record layouts,
  bit-fields and enumeration sizes against Apollo's are open, and so is what
  cc 6.9 returns records and pointers in.
