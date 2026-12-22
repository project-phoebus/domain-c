#!/bin/sh
# cc_check.sh - compile each translated unit with dpc (best effort) and
# compare it with its unit in cc.m68k and cc.a88k (tools/coff_compare.py).
#
#   tools/cc_check.sh [FILE.pas ...]     (default: every unit file in the tree)
#
# A unit file is a .pas that is not an insert (*.ins.pas, *.pvt.pas) under
# the tree's source roots.  A unit missing from a binary is skipped for it.
# dpc errors fail the check; best-effort warnings do not.
# dpc compiles as Pascal Rev 8.89 does (--compiler-revision), which built
# both binaries.
#
# Then the data check (tools/cc_datacheck.py --objects, on the objects
# just compiled): each unit's initialized data (its module data block and
# the named sections it defines) against the image's initial bytes; a
# data difference fails the check, a layout one (dpc's order or
# alignment of cells) and those tools/cc_datacheck_known.txt lists do
# not.  CC_NODATA=1 leaves it out.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
cd "$here" || exit 1
: "${DPC:=$HOME/src/domainos-archeology/domain-pascal/target/stable/bin/dpc}"
export DPC
m68k=ctape/install/ri.apollo.cc.v.6.9.m/cc.m68k
a88k=ctape/install/ri.apollo.cc.v.6.9.mpx/cc.a88k
if [ $# -eq 0 ]; then
  set -- $(find lang lang2 ivory us us1 moon_unit misc_server -name '*.pas' \
             ! -name '*.ins.pas' ! -name '*.pvt.pas' 2>/dev/null | sort)
fi
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
fail=0
# dpc gaps in inserts: a rule whose file is an insert (*.ins.pas,
# *.pvt.pas) rewrites a scratch copy of it at its tree path under
# $scratch/inc, which every unit's compilation searches first: dpc looks
# an include up in its working directory, then in the -I directories in
# order, so coff_compare runs in $scratch/inc with the tree as -I.
inc=$scratch/inc
mkdir -p "$inc"
for ins in $(awk -F'\t' '$1 ~ /\.(ins|pvt)\.pas$/ { print $1 }' tools/cc_gap_rewrites.txt | sort -u); do
  mkdir -p "$inc/$(dirname "$ins")"
  cp "$ins" "$inc/$ins"
  awk -F'\t' -v f="$ins" '$1 == f { print $2 }' tools/cc_gap_rewrites.txt |
    while IFS= read -r r; do perl -pi -e "$r" "$inc/$ins"; done
done
# the generated ISC's action modules (no .blocks record) and the named
# units before them are compared by tools/cc_isc_check.py, driven by the
# generator's manifest (docs/questions.md 268)
manifest=moon_unit/isc_prism_dervobjs/dseeaggs/iscg_input/hd69fbe76.000/iscg_input/iscg_names.txt
isc_files=
for f in "$@"; do
  case "$f" in
    *iscg_input/*.pas)
      if awk -F'\t' -v b="$(basename "$f")" '($1 == "module" || $1 == "unit") && $2 == b { found = 1 }
           END { exit !found }' "$manifest"; then
        isc_files="$isc_files $f"
        continue
      fi ;;
  esac
  # dpc gaps (docs/dpc-gaps.md): compile a rewritten scratch copy, named
  # as the unit (coff_compare picks the binary's unit by the file name)
  src=$here/$f
  rules=$(awk -F'\t' -v f="$f" '$1 == f { print $2 }' tools/cc_gap_rewrites.txt)
  if [ -n "$rules" ]; then
    src=$scratch/$(basename "$f")
    cp "$f" "$src"
    printf '%s\n' "$rules" | while IFS= read -r r; do perl -pi -e "$r" "$src"; done
  fi
  for bin in $m68k $a88k; do
    # a unit whose source differs between the binaries tests the
    # conditional variable cc_a88k (%var cc_a88k; %if cc_a88k %then ...)
    config=
    [ "$bin" = "$a88k" ] && config="-config cc_a88k"
    keep=$scratch/obj/$(printf '%s' "${f%.pas}" | tr / _).$(basename "$bin")
    # every unit was built by Pascal Rev 8.89: its PAS_$WRITE format
    # words' size field for chars and char arrays (dpc's default is
    # SR10.2's 0; docs/rev889-patterns.md 170)
    # options of single units (tools/cc_unit_options.txt): the externals
    # the image reaches through cells below A5
    opts=$(awk -F'\t' -v f="$f" '$1 == f { print $2 }' "$here/tools/cc_unit_options.txt")
    out=$(cd "$inc" && python3 "$here/tools/coff_compare.py" --keep "$keep" --binary "$here/$bin" --unit "${f%.pas}" "$src" -- --rev889-format-words --compiler-revision=8.89 -I "$here" $config $opts 2>&1)
    rc=$?
    case "$out" in
      *"no single unit"*) continue ;;
    esac
    printf '%s\t%s\t%s\n' "$f" "$(basename "$bin" | sed 's/^cc\.//')" "$keep/prog.o" >> "$scratch/objs.txt"
    errs=$(printf '%s\n' "$out" | grep -c ': error:')
    warns=$(printf '%s\n' "$out" | grep -c 'best effort')
    summary=$(printf '%s\n' "$out" | grep 'routine(s):' | tail -1)
    printf '%-50s %-8s rc=%d errors=%d best-effort=%d  %s\n' \
      "$f" "$(basename "$bin")" "$rc" "$errs" "$warns" "$summary"
    if [ "$rc" -ne 0 ] || [ "$errs" -ne 0 ]; then
      printf '%s\n' "$out" | grep -A3 ': error:' | head -20
      fail=1
    fi
  done
done
if [ -n "$isc_files" ]; then
  python3 tools/cc_isc_check.py $isc_files || fail=1
fi
python3 tools/cc_addrcheck.py "$@" || fail=1
# the generated ISC (docs/iscg-design.md): the committed units must be
# what tools/iscg_gen.py generates from the rule file
case " $* " in
  *iscg_input/*) python3 tools/iscg_gen.py --check || fail=1 ;;
esac
if [ -z "${CC_NODATA:-}" ] && [ -s "$scratch/objs.txt" ]; then
  python3 tools/cc_datacheck.py -q --objects "$scratch/objs.txt" || fail=1
fi
exit $fail
