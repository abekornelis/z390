# Print each bash function, PowerShell function, or Java method a diff
# adds or alters, and each added hunk of every other changed file.
# Paths in the diff are relative to the caller's working directory.
# Input is --diff-file PATH. tron and troff turn tracing on and off.
# Switches are case-insensitive. Output is one block per routine or hunk
# on stdout, each ending with ---, and exit 0. A bad argument, an
# unreadable diff or source file, or a leaving path on a parsed file or a
# hunk file writes z390-diff-prep: on stderr and exits 8.
# It reads the diff and the source files named in it. It does not change
# the caller's directory. It writes no temporary files.
# It records each changed file and its added and deleted lines, then prints
# the touched routines of a bash, PowerShell, or Java file, or the added
# lines of any other file. The parse uses state, the parse position;
# dropped, true while the current section is left out; line, one diff
# line; path, the new-file path; tab, the index of a tab in that path;
# hdr, the hunk header body; end, the index that ends that body; plusAt,
# the index of the new-file plus; plus, the new-file range text; comma,
# the index of the range comma; start, the new-file start; and count, the
# new-file line count. file is one kept changed file. kind is how that
# file is printed. A +++ line is a new-file header only after a --- line.

# ErrorActionPreference stops the script on an error.
$ErrorActionPreference = 'Stop'

# Report an error and stop.
# Input is Message. Output is z390-diff-prep: and that text on stderr, and
# exit 8. It has no side effects.
# It writes the line and exits.
function Fail-Run {
    param([string]$Message)
    [Console]::Error.WriteLine("z390-diff-prep: $Message")
    exit 8
}

# Write a trace line when tracing is on.
# Input is Message, the trace text. Output is z390-diff-prep: trace and
# that text on stderr when $script:Trace is true, and nothing when it is
# false. It reads $script:Trace. It has no other side effects.
# It tests the flag and writes the line.
function Trace-Run {
    param([string]$Message)
    if ($script:Trace) {
        [Console]::Error.WriteLine("z390-diff-prep: trace $Message")
    }
}

# Read a text file as lines, with carriage returns removed.
# Input is Path. Output is the lines, or an empty array for an empty file.
# A final line ending does not produce an extra empty line. It reads the
# file and has no other side effects.
# Local text is the file with line endings normalized to LF.
function Read-TextLines {
    param([string]$Path)
    $text = [IO.File]::ReadAllText($Path)
    $text = $text.Replace("`r`n", "`n").Replace("`r", "`n")
    if ($text.EndsWith("`n")) {
        $text = $text.Substring(0, $text.Length - 1)
    }
    if ($text.Length -eq 0) {
        return @()
    }
    return @($text.Split("`n"))
}

# Report whether a diff path is left out of the report.
# Input is Path. Output is true for cases.txt, fixtures.txt, a name
# containing .binary., or a name ending in .md, and false otherwise. It has
# no side effects.
# Local base is the file name. It matches that name.
function Test-DropPath {
    param([string]$Path)
    $base = [IO.Path]::GetFileName($Path)
    if ($base -ceq 'cases.txt' -or $base -ceq 'fixtures.txt') { return $true }
    if ($base.EndsWith('.md')) { return $true }
    if ([regex]::IsMatch($base, '\.binary\.')) { return $true }
    return $false
}

# Classify a path as java, powershell, bash, or hunk.
# Input is Path. Output is that word. It has no side effects.
# Local base is the file name. A .java or .sh name selects the language.
# A .ps1 suffix selects PowerShell without regard to case.
# A path under bash/ is bash. Anything else is hunk.
function Get-FileKind {
    param([string]$Path)
    $base = [IO.Path]::GetFileName($Path)
    if ($base.EndsWith('.java')) { return 'java' }
    if ($base.EndsWith('.ps1', [StringComparison]::OrdinalIgnoreCase)) { return 'powershell' }
    if ($base.EndsWith('.sh')) { return 'bash' }
    if ([regex]::IsMatch($Path, '(^|/)bash/')) { return 'bash' }
    return 'hunk'
}

