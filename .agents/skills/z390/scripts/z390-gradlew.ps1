# Start the groovy suite with a local unpacked Gradle distribution.
# Input is an optional --tests PATTERN. tron and troff turn tracing on and
# off. Switches and --tests are case-insensitive. With no --tests, the full
# groovy suite runs. Output is Gradle's text, exit 0 when the suite
# succeeds, and exit 8 when the suite fails. A wrapper error writes
# z390-gradlew: and the detail on stderr and exits 8. When the unpacked
# distribution is absent from the chosen Gradle user home, the script does
# not download.
# It reads z390test/gradle/wrapper/gradle-wrapper.properties and the chosen
# Gradle user home. It sets GRADLE_USER_HOME for the child Gradle run. It
# changes to z390test and restores the caller's directory on exit.
# It checks the arguments, reads the distribution name, chooses the Gradle
# user home, locates the unpacked gradle.bat, and starts that Gradle with
# test.

# ErrorActionPreference stops the script on an error.
$ErrorActionPreference = 'Stop'

# SavedCwd is the caller's directory, restored on every exit.
$script:SavedCwd = (Get-Location).Path

# Restore the caller's working directory.
# Input is none. Output is none. It sets the current directory to
# $script:SavedCwd. It has no other side effects.
# It changes back to the saved directory.
function Restore-Cwd {
    Set-Location -LiteralPath $script:SavedCwd
}

# Report an error and stop.
# Input is Message. Output is z390-gradlew: and that text on stderr, and
# exit 8. It restores the caller's directory. It has no other side effects.
# It restores the directory, writes the line, and exits.
function Fail-Run {
    param([string]$Message)
    Restore-Cwd
    [Console]::Error.WriteLine("z390-gradlew: $Message")
    exit 8
}

# Report an unexpected failure and stop.
# Input is the PowerShell error record in $_. Output is z390-gradlew:
# unexpected failure, the line number, and the exception message on
# stderr, and exit 8. It restores the caller's directory. It reads
# $_.InvocationInfo and $_.Exception.Message. It has no other side effects.
# lineNo is the line where the unexpected failure was raised.
# It restores the directory, writes the line, and exits.
trap {
    Restore-Cwd
    # lineNo is the line where the unexpected failure was raised.
    $lineNo = $_.InvocationInfo.ScriptLineNumber
    [Console]::Error.WriteLine("z390-gradlew: unexpected failure at line $lineNo $($_.Exception.Message)")
    exit 8
}

# True after tron until troff. testsPattern is the --tests value.
# testsSet is true after --tests. argList is the script arguments.
$script:Trace = $false
$testsPattern = $null
$testsSet = $false
$argList = @($args)
# i is the index into argList.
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
    if ($arg.Equals('--tests', [StringComparison]::OrdinalIgnoreCase)) {
        if ((($i + 1) -ge $argList.Count) -or ([string]$argList[$i + 1]).Length -eq 0) {
            Fail-Run '--tests needs a value'
        }
        if ($testsSet) { Fail-Run 'bad argument: --tests' }
        $testsPattern = [string]$argList[$i + 1]
        $testsSet = $true
        $i += 2
        continue
    }
    Fail-Run "bad argument: $arg"
}

# Write a trace line when tracing is on.
# Input is Message, the trace text. Output is z390-gradlew: trace and that
# text on stderr when $script:Trace is true, and nothing when it is false.
# It reads $script:Trace. It has no other side effects.
# It tests the flag and writes the line.
function Trace-Run {
    param([string]$Message)
    if ($script:Trace) {
        [Console]::Error.WriteLine("z390-gradlew: trace $Message")
    }
}

# Read one property from gradle-wrapper.properties.
# Input is Path, the properties file, and Name, the property name. Output
# is the unescaped value, or $null when the name is absent. A read failure
# writes z390-gradlew: and exits 8. It reads Path. It has no other side
# effects.
# Locals are lines, the file lines; line, one properties line; eq, the
# index of '='; key, the name before '='; and value, the text after '='.
# It reads the file and returns the matching value.
function Read-WrapperProperty {
    param([string]$Path, [string]$Name)
    try {
        $lines = [IO.File]::ReadAllLines($Path)
    } catch {
        Fail-Run "${Path}: cannot be read"
    }
    foreach ($line in $lines) {
        if ($line.Length -eq 0) { continue }
        if ($line.StartsWith('#') -or $line.StartsWith('!')) { continue }
        $eq = $line.IndexOf('=')
        if ($eq -lt 1) { continue }
        $key = $line.Substring(0, $eq).Trim()
        if (-not $key.Equals($Name, [StringComparison]::Ordinal)) { continue }
        $value = $line.Substring($eq + 1).Trim()
        $value = $value.Replace('\:', ':').Replace('\\', '\')
        return $value
    }
    return $null
}

# Find the unpacked gradle.bat for one Gradle user home.
# Input is GradleHome, the Gradle user home; DistName, the distribution
# directory name; and UnpackedName, the unpacked Gradle directory name.
# Output is the gradle.bat path, or $null when that start script is
# absent. When more than one hash directory holds the start script, the
# first path in name order is used. It reads GradleHome. It has no other
# side effects.
# Locals are base, the distribution directory; hash, one hash directory;
# candidate, one gradle.bat path; and found, the chosen path.
# It walks the hash directories and returns the first matching start script.
function Find-GradleBat {
    param([string]$GradleHome, [string]$DistName, [string]$UnpackedName)
    $base = Join-Path $GradleHome (Join-Path 'wrapper' (Join-Path 'dists' $DistName))
    if (-not (Test-Path -LiteralPath $base -PathType Container)) { return $null }
    $found = $null
    foreach ($hash in @(Get-ChildItem -LiteralPath $base -Directory | Sort-Object Name)) {
        $candidate = Join-Path $hash.FullName (Join-Path $UnpackedName (Join-Path 'bin' 'gradle.bat'))
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            $found = $candidate
            break
        }
    }
    return $found
}

