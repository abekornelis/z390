---
name: z390-review
description: >-
  Reviews z390 pull requests through six lenses: defect registration,
  maintenance documentation, doc-folder documentation, regression testing,
  correctness and completeness, and security. Stays on the change at hand except when
  searching for comparable issues. Reads keyed comments before each pass, assigns
  each finding a key and a status, and on a follow-up reports whether open
  findings are resolved, reopens a resolved finding that stands again, and
  records a new finding or an extension in an additional comment. An existing
  comment is left as it stands. Asks for an IBM manual before it closes a
  review that needs one. Writes to the pull request only after the findings
  are in the chat and the analyst replies Yes. Use
  when creating or reviewing a z390 pull request, GitHub issue, or test case,
  or when the user mentions z390-review.
---

## General

Applies to the entire review process, not to any one lens: do not assume, do not guess, do not invent. In case of unclarity: ask; in case of doubt: ask.

The z390 skill is `.cursor/skills/z390/SKILL.md` in this clone. The parent reads that file and carries that text into each subagent prompt. A personal copy is not the source.

The review uses the execution terms the z390 skill names. It does not use an `emul*` word. `ez390` is not an `emul*` word.

Paths in this review, such as `doc/` and `src/checkstyle.xml`, are relative to this clone. Another checkout is used only when the analyst has given its path, under the question in the z390 skill.

When a case is governed by an IBM manual, the next visible message asks only where that book is. That message does not ask to publish and does not create a comment. The analyst provides a pointer in chat. The review uses that local copy. Lenses that do not need the book may already have run. Lens 5 runs after the copy has been read. Keys are assigned only after that run. An unjudged case is a stop. It is not a finding and it is not a footnote. If the analyst says to publish with those cases left open, the report states that choice. Only then may the publish question be asked.

## Scope

For every lens except the Lens 5 checks for comparable issues, reverted changes, duplicate tests, places that use a changed file, and an existing routine a new routine copies, restrict the review to the changes at hand. The z390 code base has considerable technical debt. Going beyond the change at hand easily deteriorates into an attempt to flag everything.

Before the lenses, when the review has a pull request, read its conversation comments with `gh pr view --json comments` and keep each comment's id and body. A keyed comment begins with a Key line and a Status line in the form this skill writes. Several comments may carry the same key. The current status of a key is the Status line of the latest comment that carries that key. The latest comment is the one with the greatest id. No keyed comment means this pass is a first review. One or more keyed comments means this pass is a follow-up. A review that has no pull request is a first review. The report states which of the two this pass is. Each pass starts by reading those comments, so a later pass on the same pull request is a follow-up.