# Take a Java method name from one source line.
# Input is Text, one source line. Output is the name, or null when the line is not a method
# declaration. It has no side effects.
# Locals are code, the line without a trailing brace; braceAt, the brace
# index; parenAt, the parenthesis index; before, the text before that
# parenthesis; name, the candidate method name; spaceAt, the last space
# in before; dotAt, the last dot in name; word, one rejected keyword;
# rest, the text after the opening parenthesis; depth, the parenthesis
# depth; closeAt, the matching close index; i, the scan index; ch, one
# character; after, the text around the closing parenthesis; throwsWord,
# true when that suffix is throws; first, the first word; sp, the first
# space index; and par, the parenthesis index in that first word.
# It rejects a line that is not a declaration, including a line whose first
# word is new and a line whose name is Copyright and whose parentheses
# contain only C, takes the name before the parenthesis, and accepts that name
# when the text after the matching parenthesis is empty, starts with a brace,
# or is the word throws. A line that opens ( and does not close it still
# yields the name.
function Get-JavaName {
    param([string]$Text)
    # Reject a blank line, a line comment, an annotation, or a line with no parenthesis.
    if ([string]::IsNullOrEmpty($Text)) { return $null }
    if ($Text.StartsWith('//') -or $Text.StartsWith('@')) { return $null }
    if (-not $Text.Contains('(')) { return $null }
    # Reject a new expression. The first word is new.
    $first = $Text
    $sp = $Text.IndexOf(' ')
    if ($sp -ge 0) { $first = $Text.Substring(0, $sp) }
    $par = $first.IndexOf('(')
    if ($par -ge 0) { $first = $first.Substring(0, $par) }
    if ($first -ceq 'new') { return $null }
    # Drop a trailing brace and reject a statement. The name is the last word before the parenthesis.
    $code = $Text
    $braceAt = $code.IndexOf('{')
    if ($braceAt -ge 0) { $code = $code.Substring(0, $braceAt) }
    $code = $code.TrimEnd()
    if ($code.EndsWith(';')) { return $null }
    $parenAt = $code.IndexOf('(')
    $before = $code.Substring(0, $parenAt).TrimEnd()
    $name = $before
    $spaceAt = $before.LastIndexOf(' ')
    if ($spaceAt -ge 0) { $name = $before.Substring($spaceAt + 1) }
    $dotAt = $name.LastIndexOf('.')
    if ($dotAt -ge 0) { $name = $name.Substring($dotAt + 1) }
    foreach ($word in @('if','for','while','switch','catch','else','try','return','new','do','synchronized','throw')) {
        if ($word -ceq $name) { return $null }
    }
    if (-not [regex]::IsMatch($name, '^[A-Za-z_][A-Za-z0-9_]*$')) { return $null }
    # Accept the name when this line closes the parenthesis and the suffix is empty, a brace, or throws.
    $rest = $code.Substring($parenAt + 1)
    $depth = 1
    $closeAt = -1
    for ($i = 0; $i -lt $rest.Length; $i++) {
        $ch = $rest[$i]
        if ($ch -eq '(') { $depth++ }
        elseif ($ch -eq ')') {
            $depth--
            if ($depth -eq 0) {
                $closeAt = $i
                break
            }
        }
    }
    if ($closeAt -ge 0) {
        $after = $rest.Substring(0, $closeAt).Trim()
        if ($name -ceq 'Copyright' -and $after -ceq 'C') { return $null }
        $after = $rest.Substring($closeAt + 1).TrimStart()
        $throwsWord = $false
        if ($after.Equals('throws')) { $throwsWord = $true }
        elseif ($after.StartsWith('throws') -and $after.Length -gt 6) {
            if ($after[6] -notmatch '[A-Za-z0-9_]') { $throwsWord = $true }
        }
        if ($after.Length -ne 0 -and -not $after.StartsWith('{') -and -not $throwsWord) { return $null }
    }
    return $name
}

