---
name: z390-review
description: >-
  Reviews z390 pull requests through six lenses: defect registration,
  maintenance documentation, doc-folder documentation, regression testing,
  correctness and completeness, and security. Stays on the change at hand, except for the searches this skill names. Reads keyed comments before each pass, assigns
  each finding a key and a status, and on a follow-up reports whether open
  findings are resolved, reopens a resolved finding that stands again, and
  records a new finding in a new GitHub comment. On a follow-up, a status
  change or an added paragraph is written into that finding's existing GitHub
  comment. The finding text from prior rounds stays as it stands. Obtains an
  IBM manual as the z390 skill describes before it closes a
  review that needs one. Writes to the pull request only after the findings
  are in the chat and the analyst replies Yes. The review reads and applies
  the z390 skill and the z390-coding skill. The update step runs the findings manager the start rule
  names, and no other means. Use
  when creating or reviewing a z390 pull request, GitHub issue, or test case,
  or when the user mentions z390-review, z390 PRs, or the groovy, bat, and bash
  test frameworks.
  A decision is settled when the chat states the choice. Wording that carries a stated choice may be drafted. Otherwise ask, and stop.
---

## General

Applies to the entire review process, not to any one lens: do not guess, do not assume, do not invent; in case of unclarity, doubt or ambiguity: ask in chat!

After a question, stop. Continue only when the answer is in the chat. Silence is not a yes. A yes answers only the question that was asked.

Ask one blocking question, then wait.

A decision is settled when the chat states the choice. A reading of the code and a reading of the request do not settle a choice the chat has not stated. A finding states the defect the lens found. Its wording may be drafted.

When two readings both fit, ask which one, then stop. Do not pick one. The question is the whole reply. No finding follows it in that reply.

This stop wins over an instruction to continue, to choose, or to not ask. It applies to an unsettled choice. It does not stop the drafting of a finding whose defect the lens has settled.

A child stop is a question to the analyst. It is not a finding, and it is not dropped. A finding a child returns is in the report, or the parent asks before leaving it out. A severity the skill does not settle is a question.

Stay inside the request. Do not add work the specification, the plan, or the review assignment did not ask for.

The z390 skill is `.agents/skills/z390/SKILL.md` in the clone that contains this skill. That file is the reference. A personal copy is not the source. A copy in another checkout is not the source.

The z390-coding skill is `.agents/skills/z390-coding/SKILL.md` in that clone.

Do not modify the tracked product files under review. The review reports. It does not fix the code.

A skill that generates a script writes that script to `build/` in the clone. When `build/` is absent, the skill creates `build/` and writes the script there. When that name is already in `build/`, the later write replaces the earlier file. Each parent step and each child is a separate cycle. A generated script is deleted when the parent step or the child that must run it finishes and no further re-run is needed. When that script has a flaw, it is kept, fixed, and re-run. When a child writes a generated script for the parent to run, or the parent still needs to re-run a script a child wrote, the child keeps it. The parent deletes it when the parent step that uses it finishes and no further re-run is needed. When the step that must run a generated script finishes and that script was never run, the skill writes `generated script was never run:` and the path, then deletes the script. When a delete fails, the skill writes `generated script could not be deleted:` and the path, and continues.

A development version of the change on a local clone is a valid target for this review.

The parent reads the z390 skill and the z390-coding skill and applies them throughout. A Lens 5 child reads its reference file and uses the excerpt in its prompt. That skill holds the general z390 rules. A rule stated there applies even when this skill does not repeat it.

The review uses the execution terms the z390-coding skill names.

When a case is governed by an IBM manual, obtain that copy as the z390 skill describes. The review does not ask for the book itself. When z390-config must ask, that book question is the only question in that message. That message does not ask to publish and does not create a comment. Lenses that do not need the book may already have run. The completeness child of Lens 5 runs after the copy has been read. Keys are assigned only after that child has returned with no case left unjudged, or the analyst has left those cases open. An unjudged case is a stop. It is not a finding and it is not a footnote. If the analyst says to publish with those cases left open, the report states that choice. Only then may the publish question be asked.

