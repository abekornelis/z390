#!/usr/bin/env bash
# List created and edited paths in this clone.
# Input is none, or --body-file PATH. With no --body-file, the script reads
# git status --porcelain -z -uall in the clone that contains this script.
# With --body-file, it reads that file as the same NUL-separated status.
# A relative --body-file is joined to that clone. Output is one path per
# line, sorted, and exit 0. An empty change writes nothing. A deleted path
# is omitted. A rename or copy writes the new path. On a live git read, a
# path that is not an existing file is omitted. With --body-file, the
# working tree is not read. A bad argument, an unreadable --body-file, or
# a failed git status writes z390-change-list: on stderr and exits 8.
# It reads git or the named file. It does not change the index or the
# caller's directory.
# It chooses the status source, reads each NUL record, keeps the new name
# of a rename or copy, omits a deleted path, and prints the kept paths.

set -e

# Report an error and stop.
# Input is the message words in $*. Output is z390-change-list: and that
# text on stderr, and exit 8. It has no side effects.
# It writes the line and exits.
fail() {
  printf '%s\n' "z390-change-list: $*" >&2
  exit 8
}

# body_file is the path given by --body-file. Empty means a live git read.
body_file=

# Read the switches into body_file.
while [ $# -gt 0 ]; do
  case "$1" in
    --body-file)
      if [ $# -lt 2 ] || [ -z "$2" ]; then
        fail "--body-file needs a value"
      fi
      if [ -n "$body_file" ]; then
        fail "bad argument: --body-file"
      fi
      body_file=$2
      shift 2
      ;;
    *)
      fail "bad argument: $1"
      ;;
  esac
done

# Directory of this script, then the clone root four levels above it.
# script_dir is this script's directory. clone_root is the clone root.
script_dir=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
clone_root=$(CDPATH= cd -- "$script_dir/../../../.." && pwd)

# status_file holds the NUL-separated status. kept_file holds each kept
# path. live is 1 for a git read.
status_file=$(mktemp)
kept_file=
live=1
# Remove the temporary status and path files.
# Input is none. Output is none. It removes status_file and kept_file.
# It has no other side effects.
# It removes each file when that name is set.
cleanup() {
  if [ -n "$status_file" ]; then
    rm -f "$status_file"
  fi
  if [ -n "$kept_file" ]; then
    rm -f "$kept_file"
  fi
}
# Remove temporary files when the script exits.
# Input is none. Output is none. It calls cleanup. cleanup removes the
# temporary files. It has no other side effects.
# It registers cleanup for EXIT.
trap cleanup EXIT

# Read live git status, or the --body-file bytes.
if [ -z "$body_file" ]; then
  # rc is git's exit status.
  rc=0
  git -C "$clone_root" status --porcelain -z -uall >"$status_file" || rc=$?
  if [ "$rc" -ne 0 ]; then
    fail "git status --porcelain -z -uall failed ($rc)"
  fi
else
  live=0
  # target is the --body-file path. A relative path is joined to the clone.
  target=$body_file
  case $target in
    /*|[A-Za-z]:[\\/]*) ;;
    *) target=$clone_root/$body_file ;;
  esac
  if [ ! -f "$target" ] || [ ! -r "$target" ]; then
    fail "$body_file: cannot be read"
  fi
  cat "$target" >"$status_file"
fi

# Keep each created or edited path from the status records.
# kept_file holds each kept path once. record is one status record.
kept_file=$(mktemp)
# old is the rename or copy source, discarded. path is the kept path.
# x and y are the two status letters.
while IFS= read -r -d '' record || [ -n "$record" ]; do
  if [ -z "$record" ]; then
    continue
  fi
  x=${record:0:1}
  y=${record:1:1}
  path=${record:3}
  path=${path//\\//}
  case $x$y in
    *R*|*C*)
      IFS= read -r -d '' old || true
      ;;
  esac
  case $x$y in
    *D*)
      continue
      ;;
  esac
  if [ -z "$path" ]; then
    continue
  fi
  if [ "$live" -eq 1 ] && [ ! -f "$clone_root/$path" ]; then
    continue
  fi
  printf '%s\n' "$path" >>"$kept_file"
done <"$status_file"

# Print the kept paths in sorted order.
if [ -s "$kept_file" ]; then
  LC_ALL=C sort -u "$kept_file"
fi
exit 0