# Take a bash function name from one source line.
# Input is Text. Output is the name, or null when the line is not a
# function header. It has no side effects.
# Local match is the regular-expression match. It accepts function name or name().
function Get-BashName {
    param([string]$Text)
    $match = [regex]::Match($Text, '^function\s+([A-Za-z_][A-Za-z0-9_]*)')
    if ($match.Success) { return $match.Groups[1].Value }
    $match = [regex]::Match($Text, '^([A-Za-z_][A-Za-z0-9_]*)\s*\(\)')
    if ($match.Success) { return $match.Groups[1].Value }
    return $null
}

# Take a PowerShell function name from one source line.
# Input is Text. Output is the name, or null when the line does not start
# with function. It has no side effects.
# Local match is the regular-expression match. The name may contain a hyphen.
function Get-PowerShellName {
    param([string]$Text)
    $match = [regex]::Match($Text, '^function\s+([A-Za-z_][A-Za-z0-9_-]*)')
    if ($match.Success) { return $match.Groups[1].Value }
    return $null
}

# Take a routine name for one language.
# Input is Lang and Line. Output is the name, or null when the line is not
# a routine. It has no side effects.
# Local text is the trimmed line. java, bash, and powershell each use their
# own name function. Any other language returns null.
function Get-RoutineName {
    param([string]$Lang, [string]$Line)
    $text = $Line.Trim()
    if ($Lang -eq 'java') { return Get-JavaName $text }
    if ($Lang -eq 'bash') { return Get-BashName $text }
    if ($Lang -eq 'powershell') { return Get-PowerShellName $text }
    return $null
}

# Find the closing brace of a routine, or report that it has none.
# Input is Lines, the source lines; Start as a zero-based index; and Lang, the language of those lines. Output is a table
# with End, the one-based end line, and Braced, true when a brace was seen.
# End is 0 and Braced is false when no brace was seen. It has no side effects.
# Locals are depth, the brace depth; seen, true when a brace was opened;
# inBlock, true inside a block comment; inStr, true inside a string; esc,
# true after a backslash; quote, the string quote character; i, the line
# index; s, one source line; p, the character index; ch, one character;
# and next, the following character.
# It walks the source, skipping strings and comments, and returns when the
# depth that was opened returns to zero.
function Get-BraceSpan {
    param([string[]]$Lines, [int]$Start, [string]$Lang)
    $depth = 0
    $seen = $false
    $inBlock = $false
    $inStr = $false
    $esc = $false
    $quote = [char]0
    for ($i = $Start; $i -lt $Lines.Length; $i++) {
        $s = $Lines[$i]
        if ($null -eq $s) { $s = '' }
        $p = 0
        while ($p -lt $s.Length) {
            $ch = $s[$p]
            # Skip a character inside a string or a comment. A line comment ends the line.
            if ($esc) {
                $esc = $false
                $p++
                continue
            }
            if ($inStr) {
                if ($ch -eq [char]92) { $esc = $true }
                elseif ($ch -eq $quote) { $inStr = $false }
                $p++
                continue
            }
            if ($inBlock) {
                if ($ch -eq '*' -and ($p + 1) -lt $s.Length -and $s[$p + 1] -eq '/') {
                    $inBlock = $false
                    $p += 2
                    continue
                }
                $p++
                continue
            }
            if ($Lang -eq 'java') {
                if ($ch -eq '/' -and ($p + 1) -lt $s.Length) {
                    $next = $s[$p + 1]
                    if ($next -eq '/') { break }
                    if ($next -eq '*') {
                        $inBlock = $true
                        $p += 2
                        continue
                    }
                }
            } elseif ($ch -eq '#') {
                break
            }
            if ($ch -eq '"' -or $ch -eq "'") {
                $inStr = $true
                $quote = $ch
                $p++
                continue
            }
            # Count braces. The routine ends when a brace that was opened returns the depth to zero.
            if ($ch -eq '{') {
                $depth++
                $seen = $true
            } elseif ($ch -eq '}') {
                if ($depth -gt 0) { $depth-- }
                if ($seen -and $depth -eq 0) {
                    return @{ End = ($i + 1); Braced = $true }
                }
            }
            $p++
        }
    }
    if ($seen) { return @{ End = $Lines.Length; Braced = $true } }
    return @{ End = 0; Braced = $false }
}

