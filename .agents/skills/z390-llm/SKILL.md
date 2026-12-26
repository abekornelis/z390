---
name: z390-llm
description: >-
  Provides LLM skill-set rules, generated-script rules, the preference that an
  LLM-based tool uses a deterministic script, and the LLM regression suite under
  .agents. The z390 skill is the reference. Use when the user mentions z390-llm,
  the .agents skills, the LLM suite, runchecks, cases.txt, fixtures.txt, or a
  generated script under build/.
---

# z390 LLM tools

The z390 skill is `.agents/skills/z390/SKILL.md` in the clone that contains this skill. That file is the reference. A personal copy is not the source. A copy in another checkout is not the source.

Product rules stay in that skill. The boundary between the LLM suite and the product regression suites is the paragraph in `.agents/skills/z390/SKILL.md` that begins `The LLM-based tooling under `.agents` has its own regression suite.` Follow that paragraph.

## Skill set

These skills are shared across the team of z390 developers. They are usable across machines and operating systems.

A skill does not name an absolute path. Every path in a skill is relative.

A skill does not name a specific fork.

A skill does not run git add, except that z390-build stages a bash file it creates with git add --chmod=+x -- and that path. A skill does not run git commit, git stash, or git push.

A skill runs a test only when that test is needed. When more than one test is needed, and those tests can run together, the skill runs them in parallel. `runchecks.sh` and `runchecks.ps1` are the exception that runs the skill checks one after another.

A skill that generates a script writes that script to `build/` in the clone. When `build/` is absent, the skill creates `build/` and writes the script there. When that name is already in `build/`, the later write replaces the earlier file. Each parent step and each child is a separate cycle. A generated script is deleted when the parent step or the child that must run it finishes and no further re-run is needed. When that script has a flaw, it is kept, fixed, and re-run. When a child writes a generated script for the parent to run, or the parent still needs to re-run a script a child wrote, the child keeps it. The parent deletes it when the parent step that uses it finishes and no further re-run is needed. When the step that must run a generated script finishes and that script was never run, the skill writes `generated script was never run:` and the path, then deletes the script. When a delete fails, the skill writes `generated script could not be deleted:` and the path, and continues.

## Deterministic scripts

For an LLM-based tool, a deterministic script is preferred when the step can be scripted. The model does only the work that cannot reasonably be scripted.

`z390test/gradlew` and `z390test/gradlew.bat` start the groovy suite for z390 product logic testing. An LLM-based skill does not call that pair. A skill that runs the groovy suite starts `z390-gradlew.sh` or `z390-gradlew.ps1` in `.agents/skills/z390/scripts`, chosen from `version.txt` as the flavour rule describes.

When a skill runs the groovy suite, `z390-gradlew` starts the unpacked Gradle from the chosen Gradle user home. When the unpacked distribution is absent from the Gradle user home in use, `z390-gradlew` writes `z390-gradlew:` and exits 8, and does not download.

## LLM suite

The suite is implemented alongside the scripts. One runner pair serves every such script: `.agents/skills/checks/run.sh` and `.agents/skills/checks/run.ps1`. They stay the runner pair. Each script has one `checks` directory. The runner takes that directory. A new deterministic script has a bash file and a PowerShell file. Its cases go in that skill's `checks` directory. A new script adds cases. It does not add a runner. `runchecks.sh` and `runchecks.ps1` are the umbrella that runs every checks directory and have no cases of their own.

A normal situation is what happens after a developer pulls the skills and scripts, and the files that go with them, to that developer's local clone. A normal situation includes every machine and operating system the skills support. What happens during development of those skills, scripts, and files is not a normal situation. A case stays while a normal situation can still reach the condition it names. A case is dropped when that condition can no longer occur in a normal situation. A case whose only purpose is development of the skills, the scripts, or the files that go with them is not added. A fixture section, or a separate fixture file, that no remaining case names is dropped with that case. A selftest catalog stays while it still matches the runner. When it is doubtful whether a case is still needed, ask the analyst. Do not choose.

A prepare, build, or review cycle may run against a development version of the skills and scripts, and the files that go with them, on a local clone. That development version is a valid target for the cycle. The keep-and-drop rule still judges a case against a normal situation.

`cases.txt` holds every case. A `name:` line starts each case. The other fields are `key: value`, one field per line. A blank line separates cases. The list is not JSON. A case has the argument list, an optional stdin fixture, an optional starting file, the expected exit code, the expected stdout, the expected stderr text, and the required file result: unchanged, not created, or matching a saved result. When the skill has more than one script, the case names the script with `script:`. A case that omits `script:` uses the only script in that directory. `cases.txt` is the case list. It is not test data.

Each checks directory keeps its test data in one text file, `fixtures.txt`. A section starts with a line of ten `!` characters, one space, and an identifier that is the name that section would have had as a separate file. The body is the following lines, through the line before the next marker, or through end of file. `start:`, `stdin:`, and `body:` name a section. The runner writes that body to a temporary file. `body:` is passed as `--body-file`. `file-contains:` requires the store text to contain that string. `file-lacks:` fails the case when the store text contains that string. `diff-file:` names a section whose identifier is `files/` plus that value. The runner writes that section to a temporary file and passes that path as `--diff-file`. It also writes every section whose identifier contains `/` into the case work directory under that identifier, and runs the case there.

The size-check fixtures for `z390-skill-size` stay as separate files under `checks/files/`.

A binary file and an EBCDIC file stay as separate files. Seven fixtures in this collection stay separate files under `files/`, each with a `*.binary.*` name. `.gitattributes` marks that name `-text`. `start-file:` and `stdin-file:` name one of those files. They stay separate because a text file with a line marker would change their bytes. `set-crlf` holds a CR that is part of the input, and a text file would drop it. `set-high` ends in LF after byte `0xE9`, and a text checkout would insert a CR before that LF. `high-byte` has byte `0x80` and no line end, so a line marker would add one. `set-bom` and `bom` start with a BOM. `set-control` and `control` contain byte `0x01`. An EBCDIC file, named with `EBCDIC` as this skill requires, stays separate too. This suite has no EBCDIC fixture.

`cases.txt` and `fixtures.txt` stay text, with LF, because the bash runner reads them as lines.

The runner starts the flavour that `version.txt` selects. When that flavour cannot start, it fails. It uses a temporary directory. A z390-config case uses `--file` and does not read or write `z390-config.json`. An expected exit of 8 is a pass when the case expects 8. The runner exits 0 only when every case matches.

A case that needs a stand-in, such as `gh`, names that stand-in. The runner supplies a stub with a fixed stdout, stderr, and exit code. The stub belongs to the runner, not to the case file.

A case may name one flavour. When it does, only that flavour runs it. The other flavour skips it. A case with no flavour runs on every flavour the runner starts.
