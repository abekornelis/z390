@if /I "%1" == "tron" (echo on) else (echo off)
rem RUNCHECKTEXTFILES: run the *Changed cases of bat\CheckTextFiles.PS1.
rem Input is optional tron or troff. Output is the checker report of each
rem case, and a case name on failure. A failed checker case also writes
rem the saved checker streams on stdout. Exit 0 when every case matches,
rem including a case whose expected checker exit is 1. An unexpected
rem checker exit, a failed git command, a missing required command, a
rem failed temporary directory, or a missing report line takes the error
rem path and exits 8.
rem It creates and removes a temporary git checkout, copies the checker
rem and .gitattributes into that checkout, and runs git there. It does
rem not change the real clone.
rem It builds a baseline checkout, then runs each *Changed case.
setlocal
rem z_TraceMode is tron, troff, or empty when tracing stays off.
if /I "%1" == "tron" (set z_TraceMode=tron
                      shift /1
              ) else (if /I "%1" == "troff" (set z_TraceMode=troff
                                             shift /1
                                     ) else (set z_TraceMode=)
                      )
rem z_NestLevel is the .BAT call nesting level, incremented on entry.
set /A z_NestLevel=%z_NestLevel%+1
rem ----- Lvl(%z_NestLevel%) Start %0 %1 %2 %3 %4 %5 %6 %7 %8 %9

pushd %~dps0..\..

rem work is the temporary checkout. cap holds the checker captures outside
rem that checkout. host is powershell.exe, or pwsh when powershell.exe is
rem absent. status is the last checker or git exit. z_ReturnCode is the
rem runner's return code.
set "work=%TEMP%\z390-checktext-%RANDOM%%RANDOM%"
set cap=%work%-cap
set host=
where powershell.exe >nul 2>&1 && set host=powershell.exe
if not defined host (
    where pwsh >nul 2>&1 && set host=pwsh
)
if not defined host (
    echo RUNCHECKTEXTFILES ERROR: powershell.exe and pwsh are missing
    set z_ReturnCode=8
    goto return
)

mkdir "%work%\bash" || goto error
mkdir "%work%\bat" || goto error
mkdir "%cap%" || goto error
copy /y .gitattributes "%work%\.gitattributes" >nul || goto error
copy /y bash\checktextfiles "%work%\bash\checktextfiles" >nul || goto error
copy /y bat\CheckTextFiles.PS1 "%work%\bat\CheckTextFiles.PS1" >nul || goto error

rem Build a committed baseline with one good text file.
> "%work%\keep.txt" echo keep
call :gitcmd init || goto error
call :gitcmd config user.email checktext@example.com || goto error
call :gitcmd config user.name checktext || goto error
call :gitcmd add -A || goto error
call :gitcmd commit -m baseline || goto error

rem Clean committed tree. *Changed checks nothing.
call :checker "*Changed" || goto error
if not "%status%"=="0" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext clean "Checked 0" present || goto error

rem One changed good text file.
> "%work%\keep.txt" echo changed
call :checker "*Changed" || goto error
if not "%status%"=="0" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext one "Checked 1" present || goto error

rem More than one changed good text file.
> "%work%\keep.txt" echo keep
> "%work%\two.txt" echo two
call :gitcmd add -A || goto error
call :gitcmd commit -m second || goto error
> "%work%\keep.txt" echo keep-changed
> "%work%\two.txt" echo two-changed
call :checker "*Changed" || goto error
if not "%status%"=="0" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext more "Checked 2" present || goto error

rem Unchanged tracked file with no final line ending.
> "%work%\keep.txt" echo keep
> "%work%\two.txt" echo two
<nul set /p "=noeol"> "%work%\noeol.txt"
call :gitcmd add -A || goto error
call :gitcmd commit -m noeol || goto error
call :checker "*Changed" || goto error
if not "%status%"=="0" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext unchanged noeol.txt absent || goto error
call :checker "*All" || goto error
if not "%status%"=="1" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext unchanged-all noeol.txt present || goto error

rem Changed file with no final line ending.
<nul set /p "=keep"> "%work%\keep.txt"
call :checker "*Changed" || goto error
if not "%status%"=="1" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext changed keep.txt present || goto error

rem Untracked file with no final line ending. Restore keep.txt to the
rem committed text first so *Changed names only the untracked file.
> "%work%\keep.txt" echo keep
<nul set /p "=fresh"> "%work%\fresh.txt"
call :checker "*Changed" || goto error
if not "%status%"=="1" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext untracked fresh.txt present || goto error

rem Deleted tracked path is not unreadable.
del /q "%work%\fresh.txt" || goto error
del /q "%work%\two.txt" || goto error
call :checker "*Changed" || goto error
if not "%status%"=="0" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext deleted Unreadable absent || goto error
call :needtext deleted two.txt absent || goto error

rem Renamed file with no final line ending. The source name is xxxkeep.txt,
rem whose unread porcelain slice is keep.txt. *Changed names the new path
rem and checks one file.
<nul set /p "=old"> "%work%\xxxkeep.txt"
call :gitcmd add xxxkeep.txt || goto error
call :gitcmd commit -m old || goto error
call :gitcmd mv xxxkeep.txt new.txt || goto error
call :checker "*Changed" || goto error
if not "%status%"=="1" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext renamed new.txt present || goto error
call :needtext renamed "Checked 1" present || goto error
call :needtext renamed Unreadable absent || goto error

