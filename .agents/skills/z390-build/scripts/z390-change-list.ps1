# List created and edited paths in this clone.
# Input is none, or --body-file PATH. tron and troff turn tracing on and off.
# Switches are case-insensitive. With no --body-file, the script reads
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

# ErrorActionPreference stops the script on an error.
$ErrorActionPreference = 'Stop'

# Report an error and stop.
# Input is Message. Output is z390-change-list: and that text on stderr,
# and exit 8. It has no side effects.
# It writes the line and exits.
function Fail-Run {
    param([string]$Message)
    [Console]::Error.WriteLine("z390-change-list: $Message")
    exit 8
}

# Write a trace line when tracing is on.
# Input is Message, the trace text. Output is z390-change-list: trace and
# that text on stderr when $script:Trace is true, and nothing when it is
# false. It reads $script:Trace. It has no other side effects.
# It tests the flag and writes the line.
function Trace-Run {
    param([string]$Message)
    if ($script:Trace) {
        [Console]::Error.WriteLine("z390-change-list: trace $Message")
    }
}

# Read git status --porcelain -z -uall as bytes.
# Input is Repo. Output is the stdout bytes. A git start failure or a
# non-zero git exit writes z390-change-list: and exits 8. It reads git.
# It has no other side effects.
# It starts git in Repo, copies stdout and stderr as bytes, and returns
# the stdout bytes.
function Read-GitStatus {
    param([string]$Repo)
    # psi is the git process start info.
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'git'
    $psi.Arguments = 'status --porcelain -z -uall'
    $psi.WorkingDirectory = $Repo
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    # proc is the git process.
    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi
    try {
        try {
            [void]$proc.Start()
        }
        catch {
            Fail-Run "git status --porcelain -z -uall failed: $($_.Exception.Message)"
        }
        # stdout and stderr are the captured git streams.
        $stdout = New-Object System.IO.MemoryStream
        $stderr = New-Object System.IO.MemoryStream
        try {
            # outTask and errTask copy the streams before git is waited on.
            $outTask = $proc.StandardOutput.BaseStream.CopyToAsync($stdout)
            $errTask = $proc.StandardError.BaseStream.CopyToAsync($stderr)
            $proc.WaitForExit()
            $outTask.Wait()
            $errTask.Wait()
            # errText is git stderr on one line. outBytes is git stdout.
            $errText = [System.Text.Encoding]::UTF8.GetString($stderr.ToArray()).Trim()
            $outBytes = $stdout.ToArray()
        }
        finally {
            $stdout.Dispose()
            $stderr.Dispose()
        }
        if ($proc.ExitCode -ne 0) {
            Fail-Run "git status --porcelain -z -uall failed ($($proc.ExitCode)): $errText"
        }
        return ,$outBytes
    }
    finally {
        $proc.Dispose()
    }
}

# Split NUL-separated status bytes into records.
# Input is Data. Output is the records, each without its NUL. It has no
# side effects.
# It walks Data and keeps each byte run that ends at a NUL or at the end.
function Split-StatusRecords {
    param([byte[]]$Data)
    # records is the list of status records.
    $records = New-Object System.Collections.Generic.List[byte[]]
    if ($null -eq $Data -or $Data.Length -eq 0) { return ,$records }
    # start is the first byte of the current record. i walks Data.
    $start = 0
    for ($i = 0; $i -le $Data.Length; $i++) {
        if (($i -eq $Data.Length) -or ($Data[$i] -eq 0)) {
            # len is the current record length.
            $len = $i - $start
            if ($len -gt 0) {
                # rec is one status record.
                $rec = New-Object byte[] $len
                [Array]::Copy($Data, $start, $rec, 0, $len)
                $records.Add($rec)
            }
            $start = $i + 1
        }
    }
    return ,$records
}

# True after tron until troff. bodyArg is the path given by --body-file.
$script:Trace = $false
$bodyArg = $null
# Read the switches into Trace and bodyArg.
# argList is the script arguments. i is the index into that list.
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
    if ($arg.Equals('--body-file', [StringComparison]::OrdinalIgnoreCase)) {
        if ((($i + 1) -ge $argList.Count) -or ([string]$argList[$i + 1]).Length -eq 0) {
            Fail-Run '--body-file needs a value'
        }
        if ($null -ne $bodyArg) { Fail-Run 'bad argument: --body-file' }
        $bodyArg = [string]$argList[$i + 1]
        $i += 2
        continue
    }
    Fail-Run "bad argument: $arg"
}

# Directory of this script, then the clone root four levels above it.
$scriptDir = Split-Path -Parent $PSCommandPath
$cloneRoot = (Resolve-Path (Join-Path $scriptDir '..\..\..\..')).Path
Trace-Run $cloneRoot

# Read live git status, or the --body-file bytes.
# live is true when status comes from git rather than --body-file.
$live = $null -eq $bodyArg
# statusBytes is the NUL-separated status.
$statusBytes = $null
if ($live) {
    $statusBytes = Read-GitStatus -Repo $cloneRoot
} else {
    # target is the --body-file path. A relative path is joined to the clone.
    $target = $bodyArg
    if (-not [IO.Path]::IsPathRooted($target)) {
        $target = Join-Path $cloneRoot ($bodyArg -replace '/', '\')
    }
    if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
        Fail-Run "${bodyArg}: cannot be read"
    }
    # Read the --body-file bytes.
    # Input is target, the --body-file path, and bodyArg, the argument text
    # used in a failure message. Output is statusBytes, the file bytes. An
    # unreadable file writes z390-change-list: and exits 8. It reads target.
    # It has no other side effects.
    # It reads all bytes of target, and Fail-Run when that read fails.
    try {
        $statusBytes = [IO.File]::ReadAllBytes($target)
    }
    catch {
        Fail-Run "${bodyArg}: cannot be read"
    }
}

# Keep each created or edited path from the status records.
# records is each NUL-separated status record. kept is each path written.
$records = Split-StatusRecords -Data $statusBytes
$kept = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
# r walks records. record is one status record.
$r = 0
while ($r -lt $records.Count) {
    # record is the current status record.
    $record = $records[$r]
    $r++
    if ($record.Length -lt 4) { continue }
    # x and y are the two status letters.
    $x = [char]$record[0]
    $y = [char]$record[1]
    # pathBytes is the path after the two status letters and the space.
    $pathBytes = New-Object byte[] ($record.Length - 3)
    [Array]::Copy($record, 3, $pathBytes, 0, $pathBytes.Length)
    # path is that path, with backslashes turned into slashes.
    $path = ([System.Text.Encoding]::UTF8.GetString($pathBytes)) -replace '\\', '/'
    if (($x -eq 'R') -or ($x -eq 'C') -or ($y -eq 'R') -or ($y -eq 'C')) {
        if ($r -lt $records.Count) { $r++ }
    }
    if (($x -eq 'D') -or ($y -eq 'D')) { continue }
    if ([string]::IsNullOrEmpty($path)) { continue }
    if ($live) {
        # full is the working-tree path used to test that the file still exists.
        $full = Join-Path $cloneRoot ($path -replace '/', '\')
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
    }
    [void]$kept.Add($path)
}

# Print the kept paths in sorted order.
# paths is the kept paths in ordinal sorted order.
$paths = @($kept)
[Array]::Sort($paths, [StringComparer]::Ordinal)
# path is one kept path.
foreach ($path in $paths) {
    [Console]::Out.WriteLine($path)
}
exit 0
