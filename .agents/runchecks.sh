#!/usr/bin/env bash
# Run every skill checks directory, then the selftest catalogs.
# Input is no arguments. Skill-check output is the runner's PASS and FAIL
# lines on stdout and stderr. Exit 0 when every skill checks directory
# passes and every selftest catalog fails as its expect.txt requires. A
# bad argument or a missing runner writes z390-runchecks: on stderr and
# exits 8. A selftest directory with no expect.txt is skipped. Selftest
# stdout and stderr are captured. A catalog mismatch writes z390-runchecks:
# and the available mismatch detail, then exits 8.
# It reads cases under this directory and writes temporary files for each
# selftest run, including a CRLF copy of emptyexit. It does not change the
# caller's directory.
# It rejects arguments, runs each skill checks directory, checks each
# selftest catalog, then checks a CRLF copy of emptyexit.

set -e
# LC_ALL keeps the script's text comparisons in the C locale.
export LC_ALL=C

# crlf_tmp is the temporary directory that holds the CRLF emptyexit copy.
# Empty until that copy is created.
crlf_tmp=

# Remove the CRLF emptyexit copy when that directory was created.
# Input is none. Output is none. It removes crlf_tmp when that path is set.
# It has no other side effects.
# It removes the temporary tree.
cleanup_crlf() {
  if [ -n "$crlf_tmp" ]; then
    rm -rf "$crlf_tmp"
  fi
}
# Run cleanup_crlf when this script exits.
# Input is none. Output is none. cleanup_crlf removes crlf_tmp when that
# path is set. It has no other side effects.
# It registers cleanup_crlf for the EXIT signal.
trap cleanup_crlf EXIT

# Report an error and stop.
# Input is the message words in $*. Output is z390-runchecks: and that
# text on stderr, and exit 8. It has no side effects.
# It writes the line and exits.
fail() {
  printf '%s\n' "z390-runchecks: $*" >&2
  exit 8
}

if [ $# -ne 0 ]; then
  fail "unusable arguments: $1"
fi

# This script's directory, and the bash checks runner beside it.
root=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
runner=$root/skills/checks/run.sh
if [ ! -f "$runner" ]; then
  fail "runner is missing: $runner"
fi

# Set when at least one skill checks directory has a cases file.
found=0
# Skill checks. found records that a cases file was seen. dir is the
# checks directory. A runner failure stops the script.
for dir in "$root"/skills/*/checks; do
  if [ ! -f "$dir/cases.txt" ]; then
    continue
  fi
  found=1
  bash "$runner" "$dir" || fail "failed $dir"
done

if [ "$found" -eq 0 ]; then
  fail "no checks in $root/skills"
fi

# Run one selftest catalog and require exit 8 plus the expect.txt lines.
# Input is the checks directory in $1 and the failure label in $2. Output
# is none on success. A wrong exit or a missing expect.txt line writes
# z390-runchecks: and the label, then exits 8. It starts the runner and
# reads expect.txt and the captured streams. It writes and removes two
# temporary capture files. It has no other side effects.
# dir is the checks directory. label is the failure-text prefix. out and
# err are the captured stdout and stderr paths. code is the runner exit.
# line is one expect.txt line. kind and text are one expect.txt field.
# hay is the captured stream that field names. out_text and err_text are
# the captured streams kept in a mismatch line.
# It starts the runner, requires exit 8, then matches each remaining
# expect.txt field. Blank lines, # lines, and powershell-* lines are skipped.
check_catalog() {
  local dir=$1 label=$2
  local out err code line kind text hay out_text err_text
  out=$(mktemp)
  err=$(mktemp)
  bash "$runner" "$dir" >"$out" 2>"$err"
  code=$?
  if [ "$code" -ne 8 ]; then
    out_text=$(cat "$out")
    err_text=$(cat "$err")
    rm -f "$out" "$err"
    fail "$label $dir exit $code expected 8 stdout $out_text stderr $err_text"
  fi
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%$'\r'}
    case "$line" in
      ''|'#'*) continue ;;
      powershell-*) continue ;;
    esac
    kind=${line%%:*}
    text=${line#*:}
    text=${text# }
    case "$kind" in
      stderr|bash-stderr) hay=$(cat "$err") ;;
      stdout|bash-stdout) hay=$(cat "$out") ;;
      *)
        out_text=$(cat "$out")
        err_text=$(cat "$err")
        rm -f "$out" "$err"
        fail "$label $dir expect.txt $kind $text stdout $out_text stderr $err_text"
        ;;
    esac
    case "$hay" in
      *"$text"*) ;;
      *)
        rm -f "$out" "$err"
        fail "$label $dir expect.txt $kind $text stream $hay"
        ;;
    esac
  done < "$dir/expect.txt"
  rm -f "$out" "$err"
}

set +e
# Selftest catalogs. Each one must fail as its expect.txt requires.
# dir is one checks directory.
for dir in "$root"/selftest/*/checks; do
  if [ ! -f "$dir/expect.txt" ]; then
    continue
  fi
  check_catalog "$dir" failed
done

# CRLF copy of emptyexit. The stored catalog stays LF. The copy's cases.txt
# is rewritten with CRLF. The same expect.txt lines must appear.
crlf_tmp=$(mktemp -d) || fail "failed CRLF copy"
if ! cp -R "$root/selftest/emptyexit" "$crlf_tmp/emptyexit"; then
  fail "failed CRLF copy $crlf_tmp/emptyexit"
fi
# cases_crlf is the rewritten cases.txt. line is one cases.txt line.
cases_crlf=$crlf_tmp/emptyexit/checks/cases.txt
: > "$cases_crlf.out"
while IFS= read -r line || [ -n "$line" ]; do
  line=${line%$'\r'}
  printf '%s\r\n' "$line" >> "$cases_crlf.out"
done < "$root/selftest/emptyexit/checks/cases.txt"
mv "$cases_crlf.out" "$cases_crlf"
# dir is the copied checks directory.
dir=$crlf_tmp/emptyexit/checks
check_catalog "$dir" "failed CRLF copy"
set -e
exit 0