# Report whether an added or deleted line falls in a line range of this file.
# Input is File, Start, and End. Output is true when a line falls in the
# range, otherwise false. It has no side effects.
# Locals are hunk, one file hunk; added, one added line; and deleted, one
# deleted line. It checks added lines, then deleted lines.
function Test-RangeHit {
    param($File, [int]$Start, [int]$End)
    foreach ($hunk in $File.Hunks) {
        foreach ($added in $hunk.Added) {
            if ($added.Line -ge $Start -and $added.Line -le $End) { return $true }
        }
        foreach ($deleted in $hunk.Deleted) {
            if ($deleted.Line -ge $Start -and $deleted.Line -le $End) { return $true }
        }
    }
    return $false
}

# Print one routine or hunk block.
# Input is Path, Line, Kind, Name, and Body. Output is the file, line,
# kind, and name lines, the body, and a --- line, on stdout. It has no side
# effects.
# Local row is one body line. A null body prints no body lines.
function Write-Block {
    param([string]$Path, [int]$Line, [string]$Kind, [string]$Name, [string[]]$Body)
    [Console]::Out.WriteLine("file: $Path")
    [Console]::Out.WriteLine("line: $Line")
    [Console]::Out.WriteLine("kind: $Kind")
    [Console]::Out.WriteLine("name: $Name")
    if ($null -ne $Body) {
        foreach ($row in $Body) {
            [Console]::Out.WriteLine($row)
        }
    }
    [Console]::Out.WriteLine('---')
}

# Collect added lines that fall outside the routines already kept.
# Input is File, Emitted, the kept ranges, and HunkOut, the list that
# receives the outside hunks. Output is none. It appends to HunkOut. It has
# no other side effects.
# Locals are hunk, one file hunk; rows, the outside added lines; first,
# the first outside line number; added, one added line; covered, true
# when that line is inside a kept routine; and item, one kept range. A
# hunk with no outside lines is skipped.
function Add-Outside {
    param($File, $Emitted, $HunkOut)
    foreach ($hunk in $File.Hunks) {
        $rows = New-Object System.Collections.Generic.List[string]
        $first = 0
        foreach ($added in $hunk.Added) {
            $covered = $false
            foreach ($item in $Emitted) {
                if ($item.Braced) {
                    if ($added.Line -ge $item.Start -and $added.Line -le $item.End) { $covered = $true }
                } elseif ($added.Line -ge $item.Start -and $added.Line -lt $item.Next) {
                    $covered = $true
                }
            }
            if (-not $covered) {
                if ($rows.Count -eq 0) { $first = $added.Line }
                $rows.Add($added.Text)
            }
        }
        if ($rows.Count -gt 0) {
            $HunkOut.Add(@{ Line = $first; Body = $rows.ToArray() })
        }
    }
}

# Report whether a path is rooted or contains a parent segment.
# Input is Path. Output is true when it leaves the working directory,
# otherwise false. It has no side effects.
# Local seg is one path segment. A rooted path or a .. segment leaves.
function Test-LeavesWork {
    param([string]$Path)
    if ([IO.Path]::IsPathRooted($Path)) { return $true }
    foreach ($seg in ($Path -split '[\\/]')) {
        if ($seg -eq '..') { return $true }
    }
    return $false
}

