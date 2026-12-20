---
name: z390-coding
description: >-
  Provides z390 coding standards for program code and scripts: over-engineering,
  terminology, maintenance logs, Java comments, routine comments, diagnostics,
  and the script-writing rules for tracing, argument case, working directory,
  script conversion, .BAT structure, and bash scripts. The z390 skill is the
  reference. Use when the user mentions a maintenance log, a comment, a
  diagnostic, over-engineering, comparing or converting z390 .BAT and bash
  scripts, or a change to program code or a script.
---

# z390 coding standards

The z390 skill is `.agents/skills/z390/SKILL.md` in the clone that contains this skill. That file is the reference. A personal copy is not the source. A copy in another checkout is not the source.

## Source conventions

### Over-engineering

A change does not add needless complexity.

Do not build for a transitional state that is theoretical and not expected to surface in practice. A case the change can reach is still handled. That includes the first, the last, none, and more than one where the change has a range, a count, or an absent case.

Do not give an error a separate path for each situation when one catch-all meets the request. A distinct error text that uses detail already available in the code is not a separate path. A remaining net around another handler is acceptable when it serves as that catch-all and it meets the restrictions in this section. Extra code that analyzes an error only to enrich the message is over-engineering. The Diagnostics section states that rule.

A function, routine, or method that is too small creates a maze instead of structure. Do not split logic that way.

Do not clone a function, routine, or method to vary its behaviour when extending the existing logic with a parameter produces the same effect.

Do not extend a function, routine, or method with so many parameters that the logic becomes convoluted and hard to fathom.

Those last two restrictions overlap. When it is doubtful which form is the clear one, ask the analyst. Do not choose.

### Terminology

Words whose spelling begins with the letters e, m, u, l, in that order, were set aside a few years ago. The words to use are execution and execution engine. `ez390` is the execution part of z390. Its spelling does not begin with those letters in that order. The replacement through the existing code and manuals has not been finished. A line a change does not touch that still uses a set-aside word stays until that line is edited.

### Maintenance logs

Java, macros, copy members, assembler, and COBOL record a change in a maintenance log. A change to an existing file marks each changed line with the issue number. A new file carries the issue number in its change log or header comment. The lines of a new file stay unmarked.

- **Java.** The Maintenance change log uses a line such as `* 2026-08-07 #807 Fix issues flagged by linter`. A changed line in an existing file carries `// #807`.
- **Macros, copy members, and assembler.** The change log uses a `.*` line such as `.* 05/31/24 #500 BRAS not supported when optable DOS is used`. A changed line in an existing file carries `#500` in its comment field.
- **COBOL.** The change log is a `*` comment in the indicator area, such as `      * Repro for issue #825 - SEARCH not generating AT END label.` A COBOL statement has no end-of-line comment field, so a changed line in an existing file carries the issue number on its own `*` comment in the indicator area.

A script does not record a change in a maintenance log. Groovy is a script for this rule.

### Java comments

`src/checkstyle.xml` configures the linter. A comment that is not Javadoc must not begin with `/**`. The linter classifies that opening as Javadoc. A maintenance banner is a block comment, not Javadoc.

A Java variable has a Javadoc comment that states the function of the variable. A Javadoc whose only text is `variable` is a placeholder. That placeholder is technical debt. When a change adds a Java variable, that variable receives a Javadoc that states its function. When a modified line uses a Java variable, a missing Javadoc is added and a placeholder Javadoc is replaced with one that states the function of the variable. A Java variable the change does not add, and does not use on a modified line, stays as it stands, including one that has no Javadoc or only the placeholder.

### Routine comments

A routine is a functional unit of code in a program or a script. A function and a method are routines. A trap that is not embedded in a routine is a routine. A try construct that is not embedded in a routine is a routine. That construct is the try body together with its catch block, its finally block, or both. A trap, a catch block, or a finally block that is embedded in a routine is part of that routine. It is not a routine of its own. A trap that only names a function is still a routine. The named function is a separate routine.

Every routine, function, or method has a header comment. The header states its purpose, functional where it can and technical where that clarifies, its inputs and outputs, its side effects, and a high-level overview of how it achieves its result. A side effect is a change that persists after the routine ends, other than a defined output. Side effects include a change to a global variable, a record written, and a record read. When there are no inputs, outputs, or side effects, the header says so. "No side effects" is valid only when none of the stated side effects occur. A declared side effect of any subcategory makes a "no side effects" claim an untruth.

A large routine that has multiple blocks of logic has a short comment at the start of each block. That comment links the block to the overview in the header and adds the detail a reader needs for that block.

A data area has a header comment that states the function of the data. A data area is a 01-level or 77-level declaration in COBOL, or a DSECT in assembler. The comment uses that language's comment form.

The header uses the comment form of that language. A Java method header is Javadoc, so it begins with `/**`. A comment that is not Javadoc must not begin with `/**`. A maintenance banner is a block comment. A comment in assembler, a macro, or an assembler copy member starts with `.*` or `*` as appropriate. A COBOL header, including a comment in a COBOL copy member, is a `*` comment in the indicator area. A `.BAT` header uses `rem`. A bash or PowerShell header uses `#`.