Run the lenses in parallel. Start six general-purpose subagents together, one lens each, in one step (one message, six Task calls), when no manual is outstanding or the pointer is already in the chat. When a manual is required and the pointer is not in the chat yet, start the five lenses that do not need it and hold Lens 5. The parent merges their findings. A subagent does not see the parent conversation, so each prompt carries the General section, the scope limit for that lens (including Lens 5's extra searches), that lens's full text, the finding rules (abstract, Must-fix / Suggestion / Nit, a comparable issue with no issue filed is Suggestion only; the parent assigns finding keys), the text of `.cursor/skills/z390/SKILL.md`, and the change under review. On a follow-up the prompt also carries every keyed finding: its key, its current status, its severity, its abstract, and its text. The parent does not collapse findings from different lenses into one. A subagent that cannot judge a case without a manual reports that case as a stop for the parent, naming the book and the case. It does not ask the analyst.

If the six have already run and Lens 5 returns cases it cannot judge without a manual, stop. Ask for the book. Run Lens 5 again with that copy. Do not repeat the other five unless the book changes a rule they use. Do not assign keys and do not ask to publish until that second run returns, or the analyst has left the cases open.

Order the findings of this review in descending order of severity; not by lens. There is no per-lens meets or does-not-meet line, and no need to report in lens order. Severity order is Must-fix, then Suggestion, then Nit. Within one severity, sort by lens number. A finding does not report its lens number. A lens that returns no findings adds nothing. The ordering is per review. An existing finding from a prior review keeps its key and is not reordered. When every lens returns none, a first review says there are no findings. A follow-up reports each previously Open finding, and each Resolved finding that stands again, in key order, and then the new findings of this review in severity order.

Do not comment on unchanged code except under lens 5, and only to locate a comparable issue, an existing test that a new test duplicates, a place that uses a changed file and is made wrong by that change, or an existing routine that a new routine copies.

Every finding is preceded by a short abstract. The abstract states the nature of the finding and its context, so that the remaining technical text is intelligible to the human reader.

Every finding has a severity: Must-fix, Suggestion, or Nit. A finding that breaks a hard constraint stated in this skill is a Must-fix. Any other finding is a Suggestion or a Nit. The reviewer chooses between those two from the context. A comparable issue that has no issue filed is a Suggestion only.

Every finding has a key and a status. The key is the letter F and a positive decimal number, with no leading zero. The key is not an issue number. The status is Open or Resolved. A subagent does not assign a key. The key precedes the abstract.

On a first review the parent assigns the keys after sorting the findings and before reporting them to the chat. The first finding is F1 and the rest follow in that sorted order. Each finding's status is Open.

On a follow-up the lenses evaluate each Open finding and each Resolved finding with the change under review. A subagent reports a new finding apart from its answer on each of those findings. After that evaluation, report the previously Open findings in key order. For each one, report its key and whether it has been resolved. The parent marks a finding Resolved only when the evaluation shows it no longer stands. A finding that still stands stays Open and keeps its key. Silence is not a resolution. A Resolved finding that the evaluation shows stands again keeps its key, and its status reverts to Open. Silence does not reopen it. Report that finding with the previously Open findings, in key order. When the lenses disagree, or the result is unclear, ask the analyst before changing a status. A follow-up may extend any finding. Report the extension in the chat. The existing comments stay as they are. A new finding is one this evaluation finds and that matches no existing key. List the new findings of this review after those existing findings, in severity order. That order does not move a finding that already has a key. The parent assigns their keys starting at one greater than the highest key number present on the pull request, in that same order. A key already on the pull request, Open or Resolved, is not assigned again. When it is unclear whether a result is an existing finding, ask the analyst before assigning a new key or changing a status.

The publish turn's visible message contains the full report. Every finding in that message has its key, status, severity, abstract, and text. A yes/no form may carry the publish question. The form does not replace the report. If that text is not in the message, the question is not sent. Ask that question only when the review has a pull request and this pass would create a comment. The message asks one question, the publish question. It names the pull request, the keys to create, and the existing keys that would receive an additional comment. It is asked only when every case that needs a manual has been judged, or the report states that those cases were left open. The manual question is never in the publish message, and never in the message that follows a Yes. If the analyst replies Yes, create those comments with `gh pr comment`. Create no comment before the reply. An existing comment is never altered or removed. Otherwise stop. The message that follows a Yes confirms the comments.

Create one comment per new finding with `gh pr comment`, in key order. The comment begins with the key and the status. The first line is `Key: ` followed by the key. The second line is `Status: ` followed by `Open` or `Resolved`. The severity, the abstract, and the finding text follow. A new finding's status is Open.

A follow-up extends a finding by adding a comment with `gh pr comment`. The additional comment carries that finding's key. The first line is `Key: ` followed by the key. The second line is `Status: ` followed by the status after this pass. The evaluation follows. An existing comment is never altered or removed.

## Lens 1: Defect registration

The PR must refer to one or more issues.

- Any issues referred to must be assigned to the programmer submitting the PR.
- The PR must be assigned to the programmer submitting the PR.
- Any linked issues must describe the problem or symptom being addressed.

A new file carries the issue number in its change log or header comment. The lines of a new file stay unmarked.

If any Java changes apply:

- The Maintenance change log of each changed program must carry a new line detailing the change and linking it to one or more issue numbers, in the form the z390 skill gives.
- In an existing file, every changed line must carry the issue number on its line comment, in that same form.

If any macro, copy member, or assembler changes apply:

- The change log of each changed member must carry a new line detailing the change and linking it to one or more issue numbers, in the form the z390 skill gives.
- In an existing file, every changed line must carry the issue number in its comment field, in that same form.

If any COBOL changes apply:

- Each changed program must carry a comment block detailing the change and linking it to one or more issue numbers, in the form the z390 skill gives.
- In an existing file, every changed line must carry the issue number on a `*` comment in the indicator area. A COBOL statement has no end-of-line comment field.

## Lens 2: Programmer and maintenance documentation

All changed code must be adequately provisioned with maintenance documentation. Javadoc comments need to be complete, correct, and current.

Most variables currently have no meaningful Javadoc comment. A variable that is used or touched in the change must have its comment updated to carry meaningful information about that variable.

Changed Java must pass the linter as `src/checkstyle.xml` configures it now. Do not copy those layout rules into this lens. They change, and the linter enforces them.

A comment that is not Javadoc must not begin with `/**`. The linter classifies that opening as Javadoc. A maintenance banner is a block comment, not Javadoc.

An `emul*` word is a term the z390 skill sets aside. A changed line that contains one fails this lens. That includes a line the change adds, and a line the change edits and leaves the word on. An `emul*` word on a line the change does not touch is left as it stands. `ez390` is not an `emul*` word.

## Lens 3: Documentation in the doc folder

Any change that changes described behaviour must be accompanied by a corresponding update of the documentation in the `doc` folder of the repo. Lagging or otherwise incorrect documentation is not acceptable.

A new or moved page must be linked from the existing manual and from the site navigation. A newly published Javadoc root must have a site-menu entry. A path in that navigation must match the case of the directory it names.

The page to update is the one the z390 skill's Documentation section names for that area. Doc prose follows `doc/contributing/contribute_docs.md`. A product name uses a lowercase `z` and capitalized `COBOL`, `VSAM`, `CICS`, or `SORT`. A tool or script name is lowercase.

A changed line in the doc folder that contains an `emul*` word fails this lens, as the z390 skill defines that word. That includes a line the change adds, and a line the change edits and leaves the word on. An `emul*` word on a line the change does not touch is left as it stands. `ez390` is not an `emul*` word.

A Java message the change adds, changes, or removes is recorded in `doc/user_guide/z390/z390_messages.md`, as the z390 skill describes. The Java source is the authority for the wording. A change that leaves the inventory behind fails this lens. User documentation that covers `zvsam` as `0` and `1` meets this lens. `zvsam(2)` stays out of the user docs, as the z390 skill describes.

## Lens 4: Regression testing

There must be a test case proving the defect (before the code is changed) and proving the fix (after the code has been changed). The test case must be added to the groovy, bat, and bash frameworks. The test case must be set up to cause the test to fail if a regression ever occurs.

A zCICS test, including a sequential-terminal test, belongs in the groovy, bat, and bash frameworks. How a sequential terminal runs is in `doc/contributing/contribute_cics.md` and `doc/contributing/cics_regression_testing.md`. A zCICS test that is absent from one of the three frameworks fails this lens.

The groovy test must show which case failed. When the defect is reported by a message, the test must check that message text. When the defect shows up in an output file, the test must compare that file with a reference file, as the z390 skill defines a saved result. The compare includes the lines that are part of the result. A test that checks only the return code fails this lens in those cases. A compare that treats a `FID=` line, an `MZ390` framing line, or a date, time, version, or memory size as part of the result fails it too. Judge this on the groovy test only.

In each of the groovy, bat, and bash frameworks, a test that validates a warning or an error succeeds when the expected code is produced. Treating that expected code as a test failure fails this lens. Treating a clean return as success when the case expects a warning or an error fails it too.

A bash runner under `set -e` accepts an expected status as the z390 skill describes. A runner that lets `set -e` abort on that status fails this lens. The form's acceptance of a clean return is the limit the z390 skill records, and a review leaves that limit as it stands.

A groovy test that needs a later stage after a warning reckons with the temporary helper stop the z390 skill records. The expected code remains 4.

A test of a message the change adds or changes expects the return code the z390 skill pairs with that message's severity letter.

A groovy path the test opens comes from `basePath`. A relative path the assembler or the execution engine opens is resolved from `project_root`, as the z390 skill defines it. A path written for `z390test/` as that process's directory fails this lens. Judge this on the groovy test.

A zCobol test uses the compile the z390 skill names for `cblc`, `cblcl`, or `cblclg`. A test that omits that compile fails this lens. A directory option without a leading `+` that drops the macro, copy, or load-module path of that compile fails it too. Judge the option list on the groovy test.

A test of an instruction checks the effects the Principles of Operation describe for that instruction, as the z390 skill states. A test that checks the condition code that instruction sets, sets a different condition code first, as the z390 skill describes.

A test of a privileged instruction expects abend S0C2. A test of a special-operation exception expects abend S0D3. A test that expects another code for that case fails this lens.

A change to an opcode table keeps `zopcheck` in the instruction suite, as the z390 skill describes that check. A new or changed `optable` or `machine` value has a case in the optable collection. A supported value with no case fails this lens. Judge the presence of the case on the groovy collection.

A test that depends on uninitialized storage names `init` or `noinit`, as the z390 skill describes those fills. A test that omits both fails this lens. A test that loads above the 16MB line passes `rmode31` for that module and a `mem` large enough for that storage. One without the other fails this lens. Adding `noloadhigh` to a run the test keeps as the high-load case fails this lens. An existing test the change does not touch is left as it stands.

A test of a character constant or a built-in character function checks the character result the z390 skill names, including a byte above `X'7F'`.

## Lens 5: Correctness and completeness

The change should fix the issue adequately, without over-engineering, and without adding unneeded complexity.

Every part of the change must be called for by an issue the PR refers to. A part the linked issue does not call for fails this lens. A missing issue number on the PR, the change log, or a changed line in an existing file is left to Lens 1.

A new function, method, or routine that is a modified copy of an existing one fails this lens when adding one or two parameters to that existing routine produces the same effect. Name the existing routine and its path.

A behavior the change adds or alters is sound when its result matches the rule that governs it. The rule is the Principles of Operation, the HLASM Language Reference, or the result the z390 skill names for that case. When that rule is read from an IBM manual, the lens names each case it cannot judge and the book that governs it. The parent treats that report as the stop in the General section. Check each case the change can reach, including each context where that statement is legal and each form of operand the same rule governs. Where the change has a range, a count, or an absent case, those cases include the first, the last, none, and more than one. A wrong result fails this lens. A case the change can reach and does not handle fails this lens. Where the same rule governs more than one place, a fix that handles those places differently fails this lens. An existing path the change does not touch is left as it stands.

An instruction change is reviewed against the effects the Principles of Operation describe for that instruction, as the z390 skill states. An operation z390 does not fully implement names the program interruption it raises, and the code and the test say which one, as the z390 skill describes.

A privileged instruction abends S0C2 through `set_psw_check(psw_pic_priv)`, as the z390 skill describes. A new case for a privileged instruction that leaves the default S0C1, or that calls `set_psw_check(psw_pic_spec_op)`, fails this lens.

Where the Principles of Operation state that a special-operation exception occurs, the case abends S0D3 through `set_psw_check(psw_pic_spec_op)`, as the z390 skill describes. The manual is the local copy the General section tells the parent to obtain before the pass closes. A new case for that exception that leaves the default S0C1, or that raises another code, fails this lens. An existing case the change does not touch is left as it stands.

A change to a character constant or a built-in character function is reviewed against the character-data rule in the z390 skill. The result is EBCDIC unless the source asks for ASCII. A conversion that sign-extends a byte above `X'7F'` fails this lens.

When the change touches the build, the release trigger, or the contents of a distribution, check it against the build and release rules in the z390 skill. Fail a change that moves the distribution further from being rebuildable on its own. Leave the unfinished parts as they stand when the change does not touch them. The review does not require a `CHANGELOG.md`.

A change must not add a personal scratch file.

A changed `.BAT` file, bash script, text file, or EBCDIC-encoded file must follow the script and file conventions in the z390 skill where the change adds or alters that behavior. An existing departure from those conventions on a line the change does not touch is left as it stands. When the change adds a file, renames it, or changes its encoding, an EBCDIC-encoded file that breaks the file-name convention fails this lens. A new or renamed file must use the upper or lower case the repository already uses for that kind of file.

When code the change adds or alters hits an error, follow the diagnostic convention in the z390 skill. An error skipped with no message fails this lens, as does a message that cannot be tied to one source location. Identical MNOTE text for two different errors fails this lens, as does a condition that is skipped with no MNOTE. A message the change adds or changes uses the severity letter the z390 skill pairs with its return code. An I message with a return code above 0 fails this lens, as does a W message that does not leave return code 4, or an E message that does not leave return code 8. An existing message the change does not touch is left as it stands.

A change to assembler code, a macro, a COBOL program, or a script follows the return-code convention in the z390 skill where the change adds or alters that behavior. Treating 4 as an error, or continuing after a code of 8 or higher, fails this lens. An existing departure from that convention on a line the change does not touch is left as it stands. Continued expansion after an `MNOTE` follows that macro's definition. Stopping the macro at the `MNOTE` fails this lens when the definition says to continue. The temporary helper stop the z390 skill records is the exception to treating 4 as an error. It stays in force until those helpers continue on 4. A change that leaves the stop in one of those helpers meets this lens. A change that copies the stop into another helper fails this lens. A change that makes one of those helpers continue on 4 follows the return-code convention.

Look for a change that reverts work already on the base branch. Documentation, version text, or any other edit that a merged change already landed, and that this diff overwrites or drops, fails this lens. A new test script that removes a test already in the groovy collection fails it on the same grounds.

Look for a test the change adds that duplicates a test already in the groovy collection. Two tests are duplicates when they exercise the same condition, the same inputs, or the same expected result, including when their source text differs. Name the existing test and its path.

Judge overwriting, deleting, and duplicating of test cases from the groovy collection only. The z390 skill records that the bat and bash collections duplicate that suite.

Follow each changed file to the places that use it. A place that was not edited is still in scope when the change makes that use wrong. Check the paired script that must stay in step with the changed file. Name the file and the use that is now wrong.

A change to `cblc`, `cblcl`, or `cblclg` keeps the zCobol compile the z390 skill names. A directory option the change adds without a leading `+` drops the directories already set. An existing difference the change does not touch is left as it stands.

Check the code base for comparable issues that may have escaped notice. The comparable-issue search, the check for a reverted change, the check for a duplicated test, the check for places that use a changed file, and the check for an existing routine that a new routine copies may look past the change at hand. If you find a comparable issue, report it with a precise source location: path within the repo, file, and line number.

## Lens 6: Security

Running a z390 program is trusted. These inputs are untrusted: assembly source, macros, copy members, command-line options, option files, object decks, linker input, environment variables, `.BAT` and bash arguments, a GUAM or terminal session, an `.RT` script, and a TCPIO connection that arrives from the network.

A check applies to code the change adds or alters. An existing behavior the change does not touch is left as it stands. A change that does not add or alter that kind of path meets the check.

### Accepted risks

These behaviors are accepted. A change that leaves one of them as it stands meets this lens. A change that widens one of them fails this lens.

- SVC 34 (`svc_cmd`) starts a host command for a program that is running.
- A DCB or LOAD name may be any path. SVC 40 (`svc_extract`) returns an environment variable.
- A path on `DSNAME` or `DSN` for `PUNCH` and `AREAD` is the case `doc/user_guide/z390/z390_options.md` describes for `SYSPCH` and `SYSDAT`. A `DDNAME` is an environment variable. `get_file_name` and `find_file_name` take a name that contains a separator, or a drive letter, as the path.
- `z390.OPT` is read from `user.dir`. That is the default install directory named in the options page.
- The TCPIO server socket is opened with `new ServerSocket(port)` and listens on every interface.

### Invariants

A change that breaks one of these fails this lens.

- A relocation applied while loading a module stays inside the execution engine.
- `PROTECT` covers the stores that test `tz390.opt_protect`. A new store of guest memory uses that same test.

### Commands

A host command started for a program that is running is the accepted SVC 34 case. Any other command the change builds from untrusted input is passed as an argument array. A file name, an option, or source text placed in one shell string fails this lens. `perl/z390.pl` is that shape: it passes the Java command, the file name, and the options to the shell as one string. The same shape in `Runtime.getRuntime().exec` fails this lens when the change adds or alters that call.

### Paths

A file path the change builds from untrusted input stays inside the directory that input is allowed to name. In a linker script, `NAME` is stored in `tz390.pgm_name` and concatenated into the output path. `ALIAS` is passed to `get_file_name`. A change that lets `NAME`, `ALIAS`, or a new name of that kind write outside the output directory fails this lens. The accepted DCB, LOAD, and `DSNAME` cases stay as they are.

### Bounds

A length, a count, or a size the change takes from untrusted input is checked before the code allocates or reads. A missing upper bound fails this lens.

### Parsers

A quoted macro operand is matched by `parm_pattern` with `([^']|(['][']))*`. `az390.get_bal_line` waits until `bal_line_full` is set. A change that leaves a quoted operand able to end the mz390 thread while az390 stays in that wait fails this lens.

### Availability

A limit the change places on connections, memory, or files taken from untrusted input has a fixed ceiling. The TCPIO accept loop claims a connection slot before `accept` and leaves the loop when no slot is free. A connection thread calls `Thread.yield` while `tcp_conn_msg_ready` stays true, and `tcp_alloc_conn` does not clear that flag. A change that keeps the early claim, the exit from the accept loop, or the yield loop fails this lens.

### Clients

An index or a port the change uses to answer a client is the index or the port of that client. A reusable slot carries a generation, and a reply carries the generation it was issued for. A TCPIO server send names the client by slot index and checks that the slot's port matches. The slot can be freed and given to a later client with no generation. A change that lets a reply for one client be written to a later client in that slot fails this lens.

`tcpio_find_client_port` declares a local `cur_tcp_client_index` and does not update the field. Server receive returns a connection that has a message ready without requiring that connection's port to be the requested port. A change that keeps the local index, or that returns another port's data, fails this lens.

A new listening socket names the local address it binds. Copying the accepted TCPIO bind of every interface onto that new socket fails this lens.

### Supply chain

Every workflow under `.github/workflows` sets `permissions: {}` at workflow level and grants each job only the permissions that job uses. A write-capable token on a job that does not push fails this lens.

An action is pinned to a full commit SHA, or the workflow uses a dependency lockfile that pins every action, including transitive actions. A reusable workflow call is pinned to a full commit SHA. A tag pin fails this lens.

A `run` step receives untrusted event text through an environment variable. Placing `github.event` text inside the script fails this lens. A `pull_request_target` workflow runs the workflow file from the default branch. Checking out the pull-request head and running that tree fails this lens.

A tool or jar the change downloads is checked against a published checksum before it runs. `bash/getcheckstyle` downloads the Checkstyle jar with no checksum, and `bash/bldjar` runs that jar. A download the change adds or alters with no checksum fails this lens.

### Secrets

A token, a password, or a credential used by the build or the tool is kept out of source, trace, a dump of the tool, an `.ERR` or `.LOG` line, and the workflow log. A change that writes one there fails this lens. A dump of a running program remains part of execution.