# Print the routines a diff touches, and the added lines that fall outside them.
# Input is File and Lang. It reads the source file. Output is the blocks on
# stdout through Write-Block. A path that leaves the working directory or
# an unreadable file calls Fail-Run, which exits 8. It has no other side
# effects.
# Locals are lines, the source lines; spans, the recorded routines; i, a
# line or span index; lineNo, the one-based line; inside, true when that
# line is inside an earlier braced routine; span, one routine span; name,
# the routine name; kindWord, function or method; emitted, the kept
# ranges; routines, the kept routine blocks; rows, one routine body; j, a
# body line index; hunk, one file hunk; added, one added line; end, the
# unbraced range end; hunkOut, the outside hunks; ri, the routine print
# index; hi, the hunk print index; and useHunk, true when the next block
# is a hunk.
# It records each routine, keeps those the diff hits, collects added lines
# outside them, and prints both in line order.
function Write-Parsed {
    param($File, [string]$Lang)
    if (Test-LeavesWork $File.Path) {
        Fail-Run "path leaves the working directory: $($File.Path)"
    }
    if (-not (Test-Path -LiteralPath $File.Path -PathType Leaf)) {
        Fail-Run "cannot read $($File.Path)"
    }
    $lines = @(Read-TextLines $File.Path)
    $spans = New-Object System.Collections.Generic.List[object]
    # Record each routine that is not inside an earlier braced routine.
    for ($i = 0; $i -lt $lines.Length; $i++) {
        $lineNo = $i + 1
        $inside = $false
        foreach ($span in $spans) {
            if ($span.Braced -and $lineNo -gt $span.Start -and $lineNo -le $span.End) { $inside = $true }
        }
        if ($inside) { continue }
        $name = Get-RoutineName $Lang $lines[$i]
        if ([string]::IsNullOrEmpty($name)) { continue }
        $span = Get-BraceSpan $lines $i $Lang
        $spans.Add([pscustomobject]@{
            Start = $lineNo
            End = [int]$span.End
            Braced = [bool]$span.Braced
            Name = $name
        })
    }
    # The next routine starts at the following span, or one past the last line.
    for ($i = 0; $i -lt $spans.Count; $i++) {
        if (($i + 1) -lt $spans.Count) {
            $spans[$i] | Add-Member -NotePropertyName Next -NotePropertyValue $spans[$i + 1].Start
        } else {
            $spans[$i] | Add-Member -NotePropertyName Next -NotePropertyValue ($lines.Length + 1)
        }
    }
    $kindWord = 'function'
    if ($Lang -eq 'java') { $kindWord = 'method' }
    $emitted = New-Object System.Collections.Generic.List[object]
    $routines = New-Object System.Collections.Generic.List[object]
    # Keep a braced routine whose range the diff hits. For an unbraced routine, keep the added lines, or the declaration line when the range is hit only by a deletion.
    foreach ($span in $spans) {
        $rows = New-Object System.Collections.Generic.List[string]
        if ($span.Braced) {
            if (Test-RangeHit $File $span.Start $span.End) {
                for ($j = $span.Start; $j -le $span.End; $j++) {
                    $rows.Add($lines[$j - 1])
                }
                $routines.Add(@{ Line = $span.Start; Kind = $kindWord; Name = $span.Name; Body = $rows.ToArray() })
                $emitted.Add([pscustomobject]@{ Start = $span.Start; End = $span.End; Braced = $true; Next = $span.Next })
            }
        } else {
            foreach ($hunk in $File.Hunks) {
                foreach ($added in $hunk.Added) {
                    if ($added.Line -ge $span.Start -and $added.Line -lt $span.Next) {
                        $rows.Add($added.Text)
                    }
                }
            }
            if ($rows.Count -eq 0) {
                $end = $span.Next - 1
                if ($end -lt $span.Start) { $end = $span.Start }
                if (Test-RangeHit $File $span.Start $end) {
                    $rows.Add($lines[$span.Start - 1])
                }
            }
            if ($rows.Count -gt 0) {
                $routines.Add(@{ Line = $span.Start; Kind = $kindWord; Name = $span.Name; Body = $rows.ToArray() })
                $emitted.Add([pscustomobject]@{ Start = $span.Start; End = 0; Braced = $false; Next = $span.Next })
            }
        }
    }
    $hunkOut = New-Object System.Collections.Generic.List[object]
    # Collect added lines that fall outside the routines already kept.
    Add-Outside $File $emitted $hunkOut
    $ri = 0
    $hi = 0
    # Print routines and outside hunks in line order.
    while ($ri -lt $routines.Count -or $hi -lt $hunkOut.Count) {
        $useHunk = $false
        if ($ri -ge $routines.Count) {
            $useHunk = $true
        } elseif ($hi -lt $hunkOut.Count -and $hunkOut[$hi].Line -lt $routines[$ri].Line) {
            $useHunk = $true
        }
        if ($useHunk) {
            Write-Block $File.Path $hunkOut[$hi].Line 'hunk' '' $hunkOut[$hi].Body
            $hi++
        } else {
            Write-Block $File.Path $routines[$ri].Line $routines[$ri].Kind $routines[$ri].Name $routines[$ri].Body
            $ri++
        }
    }
}

