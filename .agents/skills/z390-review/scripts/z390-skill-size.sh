#!/usr/bin/env bash
# Report whether one file is under the SKILL.md size limits.
# A relative path is joined to the clone root derived from this script.
# An absolute path is normalized as given.
# Input is --file PATH. A pass writes PATH: passes size check and exits 0.
# A fail writes PATH: fails size check and exits 0. An unreadable path
# writes z390-skill-size: PATH: cannot be read on stderr and exits 8.
# A normalized path outside the clone writes
# z390-skill-size: Invalid argument: file does not qualify and exits 8.
# A missing --file writes z390-skill-size: --file is required on stderr
# and exits 8. --file with no value writes z390-skill-size: --file needs
# a value. An unusable argument writes z390-skill-size: bad argument: ARG.
# It reads the named file. It does not change the caller's directory.
# It normalizes --file, rejects a path outside the clone, then counts
# non-empty lines and the characters on those lines, and writes the pass
# line or the fail line.

set -e

# Report an argument error and stop.
# Input is the message words in $*. Output is z390-skill-size: and that
# text on stderr, and exit 8. It has no side effects.
# It writes the line and exits.
fail() {
  printf '%s\n' "z390-skill-size: $*" >&2
  exit 8
}

# Path given by --file.
file_arg=

while [ $# -gt 0 ]; do
  case "$1" in
    --file)
      if [ $# -lt 2 ] || [ -z "$2" ]; then
        fail "--file needs a value"
      fi
      if [ -n "$file_arg" ]; then
        fail "bad argument: --file"
      fi
      file_arg=$2
      shift 2
      ;;
    *)
      fail "bad argument: $1"
      ;;
  esac
done

if [ -z "$file_arg" ]; then
  fail "--file is required"
fi

# Collapse . and .. in a path. Input is the path in $1. Output is the
# collapsed path on stdout. It has no side effects.
# slash_path is the input with backslashes turned into slashes.
# prefix is a leading slash, a drive, or empty. parts holds kept segments.
# part is one segment. last is the current stack length.
# old_ifs holds IFS while the path is split on slash.
normalize_path() {
  local slash_path prefix part last old_ifs
  local parts
  slash_path=$(printf '%s' "$1" | tr '\\' '/')
  prefix=
  case $slash_path in
    [A-Za-z]:/*)
      prefix=${slash_path%%/*}
      slash_path=${slash_path#*/}
      ;;
    /*)
      slash_path=${slash_path#/}
      ;;
  esac
  parts=
  last=0
  old_ifs=$IFS
  IFS=/
  set -f
  for part in $slash_path; do
    if [ -z "$part" ] || [ "$part" = "." ]; then
      continue
    fi
    if [ "$part" = ".." ]; then
      if [ "$last" -gt 0 ]; then
        last=$((last - 1))
        parts=${parts%/*}
        if [ "$last" -eq 0 ]; then
          parts=
        fi
      fi
      continue
    fi
    if [ "$last" -eq 0 ]; then
      parts=$part
    else
      parts=$parts/$part
    fi
    last=$((last + 1))
  done
  set +f
  IFS=$old_ifs
  case $1 in
    /*|\\*)
      printf '/%s\n' "$parts"
      ;;
    [A-Za-z]:*)
      printf '%s/%s\n' "$prefix" "$parts"
      ;;
    *)
      printf '%s\n' "$parts"
      ;;
  esac
}

# Directory of this script, then the clone root four levels above it.
script_dir=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
clone_root=$(CDPATH= cd -- "$script_dir/../../../.." && pwd)
# Normalize an absolute --file as given. Join a relative --file to the clone root, then normalize.
# target is the normalized path of --file.
case $file_arg in
  /*|\\*|[A-Za-z]:*)
    target=$(normalize_path "$file_arg")
    ;;
  *)
    target=$(normalize_path "$clone_root/$file_arg")
    ;;
esac
# root_norm is the normalized clone root.
root_norm=$(normalize_path "$clone_root")
case $target in
  "$root_norm"|"$root_norm"/*)
    ;;
  *)
    fail "Invalid argument: file does not qualify"
    ;;
esac

if [ ! -f "$target" ] || [ ! -r "$target" ]; then
  printf '%s\n' "z390-skill-size: $file_arg: cannot be read" >&2
  exit 8
fi

# Non-empty line count and character count of those lines.
lines=0
chars=0
# line is one line of the named file.
while IFS= read -r line || [ -n "$line" ]; do
  line=${line%$'\r'}
  if [ -n "$line" ]; then
    lines=$((lines + 1))
    chars=$((chars + ${#line}))
  fi
done < "$target"

if [ "$lines" -ge 500 ] || [ "$chars" -ge 21000 ]; then
  printf '%s\n' "$file_arg: fails size check"
else
  printf '%s\n' "$file_arg: passes size check"
fi
exit 0
