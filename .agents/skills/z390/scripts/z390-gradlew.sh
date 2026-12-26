#!/usr/bin/env bash
# Start the groovy suite with a local unpacked Gradle distribution.
# Input is an optional --tests PATTERN. Arguments are case-sensitive. With
# no --tests, the full groovy suite runs. Output is Gradle's text, exit 0
# when the suite succeeds, and exit 8 when the suite fails. A wrapper
# error writes z390-gradlew: and the detail on stderr and exits 8. When
# the unpacked distribution is absent from the chosen Gradle user home,
# the script does not download.
# It reads z390test/gradle/wrapper/gradle-wrapper.properties and the chosen
# Gradle user home. It sets GRADLE_USER_HOME for the child Gradle run. It
# changes to z390test and restores the caller's directory on exit.
# It checks the arguments, reads the distribution name, chooses the Gradle
# user home, locates the unpacked gradle script, and starts that Gradle
# with test.

set -e

# saved_cwd is the caller's directory, restored on every exit.
saved_cwd=$(pwd)

# Restore the caller's working directory.
# Input is none. Output is none. It changes back to saved_cwd. It has no
# other side effects.
# It cds to the saved directory.
restore_cwd() {
  cd "$saved_cwd" || true
}

# Report an error and stop.
# Input is the message words in $*. Output is z390-gradlew: and that text
# on stderr, and exit 8. It restores the caller's directory. It has no
# other side effects.
# It restores the directory, writes the line, and exits.
fail() {
  restore_cwd
  printf '%s\n' "z390-gradlew: $*" >&2
  exit 8
}

# Report an unexpected failure and stop.
# Input is none. Output is z390-gradlew: unexpected failure and the line
# number on stderr, and exit 8. It restores the caller's directory. It
# has no other side effects.
# It restores the directory, writes the line, and exits.
trap 'restore_cwd; printf "%s\n" "z390-gradlew: unexpected failure at line $LINENO" >&2; exit 8' ERR

# tests_pattern is the --tests value. tests_set is 1 after --tests.
tests_pattern=
tests_set=0

while [ $# -gt 0 ]; do
  case "$1" in
    --tests)
      if [ $# -lt 2 ] || [ -z "$2" ]; then
        fail "--tests needs a value"
      fi
      if [ "$tests_set" -eq 1 ]; then
        fail "bad argument: --tests"
      fi
      tests_pattern=$2
      tests_set=1
      shift 2
      ;;
    *)
      fail "bad argument: $1"
      ;;
  esac
done

# Directory of this script, then the clone root four levels above it.
script_dir=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
clone_root=$(CDPATH= cd -- "$script_dir/../../../.." && pwd)

# props_path is the wrapper properties file. test_dir is z390test.
props_path=$clone_root/z390test/gradle/wrapper/gradle-wrapper.properties
test_dir=$clone_root/z390test
[ -f "$props_path" ] || fail "z390test/gradle/wrapper/gradle-wrapper.properties cannot be read"
[ -d "$test_dir" ] || fail "z390test is missing"

# Read one property from gradle-wrapper.properties.
# Input is the property name in $1. Output is the unescaped value on
# stdout, or nothing when the name is absent. It reads props_path. It has
# no other side effects.
# want is the requested property name. line is one properties line. key
# is the name before '='. value is the text after '='.
# It reads the file and prints the matching value.
read_wrapper_property() {
  local want line key value
  want=$1
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%$'\r'}
    case "$line" in
      ''|'#'*|'!'*) continue ;;
    esac
    case "$line" in
      *=*) ;;
      *) continue ;;
    esac
    key=${line%%=*}
    value=${line#*=}
    key=${key#"${key%%[![:space:]]*}"}
    key=${key%"${key##*[![:space:]]}"}
    value=${value#"${value%%[![:space:]]*}"}
    value=${value%"${value##*[![:space:]]}"}
    if [ "$key" = "$want" ]; then
      value=${value//\\:/:}
      value=${value//\\\\/\\}
      printf '%s\n' "$value"
      return 0
    fi
  done < "$props_path"
  return 0
}

# dist_url is the wrapper distribution URL. dist_zip is its file name.
# dist_name is that file name without .zip. unpacked_name is the unpacked
# Gradle directory for that version.
dist_url=$(read_wrapper_property distributionUrl) || fail "z390test/gradle/wrapper/gradle-wrapper.properties cannot be read"
[ -n "$dist_url" ] || fail "distributionUrl is absent"
dist_zip=${dist_url##*/}
case "$dist_zip" in
  *.zip|*.ZIP) dist_name=${dist_zip%.*} ;;
  *) fail "distributionUrl does not name a zip" ;;
esac
unpacked_name=$dist_name
case "$dist_name" in
  *-bin|*-BIN) unpacked_name=${dist_name%-*} ;;
  *-all|*-ALL) unpacked_name=${dist_name%-*} ;;
esac

# Find the unpacked gradle script for one Gradle user home.
# Input is the home in $1. Output is the gradle path on stdout, or
# nothing when that start script is absent. When more than one hash
# directory holds the start script, the first path in name order is used.
# It reads wrapper/dists under that home. It has no other side effects.
# home is the Gradle user home. base is the distribution directory.
# hash is one hash directory. candidate is one gradle path.
# It walks the hash directories and prints the first matching start script.
find_gradle() {
  local home base hash_list hash candidate
  home=$1
  base=$home/wrapper/dists/$dist_name
  [ -d "$base" ] || return 0
  # hash_list is the hash directories in name order.
  hash_list=$(find "$base" -mindepth 1 -maxdepth 1 -type d | LC_ALL=C sort)
  while IFS= read -r hash; do
    [ -n "$hash" ] || continue
    candidate=$hash/$unpacked_name/bin/gradle
    if [ -f "$candidate" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done <<EOF
$hash_list
EOF
  return 0
}

# default_home is HOME/.gradle. set_home is GRADLE_USER_HOME when set.
default_home=
if [ -n "${HOME-}" ]; then
  default_home=$HOME/.gradle
fi
set_home=${GRADLE_USER_HOME-}
# chosen_home is the Gradle user home used for this run. start_script is
# the unpacked gradle script in that home.
chosen_home=
start_script=
if [ -n "$set_home" ]; then
  start_script=$(find_gradle "$set_home")
  if [ -n "$start_script" ]; then
    chosen_home=$set_home
  fi
fi
if [ -z "$chosen_home" ]; then
  [ -n "$default_home" ] || fail "HOME is unset"
  start_script=$(find_gradle "$default_home")
  if [ -n "$start_script" ]; then
    chosen_home=$default_home
  fi
fi
[ -n "$chosen_home" ] || fail "unpacked distribution is absent"

cd "$test_dir" || fail "z390test is missing"
# gradle_exit is the unpacked Gradle exit code.
set +e
if [ "$tests_set" -eq 1 ]; then
  GRADLE_USER_HOME=$chosen_home "$start_script" test --tests "$tests_pattern"
  gradle_exit=$?
else
  GRADLE_USER_HOME=$chosen_home "$start_script" test
  gradle_exit=$?
fi
set -e
restore_cwd
if [ "$gradle_exit" -eq 0 ]; then
  exit 0
fi
exit 8
