#!/usr/bin/env bash
# Report whether one file is under the SKILL.md size limits.
# The path is relative to the clone root derived from this script.
# Input is --file PATH. A pass writes PATH: passes size check and exits 0.
# A fail writes PATH: fails size check and exits 0. An unreadable path
# writes PATH: cannot be read on stderr and exits 8. A missing --file
# writes z390-skill-size: --file is required on stderr and exits 8.
# --file with no value writes z390-skill-size: --file needs a value.
# An unusable argument writes z390-skill-size: bad argument: ARG.
# It reads the named file. It does not change the caller's directory.
# It counts non-empty lines and the characters on those lines, then
# writes the pass line or the fail line.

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

# Directory of this script, then the clone root four levels above it.
script_dir=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
clone_root=$(CDPATH= cd -- "$script_dir/../../../.." && pwd)
target=$clone_root/$file_arg

if [ ! -f "$target" ] || [ ! -r "$target" ]; then
  printf '%s\n' "$file_arg: cannot be read" >&2
  exit 8
fi

# Non-empty line count and character count of those lines.
lines=0
chars=0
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