# Directory of this script, then the clone root four levels above it.
$scriptDir = Split-Path -Parent $PSCommandPath
$cloneRoot = (Resolve-Path (Join-Path $scriptDir '..\..\..\..')).Path
Trace-Run $cloneRoot

# propsPath is the wrapper properties file. testDir is z390test.
$propsPath = Join-Path $cloneRoot 'z390test\gradle\wrapper\gradle-wrapper.properties'
$testDir = Join-Path $cloneRoot 'z390test'
if (-not (Test-Path -LiteralPath $propsPath -PathType Leaf)) {
    Fail-Run 'z390test/gradle/wrapper/gradle-wrapper.properties cannot be read'
}
if (-not (Test-Path -LiteralPath $testDir -PathType Container)) {
    Fail-Run 'z390test is missing'
}

# distUrl is the wrapper distribution URL. distZip is its file name.
# distName is that file name without .zip. unpackedName is the unpacked
# Gradle directory for that version.
$distUrl = Read-WrapperProperty -Path $propsPath -Name 'distributionUrl'
if ([string]::IsNullOrEmpty($distUrl)) {
    Fail-Run 'distributionUrl is absent'
}
$distZip = [IO.Path]::GetFileName(($distUrl -replace '/', '\'))
if (-not $distZip.EndsWith('.zip', [StringComparison]::OrdinalIgnoreCase)) {
    Fail-Run 'distributionUrl does not name a zip'
}
$distName = $distZip.Substring(0, $distZip.Length - 4)
$unpackedName = $distName
if ($distName.EndsWith('-bin', [StringComparison]::OrdinalIgnoreCase)) {
    $unpackedName = $distName.Substring(0, $distName.Length - 4)
} elseif ($distName.EndsWith('-all', [StringComparison]::OrdinalIgnoreCase)) {
    $unpackedName = $distName.Substring(0, $distName.Length - 4)
}
Trace-Run $distName

# defaultHome is USERPROFILE/.gradle. setHome is GRADLE_USER_HOME when set.
$defaultHome = $null
if (-not [string]::IsNullOrEmpty($env:USERPROFILE)) {
    $defaultHome = Join-Path $env:USERPROFILE '.gradle'
}
$setHome = $env:GRADLE_USER_HOME
# chosenHome is the Gradle user home used for this run. startScript is
# the unpacked gradle.bat in that home.
$chosenHome = $null
$startScript = $null
if (-not [string]::IsNullOrEmpty($setHome)) {
    $startScript = Find-GradleBat -GradleHome $setHome -DistName $distName -UnpackedName $unpackedName
    if ($null -ne $startScript) {
        $chosenHome = $setHome
    }
}
if ($null -eq $chosenHome) {
    if ([string]::IsNullOrEmpty($defaultHome)) {
        Fail-Run 'USERPROFILE is unset'
    }
    $startScript = Find-GradleBat -GradleHome $defaultHome -DistName $distName -UnpackedName $unpackedName
    if ($null -ne $startScript) {
        $chosenHome = $defaultHome
    }
}
if ($null -eq $chosenHome) {
    Fail-Run 'unpacked distribution is absent'
}
Trace-Run $chosenHome

# gradleArgs is test, plus --tests and the pattern when one was given.
$gradleArgs = @('test')
if ($testsSet) {
    $gradleArgs += '--tests'
    $gradleArgs += $testsPattern
}

# hadHome is true when the caller had GRADLE_USER_HOME. savedHome is that
# value. gradleExit is the unpacked Gradle exit code.
$hadHome = Test-Path Env:GRADLE_USER_HOME
$savedHome = $env:GRADLE_USER_HOME
$gradleExit = 8
# Start the unpacked Gradle, then restore the caller environment.
# Inputs are chosenHome, the Gradle user home chosen for this run;
# testDir, the z390test directory; startScript, the unpacked gradle.bat;
# gradleArgs, test plus optional --tests and the pattern; hadHome, true
# when the caller had GRADLE_USER_HOME; and savedHome, that caller value.
# Output is gradleExit, the unpacked Gradle exit. Side effects are setting
# GRADLE_USER_HOME, changing to z390test, starting the unpacked Gradle,
# restoring or removing GRADLE_USER_HOME, and restoring the caller
# directory.
# It sets the chosen home, changes to z390test, starts Gradle, records
# the exit, then restores the home and the caller directory.
try {
    $env:GRADLE_USER_HOME = $chosenHome
    Set-Location -LiteralPath $testDir
    & $startScript @gradleArgs
    $gradleExit = $LASTEXITCODE
} finally {
    if ($hadHome) {
        $env:GRADLE_USER_HOME = $savedHome
    } else {
        Remove-Item Env:GRADLE_USER_HOME -ErrorAction SilentlyContinue
    }
    Restore-Cwd
}

if ($gradleExit -eq 0) { exit 0 }
exit 8