rem Copied file with no final line ending. Git status must report a copy.
rem The source text is long enough for git copy detection. The source is
rem modified, left without a final line ending, and that change is staged
rem with the copy. *Changed names both source.txt and copied.txt.
call :gitcmd config status.renames copies || goto error
rem copy_text is the source text, long enough for git copy detection.
set copy_text=abcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyz
> "%work%\source.txt" echo %copy_text%
call :gitcmd add source.txt || goto error
call :gitcmd commit -m source || goto error
<nul set /p "=%copy_text%changed"> "%work%\source.txt"
<nul set /p "=%copy_text%changed"> "%work%\copied.txt"
call :gitcmd add source.txt copied.txt || goto error
rem GIT_DIR and GIT_WORK_TREE are cleared so git uses the temporary checkout.
set GIT_DIR=
set GIT_WORK_TREE=
git -C "%work%" status --porcelain > "%cap%\copy.status" || goto error
findstr /b /c:"C" "%cap%\copy.status" >nul
if errorlevel 1 (
    echo RUNCHECKTEXTFILES ERROR: copy git status did not report a copy
    set status=8
    goto error
)
call :checker "*Changed" || goto error
if not "%status%"=="1" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext copied copied.txt present || goto error
call :needtext copied source.txt present || goto error

rem Argument other than *All or *Changed.
call :checker NOPE || goto error
if not "%status%"=="8" (
    type "%cap%\checker.out"
    type "%cap%\checker.err"
    goto error
)
call :needtext bad "usage:" present || goto error

rem -- all checks passed without issue
set z_ReturnCode=0
goto return

rem Report a failed case, or a failed mkdir, copy, or del, and set the return code.
rem Input is status, the last checker or git exit, or ERRORLEVEL when
rem status is unset. Output is the error line. z_ReturnCode is 8. It sets
rem status when status is unset, and it sets z_ReturnCode. After the error
rem line, control continues into :return, which removes work and cap and
rem restores the caller directory. It has no other side effects.
rem It sets status when needed, sets z_ReturnCode to 8, writes the line,
rem and falls through to :return.
:error
if not defined status set status=%ERRORLEVEL%
set z_ReturnCode=8
echo %0 ERROR: Encountered RC %z_ReturnCode% - exiting
rem Remove the temporary trees and return to the caller.
rem Input is z_ReturnCode. Output is none. It removes work and cap and
rem restores the caller directory. It has no other side effects.
rem It deletes the temporary directories, pops the directory, and returns.
:return
if defined work if exist "%work%" rd /s /q "%work%"
if defined cap if exist "%cap%" rd /s /q "%cap%"
popd
rem ----- Lvl(%z_NestLevel%) End %0 %1 %2 %3 %4 %5 %6 %7 %8 %9
exit /b %z_ReturnCode%

rem Run git in the temporary checkout.
rem Input is the git arguments, the git command words. Output is git's
rem streams. status is the git exit, and a nonzero exit returns that
rem status. It sets status, GIT_DIR, and GIT_WORK_TREE. GIT_DIR and
rem GIT_WORK_TREE are cleared so git uses the temporary checkout.
rem Commands such as init, add, commit, and mv write that checkout.
rem It has no other side effects.
rem It clears those two variables, runs git -C work, stores the exit in
rem status, and returns that status.
:gitcmd
set GIT_DIR=
set GIT_WORK_TREE=
git -C "%work%" %*
set status=%ERRORLEVEL%
exit /b %status%

rem Run the copied checker.
rem Input is the checker argument in %1. Output is the checker streams in
rem checker.out and checker.err under cap. status is the checker exit.
rem It writes those two capture files and sets status. It starts
rem CheckTextFiles.PS1 with powershell or pwsh named by host. It returns 0.
rem It starts the checker, stores the exit in status, and returns 0.
:checker
%host% -NoProfile -File "%work%\bat\CheckTextFiles.PS1" %~1 > "%cap%\checker.out" 2> "%cap%\checker.err"
set status=%ERRORLEVEL%
exit /b 0

rem Require text in the combined checker report, or require that it is absent.
rem Input is the case name in %1, the text in %2, and the requirement in %3.
rem %3 is present when the text must appear, or absent when the text must
rem not appear. Output is none on a match. A mismatch writes the saved
rem checker streams on stdout, then writes RUNCHECKTEXTFILES, sets status
rem to 8, and returns 8.
rem It reads checker.out and checker.err under cap. It has no other side
rem effects.
rem It searches those captures, then applies the present or absent test.
:needtext
findstr /c:"%~2" "%cap%\checker.out" "%cap%\checker.err" >nul
rem need_hit is 0 when the text is present, and nonzero when it is absent.
set need_hit=%ERRORLEVEL%
rem present keeps the missing-text failure.
if /I "%~3"=="present" (
    if not "%need_hit%"=="0" (
        type "%cap%\checker.out"
        type "%cap%\checker.err"
        echo RUNCHECKTEXTFILES ERROR: %~1 missing %~2
        set status=8
        exit /b 8
    )
    exit /b 0
)
rem absent fails when the text is present.
if /I "%~3"=="absent" (
    if "%need_hit%"=="0" (
        type "%cap%\checker.out"
        type "%cap%\checker.err"
        echo RUNCHECKTEXTFILES ERROR: %~1 unexpected %~2
        set status=8
        exit /b 8
    )
)
exit /b 0