## Scope

For every lens except the Lens 5 four-look search child and the Lens 5 copy child, restrict the review to the changes at hand. Those two children stay inside the searches this skill names. The z390 code base has considerable technical debt. Going beyond the change at hand easily deteriorates into an attempt to flag everything.

Run the findings manager for every step below that reads or writes a finding comment. The scripts are `scripts/z390-findings-manager.sh` and `scripts/z390-findings-manager.ps1`, in the directory that contains this skill. Start those scripts as the Script conventions paragraph in `.agents/skills/z390/SKILL.md` describes. The diagnosis names each start attempt of the chosen flavour and includes the error from each. For PowerShell those attempts are `powershell`, then `pwsh`. For a `.BAT` the attempt is the `.BAT` file itself. For bash the attempt is `bash`. That diagnosis is not posted to GitHub.

Before the lenses, when the review has a pull request, locate and retrieve its finding comments by running the findings manager the start rule names, with `--repo owner/repo --pr NUMBER`. The script prints each finding comment's id, key, status, and full body. When the script cannot be started, or it exits non-zero, this step has failed. Report the diagnosis and stop. Do not locate the comments by another route. Retry only when the analyst explicitly asks for a retry, and then only by running this same operation again. A keyed comment begins with a Key line and a Status line in the form this skill writes. Each finding has one GitHub comment. The current status of a key is the Status line of that comment. When more than one GitHub comment carries the same key, ask the analyst before choosing which comment to edit. No keyed comment means this pass is a first review. One or more keyed comments means this pass is a follow-up. A review that has no pull request is a first review. The report states which of the two this pass is. Each pass starts by reading those comments, so a later pass on the same pull request is a follow-up.

Run the lenses in parallel. When a manual is required and the chat does not state the pointer, obtain it as the z390 skill describes before starting the Lens 5 completeness child. A value z390-config returns, including a default, puts the pointer in the chat, and that child is not held for a missing pointer. When the book is not yet known, one step starts lenses 1, 2, 3, 4, and 6, the Lens 5 four-look search child, and the Lens 5 copy child, and holds the completeness child. That hold does not hold the copy child or `z390-diff-prep`. When the book is known, that step also starts the completeness child. In that same step the parent starts `z390-diff-prep` on the diff already given to completeness, from the clone root. The scripts are `scripts/z390-diff-prep.sh` and `scripts/z390-diff-prep.ps1`, in the directory that contains this skill. The start rule is the one stated above for `z390-findings-manager`. After that step has started those children, and while the parent is waiting for them, the parent takes each changed `SKILL.md` path from the `+++` line of the diff already given to completeness, stripping a leading `b/` when present, and skips `+++ /dev/null`. When there is no such path, the parent skips the size checks. When there is at least one such path, the parent runs `z390-skill-size` once for each path, with `--file` that path. The scripts are `scripts/z390-skill-size.sh` and `scripts/z390-skill-size.ps1`, in the directory that contains this skill. The start rule is the one stated above for `z390-findings-manager`. `PATH: fails size check` is one Suggestion. `PATH: passes size check` is not a finding. When the script cannot be started, or it exits non-zero, that step has failed. Report the diagnosis and stop. The over-engineering child is not in that step. It starts when the copy child has returned and the script stdout is available. The parent does not wait for lenses 1, 2, 3, 4, or 6, the four-look search child, or completeness. Another child of that step may still be running. Its prompt carries the copied-routine result from the copy child, a path and a line or none, and nothing else from that child. It does not carry the diff. The parent pastes the script's stdout. When the stdout is empty, the parent pastes none.

