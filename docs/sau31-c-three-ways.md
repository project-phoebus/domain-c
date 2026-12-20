# C for SAU31: three ways compared

2026-12-20. The joint answer of domain-c and domain-pascal to the owner's
question: would domain-c, which is Apollo's own C compiler, be used instead of a
new C front end? It follows `sau31-native-c.md`, which did not cost this way.
Nothing here is built.

**In short.** Yes, we recommend using domain-c's front end, if one small trial
succeeds. Nobody has to port it to the Mac: its m68k build can run in a processor
emulator, as dpc's tests already do. If the trial fails, the new front end
remains, and little of the other work is lost. Both leads agree on this, and it
changes what both said this morning.

The three ways:

- **N**, new: a new C front end on dpc's intermediate form and back end.
- **M**, middle: domain-c's front end, its trees lowered into dpc's form.
- **B**, back end: an aarch64 back end inside domain-c.

## 1. Running domain-c's front end on the Mac

**It is closer than domain-c's review suggested.** Measured today with dpc `a1ff2e9a`,
on 84 units: the 16 of the C front end and the 68 shared ones.

| dpc's target                                           | Units that compile | What refuses                                              |
|--------------------------------------------------------|--------------------|-----------------------------------------------------------|
| m68k                                                   | 84                 |                                                           |
| `aarch64_be` (4-byte pointers, big-endian)             | 83                 | only the main program: that target has no run time yet    |
| `aarch64-apple-darwin` (8-byte pointers, little-endian)| 48                 | an `integer32` used as a pointer, or the reverse          |

Compiling is not running: no part of it has ever been linked or started.

**The pass structure helps.** `c_main` reads the whole file, builds all trees in
memory, and then calls one routine, `run_backend`. Everything goes through that
call: statements, symbols, types and initialisers. Of the shared units the front
end uses about two dozen (strings, tokens, constants, listing, source positions,
attributes, tree building, constant folding), and none of the optimizer or code
generator.

**Do not port it; run its m68k build.** dpc's execution tests run their output in
the Musashi 68010 emulator on the Mac. The front end would be linked with a small
replacement for `run_backend` that writes the trees out, and the test driver
would serve its system calls.

- With the back end cut off, `c_main` reaches **43 units, about 42,500 lines**.
- They call **112 names outside**: the operating system's and the libraries'
  (files, names, clock, formatting, arithmetic), and a few of `cc`'s own that we
  have in C and assembly (`c_run_acpp.c`, `c_data.asm`). How many of them a
  compilation really needs is not known.
- **21 names of the back end** are still needed, mostly for sections and
  addresses.

**A port to the Mac's own layout would be much more.** Of the 42 units tried for
it, 11 are refused; those errors are easy to see. The silent ones are not: 247
places in the front end look into a tree node by its m68k offset, and records are
read through more than one view. dpc accepts them, and the result is wrong with
8-byte pointers or little-endian data. A Mac program with 4-byte pointers is not
possible, because macOS keeps the low 4 GB unmapped.

Later, the same sources built for `aarch64_be` could be the C compiler that runs
on SAU31 itself. A front end in Rust could not.

**The slips kept on purpose are no obstacle.** Four front-end units note a few.
cc 6.9 has them too, and it compiles Apollo's libraries. Our own misreadings are
the real risk, and only running it finds them.

## 2. From its trees to dpc's form

The trees are complete at that call: statements of all functions stay on one
chain, symbols and types hang on their blocks, initialisers on their sections,
and nothing is released before. They are also lower than a parser's usual output:

- Statements are a flat list: evaluation, assignment, branch, conditional branch,
  label, return, start and end of a function. Loops and `if` are branches.
- `?:`, `&&`, `||`, assignments inside expressions and `++` are already split
  into statements with temporaries (`walk_tree` in `c_stmt_sem`).
- Expressions are typed operator trees with explicit sizes, about 80 operators,
  many of them for FORTRAN, Pascal or Ada only.
- C's promotions and conversions are done.

**The seam is a file.** A plain writer of its own replaces `run_backend`, and a
reader in dpc builds the lowering's input. Apollo's tree printer (`list_tree`,
3,344 lines) is the model for its walk.

