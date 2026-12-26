# LLM tools

The groovy suite, with its bat and bash counterparts, relates to z390 product code. The files under `.agents` are the skills and scripts an LLM-based tool uses for z390. That LLM suite is disjoint from the groovy suite, from the bat and bash collections that duplicate that suite, and from the `.RT` regression facility. The two sets do not mix. `.agents/skills/z390/SKILL.md` is the reference. A rule stated there applies to this suite. `.agents/ARCHITECTURE.md` holds the z390 product description.

A skill that generates a script writes that script to `build/` in the clone. When `build/` is absent, the skill creates `build/` and writes the script there. When that name is already in `build/`, the later write replaces the earlier file. Each parent step and each child is a separate cycle. A generated script is deleted when the parent step or the child that must run it finishes and no further re-run is needed. When that script has a flaw, it is kept, fixed, and re-run. When a child writes a generated script for the parent to run, or the parent still needs to re-run a script a child wrote, the child keeps it. The parent deletes it when the parent step that uses it finishes and no further re-run is needed. When the step that must run a generated script finishes and that script was never run, the skill writes `generated script was never run:` and the path, then deletes the script. When a delete fails, the skill writes `generated script could not be deleted:` and the path, and continues.

## Skills

| Skill | Role |
| --- | --- |
| `skills/z390` | Ecosystem reference for every other skill |
| `skills/z390-coding` | Coding standards for program code and scripts |
| `skills/z390-archive` | z390Archive repository and clone path |
| `skills/z390-hlasm` | HLASM instruction, assembler, directory-option, and assembly/linkage rules |
| `skills/z390-cobol` | zCobol compile rules |
| `skills/z390-cics` | zCics DFHRESP/DFHVALUE rules and the zCICS documentation pointer |
| `skills/z390-llm` | LLM skill-set rules, generated scripts, and the LLM suite |
| `skills/z390-rt` | Product regression rules for groovy, bat, bash, and `.RT` files |
| `skills/z390-config` | Stores and retrieves one string for a named item |
| `skills/z390-review` | Reviews a change through six lenses and records findings |
| `skills/z390-prepare` | Prepares a plan. Plan mode only |
| `skills/z390-build` | Builds from the chat or from a plan. Agent mode only |
| `skills/nist` | NIST COBOL 85 suite context |

A skill does not name an absolute path or a specific fork.

## Deterministic scripts

A step that can be scripted is a script. The model does the work that cannot be scripted. Each script has a bash file and a PowerShell file.

| Script | Directory |
| --- | --- |
| `z390-config.sh`, `z390-config.ps1` | `skills/z390-config/scripts` |
| `z390-findings-manager.sh`, `z390-findings-manager.ps1` | `skills/z390-review/scripts` |
| `z390-diff-prep.sh`, `z390-diff-prep.ps1` | `skills/z390-review/scripts` |
| `z390-skill-size.sh`, `z390-skill-size.ps1` | `skills/z390-review/scripts` |
| `z390-change-list.sh`, `z390-change-list.ps1` | `skills/z390-build/scripts` |
| `z390-gradlew.sh`, `z390-gradlew.ps1` | `skills/z390/scripts` |

Inspect `version.txt` in the clone. When that line ends with CRLF, run the Windows version of the script: the PowerShell file when the Windows member is PowerShell, or the `.BAT` file when the Windows member is a `.BAT`. When that line ends with LF, run the bash version. When the line ends with neither CRLF nor LF, or `version.txt` cannot be read, fail and do not choose a flavour. Start the PowerShell script with `powershell`, then `pwsh`, using `-NoProfile -File` and no execution-policy override. Invoke a selected `.BAT` file itself. Start the bash script with `bash`. When the chosen interpreter or the chosen `.BAT` cannot be started, fail. Do not try the other flavour. A failed script does not imply that the other flavour should be tried. Once the script has started, its result stands.

Bash arguments are case-sensitive. PowerShell arguments are case-insensitive. `tron` and `troff` are PowerShell trace switches. Bash does not implement them.

`z390-config` `get` and `set` read and write the JSON file beside that skill. The caller contract is `skills/z390-config/SKILL.md`. A review reads and writes finding comments only through `z390-findings-manager`. That contract is `skills/z390-review/SKILL.md`. `z390-diff-prep` reads a diff and prints the body of each bash function, PowerShell function, or Java method the diff adds or alters, and each added hunk of every other changed file. It drops markdown, `cases.txt`, `fixtures.txt`, and `*.binary.*`. The caller contract is the over-engineering paragraph in `skills/z390-review/references/lens-5-over-engineering.md`. `z390-skill-size` reads one file named by `--file` and reports whether that file has fewer than 500 non-empty lines and fewer than 21,000 characters on those lines. The caller contract is the size-check paragraph in `skills/z390-review/SKILL.md`. `z390-change-list` prints each created and edited path in the clone, including an untracked path. When the build creates a bash file, it stages that file at stored mode `100755` and runs `git ls-files -s` on that path. The caller contract is the finish-check paragraph in `skills/z390-build/SKILL.md`.

## Regression cases

One runner pair serves every such script: `skills/checks/run.sh` and `skills/checks/run.ps1`. Each script has one `checks` directory. The runner takes that directory. A new script adds cases. It does not add a runner. A case or fixture that `skills/z390-llm/SKILL.md` marks unneeded is dropped. The z390 skill points at that file for LLM suite rules. When that directory's skill has more than one script, each case names the script with `script:`. A case that omits `script:` uses the only script.

`cases.txt` holds every case. A `name:` line starts each case. The other fields are `key: value`, one field per line. A blank line separates cases. `skills/z390-llm/SKILL.md` states the section marker, the file results, and which files stay separate. The z390 skill points at that file for LLM suite rules.

`run.sh` runs the bash cases in one checks directory. `run.ps1` runs the PowerShell cases in that directory. A case may name one flavour. When it does, only that flavour runs it. The runner exits 0 only when every case it runs matches. An expected exit of 8 is a pass when the case expects 8.

`runchecks.sh` and `runchecks.ps1` sit in `.agents`. Each runs every `skills/*/checks` directory that contains `cases.txt`, one after another, and stops when a directory fails. They are not yet called from the groovy, bat, or bash product suites. `runchecks.sh` and `runchecks.ps1` are the umbrella that runs every checks directory and have no cases of their own.

Inspect `version.txt` as the start rule describes. When it ends with CRLF, run `runchecks.ps1`. When it ends with LF, run `runchecks.sh`. When the chosen runner cannot be started, or `version.txt` does not choose a flavour, the run has failed. Do not run the other runner.