# Print each hunk's added lines for a file that is not parsed as routines.
# Input is File. Output is one hunk block per hunk that added lines, on
# stdout. A path that leaves the working directory calls Fail-Run, which
# exits 8. It has no other side effects.
# Locals are hunk, one file hunk; rows, that hunk's added lines; and
# added, one added line.
# It rejects a leaving path, then walks the file's hunks, collects the added
# lines, and prints each hunk.
function Write-Hunks {
    param($File)
    if (Test-LeavesWork $File.Path) {
        Fail-Run "path leaves the working directory: $($File.Path)"
    }
    # For each hunk, write its added lines and print the hunk. A hunk with no added lines is skipped.
    foreach ($hunk in $File.Hunks) {
        if ($hunk.Added.Count -eq 0) { continue }
        $rows = New-Object System.Collections.Generic.List[string]
        foreach ($added in $hunk.Added) { $rows.Add($added.Text) }
        Write-Block $File.Path $hunk.Added[0].Line 'hunk' '' $rows.ToArray()
    }
}

# True after tron until troff. diffFile is the path of the unified diff.
$script:Trace = $false
$diffFile = ''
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
    if ($arg.Equals('--diff-file', [StringComparison]::OrdinalIgnoreCase)) {
        if ((($i + 1) -ge $argList.Count) -or ([string]$argList[$i + 1]).Length -eq 0) {
            Fail-Run 'unusable arguments: --diff-file needs a value'
        }
        if ($diffFile.Length -gt 0) { Fail-Run 'unusable arguments: --diff-file' }
        $diffFile = [string]$argList[$i + 1]
        $i += 2
        continue
    }
    Fail-Run "unusable arguments: $arg"
}

if ($diffFile.Length -eq 0) { Fail-Run '--diff-file is required' }
if (-not (Test-Path -LiteralPath $diffFile -PathType Leaf)) {
    Fail-Run 'diff file cannot be read'
}