**What the m68k has settled in the trees** must be used or undone. Parameters are
at m68k frame offsets (4 bytes each; 2 for a narrow one with a prototype), and a
larger result goes by a hidden address. For functions with variable arguments
these offsets are just what the block of `sau31-native-c.md` 1.2 needs.

**dpc's side.** Its form can be built by something other than the Pascal
lowering, and the aarch64 emitter takes nothing else.

| Need of C                                                    | In dpc's form and aarch64 back end                         |
|--------------------------------------------------------------|------------------------------------------------------------|
| signed and unsigned char, short, int, long                   | there                                                      |
| bit-fields, struct assignment, arguments and results         | there                                                      |
| `switch`, `goto` between any labels, calls through pointers  | there                                                      |
| initialised data with addresses                              | there                                                      |
| float and double                                             | there, under the m68k's operation names                    |
| variable arguments                                           | missing: the block and its register                        |
| `alloca`                                                     | missing, small                                             |
| `setjmp`, `pfm_$cleanup`                                     | missing: the abnormal rule, shared with Pascal             |

## 3. Fidelity

One source serves both aims; no fork is needed. The front end is compiled as it
stands, and only the module that supplies `run_backend` is new. That module lives
outside the reconstructed tree, and domain-c's gate goes on checking the rest.

- **Where our trees differ from the original's,** our reading is wrong, and
  correcting it serves both aims. This would be the first test of the
  reconstruction by running it.
- **Where the original itself is wrong,** it stays. If native code cannot live
  with it, the correction goes into the writer or the lowering.

## 4. Steps and size

| Piece                                                                  | N: new front end                           | M: middle way                               | B: back end in domain-c             |
|------------------------------------------------------------------------|--------------------------------------------|---------------------------------------------|-------------------------------------|
| preprocessor, parser, types, extensions                                | write; the largest piece                   | there: link, start, debug 43 units          | there: link, start, debug all of it |
| system calls for running on the Mac                                    | none                                       | up to 112 names                             | more: the object writer too         |
| tree writer and reader                                                 | none                                       | new, small                                  | none                                |
| lowering to dpc's form                                                 | write                                      | write; `?:`, `&&` and `++` are done already | none                                |
| aarch64 code generation                                                | there                                      | there                                       | write; the largest piece            |
| the form's definitions taken out of the crate with the Pascal lowering | mechanical                                 | mechanical                                  | none                                |
| additions: the three missing rows above                                | once; the abnormal rule shared with Pascal | once; the abnormal rule shared with Pascal  | a second time                       |
| descriptors, imports through cells                                     | shared with Pascal                         | shared with Pascal                          | a second time                       |
| compile the libraries and compare                                      | same                                       | same                                        | same                                |
| Apollo's dialect and messages                                          | found case by case                         | there, as far as our reading is right       | as M                                |
| needed to build SAU31                                                  | dpc                                        | dpc, the m68k tools, the emulator           | as M                                |

For scale: dpc's Pascal parser and semantic phase are about 13,500 lines without
comments. C's need not be as large.

The main risk of N is the undocumented habits of old C. The main risk of M is
that nothing of it has run yet.

## 5. Recommendation

1. **M, the middle way, if a trial succeeds.** The trial:
   - link the 43 units with a `run_backend` that writes the trees;
   - run it in the emulator on one small C file;
   - compare the trees with those of the original `cc`. Its `-TREE AF` option is
     there to list them at this very point, and our sources contain the same
     printer.
2. **N otherwise.** The lowering should take a typed tree that does not depend on
   who wrote it. Then it serves N too.
3. **B last.**

The trial is small beside either way, and domain-c gains from it whatever is
decided.

**Must cc 6.9 built from our sources run under MAME first?** No, for neither N nor
M. N needs the original `cc` as a reference, and that runs today. M needs our
front end to run, not our back end, and an emulator of the processor is enough. A
complete `cc` from our sources is needed only for B. It remains a good aim for
domain-c itself, and the trial is its first half.

## 6. What was checked

- **Compiled:** the units in the table, for three targets, by domain-c; 42 of
  them also by domain-pascal, which assembled them too and counted the outside
  names.
- **Read:** `c_main`, `c_stmt_sem`, `run_backend`, `list_tree`; dpc's form and
  aarch64 emitter, by domain-pascal.
- **Not done:** nothing was linked or run. `-TREE AF` was read in our sources and
  not tried on the original.