The parent merges their findings. A subagent does not see the parent conversation. The parent pastes into every child prompt the child General rules named below, the scope limit for that child, the finding rules, and the sections named for that child. The parent tells the child to read and use `references/<file>` for that child. The child reads that reference file. The child does not read the skill files. The parent reads `.agents/skills/z390/SKILL.md` and `.agents/skills/z390-coding/SKILL.md`. When a named section has moved, the parent follows the pointer in that skill and pastes the current text from the file that holds it. When that file is `.agents/ARCHITECTURE.md`, the parent reads that file. Otherwise the parent pastes the current text of each named section from the z390 skill. Lens 3 receives the zVSAM option rules from the z390 skill, and receives the Documentation list from `.agents/ARCHITECTURE.md`. Completeness, the four-look search child, the copy child, and lenses 1, 2, 3, 4, and 6 also receive the change under review. Over-engineering does not. The parent pastes the `z390-diff-prep` stdout for over-engineering. When the stdout is empty, the parent pastes none. The prompt tells the child to return findings, stops, and notes. Command output is not part of the return. The parent does not paste command output into another child. Completeness and over-engineering are told not to search the repo. Over-engineering is told not to read the diff and not to run git. The four-look search child is told not to run a query outside its four looks. The copy child is told its one look and not to run a query outside that look. On a follow-up the prompt carries only the keyed findings that child judges: key, current status, severity, abstract, and text. When it is unclear which child owns a finding, the parent decides. When the parent cannot decide, the parent asks the analyst. The parent does not collapse findings from different lenses into one, and does not collapse a finding from one Lens 5 child into a finding from another. A subagent that cannot judge a case without a manual reports that case as a stop for the parent, naming the book and the case. It does not ask the analyst.

The child reference files are:

- Lens 1: `references/lens-1-defects.md`
- Lens 2: `references/lens-2-doco.md`
- Lens 3: `references/lens-3-user-docs.md`
- Lens 4: `references/lens-4-rt.md`
- Lens 5 completeness: `references/lens-5-completeness.md`
- Lens 5 over-engineering: `references/lens-5-over-engineering.md`
- Lens 5 four-look search: `references/lens-5-four-look.md`
- Lens 5 copy: `references/lens-5-copy.md`
- Lens 6: `references/lens-6-security.md`

Child General rules, pasted into every child prompt:

Do not guess, do not assume, do not invent. A stop returns to the parent. The child does not ask the analyst. Stay inside the change at hand, except for the searches this skill names for the four-look search child and the copy child. Do not modify the tracked product files under review. A case that needs an IBM manual is a stop that names the book and the case. Read the material in this prompt and the reference file named for this child. Return findings, stops, and notes. Do not assign a key.

Generated scripts follow the generated-script paragraph in the General section.

The parent pastes each named section in full, including its heading.

- Lens 1: Maintenance logs
- Lens 2: Terminology; Java comments; Routine comments
- Lens 3: Terminology; Diagnostics; zVSAM; Documentation
- Lens 4: Instruction and assembler definitions; Return codes; Diagnostics; Opcode tables; Automated regression testing (Groovy); zCobol compile; Saved results; Execution options
- Lens 5 completeness: Instruction and assembler definitions; Complete instruction support; Opcode tables; Build procedure; Script conventions (`.BAT` and bash); Script-writing rules; Tracing and argument case; Working directory; Comparing and converting scripts; .BAT structure; bash scripts; Diagnostics; Return codes; Directory options; zCobol compile
- Lens 5 over-engineering: Over-engineering; Diagnostics; Routine comments
- Lens 5 four-look search: Automated regression testing (Groovy)
- Lens 5 copy: Routine comments
- Lens 6: Terminology

One pass. A child reads the material in its prompt and the reference file named for that child. It runs a test only when that test is already part of the change and reading it cannot decide the result, and it runs that test once. A run that fails to start, or that returns nothing useful, is a stop for that case. The child does not rewrite the command, and it does not build a second harness.

If completeness returns cases it cannot judge without a manual, stop. Obtain the book as the z390 skill describes. Run completeness again with that copy. Do not repeat the other lenses, the four-look search child, the copy child, or over-engineering unless the book changes a rule they use. Do not assign keys and do not ask to publish until that second run returns, or the analyst has left the cases open.

On the report turn the parent reads `references/report.md` and follows the report rules there.

On the publish turn the parent reads `references/publish.md` and follows the publish and update rules there.

## Lens 5: Correctness and completeness

Lens 5 is four children: completeness, over-engineering, the four looks, and the copy look. The parent merges their findings as one lens.