# The diff lines. files holds each changed file that is not dropped.
$diffLines = @(Read-TextLines $diffFile)
$files = New-Object System.Collections.Generic.List[object]
# current is the kept file being read. hunk is its current hunk. inHunk is true inside a hunk.
# newLine is the next new-file line number. dropped is true while the current section is left out.
# state is BetweenFiles, AfterDiff, AfterOld, InFile, or InHunk.
$current = $null
$hunk = $null
$inHunk = $false
$dropped = $false
$state = 'BetweenFiles'
$newLine = 0
# raw is one diff line.
foreach ($raw in $diffLines) {
    $line = [string]$raw
    # A new file header clears the file and waits for the --- line.
    if ($line.StartsWith('diff --git ')) {
        $current = $null
        $hunk = $null
        $inHunk = $false
        $dropped = $false
        $state = 'AfterDiff'
        continue
    }
    # After diff --git, ignore index and mode lines until the --- line.
    if ($state -ceq 'AfterDiff') {
        if ($line.StartsWith('--- ')) { $state = 'AfterOld' }
        continue
    }
    # A +++ line after --- names the new file. Later +++ lines are content.
    if ($state -ceq 'AfterOld' -and $line.StartsWith('+++ ')) {
        $path = $line.Substring(4)
        $tab = $path.IndexOf("`t")
        if ($tab -ge 0) { $path = $path.Substring(0, $tab) }
        $state = 'InFile'
        $inHunk = $false
        $hunk = $null
        if ($path -ceq '/dev/null') {
            $current = $null
            $dropped = $true
            continue
        }
        if ($path.StartsWith('b/')) { $path = $path.Substring(2) }
        if (Test-DropPath $path) {
            $current = $null
            $dropped = $true
            continue
        }
        $dropped = $false
        $current = [pscustomobject]@{
            Path = $path
            Hunks = (New-Object System.Collections.Generic.List[object])
        }
        $files.Add($current)
        Trace-Run $path
        continue
    }
    if ($state -cne 'InFile' -and $state -cne 'InHunk') { continue }
    # Record the new-file start and count, and start numbering added lines at that start.
    if ($line.StartsWith('@@ ')) {
        if ($dropped -or $null -eq $current) {
            $hunk = $null
            $inHunk = $true
            $state = 'InHunk'
            continue
        }
        $hdr = $line.Substring(3)
        $end = $hdr.IndexOf(' @@')
        if ($end -ge 0) { $hdr = $hdr.Substring(0, $end) }
        $plusAt = $hdr.LastIndexOf('+')
        if ($plusAt -lt 0) { continue }
        $plus = $hdr.Substring($plusAt + 1)
        $comma = $plus.IndexOf(',')
        if ($comma -lt 0) {
            $start = $plus
            $count = '1'
        } else {
            $start = $plus.Substring(0, $comma)
            $count = $plus.Substring($comma + 1)
        }
        if ($start -notmatch '^[0-9]+$' -or $count -notmatch '^[0-9]+$') {
            $inHunk = $false
            $hunk = $null
            $state = 'InFile'
            continue
        }
        $hunk = [pscustomobject]@{
            Start = [int]$start
            Count = [int]$count
            Added = (New-Object System.Collections.Generic.List[object])
            Deleted = (New-Object System.Collections.Generic.List[object])
        }
        $current.Hunks.Add($hunk)
        $newLine = [int]$start
        $inHunk = $true
        $state = 'InHunk'
        continue
    }
    # An added line is stored and advances the new-file line. A deleted line is stored and does not.
    if ($dropped) { continue }
    if ($line.StartsWith('+')) {
        if (-not $inHunk -or $null -eq $hunk) { continue }
        $hunk.Added.Add([pscustomobject]@{ Line = $newLine; Text = $line.Substring(1) })
        $newLine++
        continue
    }
    if ($line.StartsWith('-')) {
        if (-not $inHunk -or $null -eq $hunk) { continue }
        $hunk.Deleted.Add([pscustomobject]@{ Line = $newLine; Text = $line.Substring(1) })
        continue
    }
    if ($line.StartsWith('\') -or $line.Length -eq 0) { continue }
    if ($inHunk) { $newLine++ }
}

foreach ($file in $files) {
    $kind = Get-FileKind $file.Path
    if ($kind -eq 'hunk') {
        Write-Hunks $file
    } else {
        Write-Parsed $file $kind
    }
}

exit 0
