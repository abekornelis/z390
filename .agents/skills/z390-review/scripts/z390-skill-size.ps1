# Report whether one file is under the SKILL.md size limits.
# A relative path is joined to the clone root derived from this script.
# An absolute path is normalized as given.
# Input is --file PATH. tron and troff turn tracing on and off.
# Switches are case-insensitive. A pass writes PATH: passes size check
# and exits 0. A fail writes PATH: fails size check and exits 0. An
# unreadable path writes z390-skill-size: PATH: cannot be read on stderr
# and exits 8. A normalized path outside the clone writes
# z390-skill-size: Invalid argument: file does not qualify and exits 8.
# A missing --file writes z390-skill-size: --file is required on stderr
# and exits 8. --file with no value writes z390-skill-size: --file needs
# a value. An unusable argument writes z390-skill-size: bad argument: ARG.
# It reads the named file. It does not change the caller's directory.
# It normalizes --file, rejects a path outside the clone, then counts
# non-empty lines and the characters on those lines, and writes the pass
# line or the fail line.

# ErrorActionPreference stops the script on an error.
$ErrorActionPreference = 'Stop'

# Report an argument error and stop.
# Input is Message. Output is z390-skill-size: and that text on stderr,
# and exit 8. It has no side effects.
# It writes the line and exits.
function Fail-Run {
    param([string]$Message)
    [Console]::Error.WriteLine("z390-skill-size: $Message")
    exit 8
}

# Write a trace line when tracing is on.
# Input is Message, the trace text. Output is z390-skill-size: trace and
# that text on stderr when $script:Trace is true, and nothing when it is
# false. It reads $script:Trace. It has no other side effects.
# It tests the flag and writes the line.
function Trace-Run {
    param([string]$Message)
    if ($script:Trace) {
        [Console]::Error.WriteLine("z390-skill-size: trace $Message")
    }
}

# True after tron until troff. fileArg is the path given by --file.
$script:Trace = $false
$fileArg = ''
# The script's arguments, and the index into that list.
$argList = @($args)
$i = 0
while ($i -lt $argList.Count) {
    # arg is one script argument.
    $arg = [string]$argList[$i]
    if ($arg.Equals('tron', [StringComparison]::OrdinalIgnoreCase)) {
        $script:Trace = $true
        $i++
        continue
    }
    if ($arg.Equals('troff', [StringComparison]::OrdinalIgnoreCase)) {
        $script:Trace = $false
        $i++
        continue
    }
    if ($arg.Equals('--file', [StringComparison]::OrdinalIgnoreCase)) {
        if ((($i + 1) -ge $argList.Count) -or ([string]$argList[$i + 1]).Length -eq 0) {
            Fail-Run '--file needs a value'
        }
        if ($fileArg.Length -gt 0) { Fail-Run 'bad argument: --file' }
        $fileArg = [string]$argList[$i + 1]
        $i += 2
        continue
    }
    Fail-Run "bad argument: $arg"
}

if ($fileArg.Length -eq 0) { Fail-Run '--file is required' }

# Directory of this script, then the clone root four levels above it.
$scriptDir = Split-Path -Parent $PSCommandPath
$cloneRoot = (Resolve-Path (Join-Path $scriptDir '..\..\..\..')).Path
# Normalize an absolute --file as given. Join a relative --file to the clone root, then normalize.
# target is the normalized path of --file.
if ([IO.Path]::IsPathRooted($fileArg)) {
    $target = [IO.Path]::GetFullPath($fileArg)
} else {
    $target = [IO.Path]::GetFullPath((Join-Path $cloneRoot ($fileArg -replace '/','\')))
}
# rootFull is the normalized clone root. prefix is that root with a trailing separator.
$rootFull = [IO.Path]::GetFullPath($cloneRoot)
$prefix = $rootFull.TrimEnd('\') + '\'
if (-not ($target.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase) -or ($target.TrimEnd('\') -eq $rootFull.TrimEnd('\')))) {
    Fail-Run 'Invalid argument: file does not qualify'
}
Trace-Run $target

if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
    [Console]::Error.WriteLine("z390-skill-size: ${fileArg}: cannot be read")
    exit 8
}

# Non-empty line count and character count of those lines.
# text is the file content after line endings are folded to LF.
$text = [IO.File]::ReadAllText($target)
$text = $text.Replace("`r`n", "`n").Replace("`r", "`n")
if ($text.EndsWith("`n")) {
    $text = $text.Substring(0, $text.Length - 1)
}
$lines = 0
$chars = 0
if ($text.Length -gt 0) {
    # line is one folded line of text.
    foreach ($line in $text.Split("`n")) {
        if ($line.Length -gt 0) {
            $lines++
            $chars += $line.Length
        }
    }
}
Trace-Run "lines $lines chars $chars"

if (($lines -ge 500) -or ($chars -ge 21000)) {
    [Console]::Out.WriteLine("${fileArg}: fails size check")
} else {
    [Console]::Out.WriteLine("${fileArg}: passes size check")
}
exit 0