These requirements also apply to scripts: `.BAT`, bash, and the PowerShell scripts paired with them. For these rules, groovy is a script language. A groovy routine takes the script header and the script block comment. It does not take a Javadoc header, and it does not record a maintenance log.

In a scripted language, a variable is commented where it is declared, or its comment is in the header of the routine where it is used. One of those two places is enough. The scripted languages are `.BAT`, bash, PowerShell, and groovy.

They apply to a routine the change adds and to a routine whose lines the change edits. In a large routine, they apply to a block the change adds or edits. They apply to a data area the change adds and to a data area whose lines the change edits. They apply to a script variable the change adds and to a script variable whose declaration or uses the change edits. A routine, a block, a data area, or a script variable the change does not touch stays as it stands, including one that does not meet this rule.

A comment the change adds or edits is complete, correct, and current. It matches the code it documents. A comment the change does not touch stays as it stands, including one that does not meet this rule.

### Diagnostics

When code hits an error, it issues an error message. This applies to assembler, macros, COBOL, Java, scripts, and any other code. The message states the error that occurred. It is uniquely tied to the source location where the issue originated.

When code detects or catches an error, the message holds sufficient detail for the analyst or the user to understand the issue and solve it. Diagnostic information is not discarded. Detail already available in the code is used to make the message to the point. When an error occurs, no additional code analyzes the issue in order to provide more detailed error information.

In assembler and macros, that message is an MNOTE. Each error condition has its own MNOTE text. A condition is not skipped with no MNOTE.

A message from Java starts with the component name and a severity letter. `MZ390E error nnn (file/line) text` is the form. The name is the component, such as MZ390, AZ390, LZ390, EZ390, or TZ390. The letter is I, W, or E. The error number occupies three positions. The location is the source file and line.

I is informational and the return code is 0. W is a warning and the return code is 4. E is an error and the return code is 8. What those codes do is in the Return codes section of `.agents/skills/z390/SKILL.md`. The Java code base does not follow this for every existing message. A Java message that is added or changed follows it.

A message from other code names the program or script that reports the issue.

A Java message that is added, changed, or removed is recorded in `doc/user_guide/z390/z390_messages.md`. The Java source is the authority for the text. The inventory stays in step with that source.

## Script-writing rules

`.BAT` scripts and bash scripts follow different argument conventions. Those differences belong to each class of script.

### Tracing and argument case

- **`.BAT`:** Habitually implement `tron` and `troff` arguments to enable and disable tracing. Handle arguments case-insensitively, which is what a Windows user normally expects.
- **bash:** Do not implement `tron` / `troff`. The shell `-x` parameter already provides tracing. Treat arguments as case-sensitive, which is what a Linux user normally expects.

### Working directory

Originally, `.BAT` and bash scripts were assumed to be invoked from the repo root. That restriction has since been lifted. As a result, some scripts push/pop the current directory on entry/return, and some still do not.

When maintaining any script, always apply the newer rule: never assume anything about the caller's current working directory; manage it transparently within the script (typically `pushd`/`popd` on Windows, or `cd` to the script-derived repo root on bash, restoring cwd on exit where appropriate).

A bash script that uses `set -e` restores the caller's working directory when a command fails before the normal restore. Under `set -e` that failure returns to the caller immediately.

### Comparing and converting scripts

When comparing a `.BAT` script with its bash counterpart, tracing support (`tron`/`troff` versus `-x`) and argument case sensitivity are expected differences. They do not count as relevant discrepancies.

When converting a `.BAT` script to bash, or a bash script to `.BAT`, build these differences into the converted script so it complies with the expected behaviour of its own class:

- A converted `.BAT` script uses case-insensitive arguments and `tron`/`troff` tracing.
- A converted bash script uses case-sensitive arguments and relies on `-x` for tracing (no `tron`/`troff`).

### .BAT structure

A `.BAT` script logs its entry and its exit with the nesting level and the parameters.

- On entry, after incrementing `z_NestLevel`: `rem ----- Lvl(%z_NestLevel%) Start %0 %1 %2 %3 %4 %5 %6 %7 %8 %9`
- On exit, before `exit /b`: `rem ----- Lvl(%z_NestLevel%) End %0 %1 %2 %3 %4 %5 %6 %7 %8 %9`

A `call` to another `.BAT` checks that script's return code and applies the return-code convention.

An `echo` of a parenthesis writes it as `^(` or `^)`. Without the caret, cmd parses the parenthesis as syntax.

### bash scripts

Quote `$0` wherever it is expanded, as in `"$(dirname "$0")"`. Older scripts still expand `$0` unquoted. A script that is added or changed uses the quoted form.

Tracing is the caller's `bash -x`. A script may turn on `set -x` only while its own trace flag is set. An unconditional `set -x` or `bash -x` left in the script does not belong there.

A bash runner is executable, as the other runners in its directory are.
