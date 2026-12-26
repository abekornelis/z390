---
name: z390
description: >-
  Provides z390 assembler ecosystem context: upstream repositories, code architecture
  (Java core, HLASM/macros/copy members), assembly/linkage output (.OBJ/.PRN,
  .390/.LST), the flavour rule that chooses the Windows or bash script, the
  expectation that both bash and bat/PowerShell scripts are
  provided so a machine that can run either flavour can run the product,
  and the manuals and optable that define instruction results
  and assembler behavior. A clone's path comes from the analyst, through z390-config. Use when the
  user mentions z390, zCobol, cobol, zCics, cics, zVSAM, vsam, www.z390.org, www.z390.info,
  Principles
  of Operation, HLASM, an optable, an instruction's result, complete support
  for an instruction
  (definition, assembly, execution, and trace), assembler character data such as a
  character constant, X2C, the ASCII option, or CODEPAGE, or a return code.
---

# z390 Development

## Sites

- **www.z390.org** - Official z390 site (maintained by the user).
- **www.z390.info** - Supplementary site created by a coworker as an addendum.

## Upstream repositories

| Repo | URL | Role |
|------|-----|------|
| Main | https://github.com/z390development/z390 | Core z390 assembler and runtime |

## Skill set

Skill-set rules, including generated scripts, are in `.agents/skills/z390-llm/SKILL.md`. Follow that file for those rules.

## Clones

Paths in this skill are relative to the z390 checkout in use.

When the task needs a z390 checkout, and the chat does not already contain that clone's path, obtain the path from z390-config. Do not ask that question in this skill. Pass the item name and the question below. The question does not suggest a path.

- `clone.z390`, question `Where is the z390 clone on your machine?`

A task that needs the main checkout uses `clone.z390`.

Use the string z390-config returns. Do not search parent directories, sibling folders, or the home directory, and do not invent a path.

After the path is known, resolve names inside that clone from that path. Do not treat those names as paths in a different clone.

Run `BUILD.BAT` or `build.sh` from the root of the checkout in use. Choose the script from `version.txt` as the flavour rule describes.

## NIST COBOL 85 suite

The NIST COBOL 85 suite, including the nistcobol85 repository and its clone path, is in `.agents/skills/nist/SKILL.md`. Follow that file for those rules.

## z390Archive

The z390Archive repository and its clone path are in `.agents/skills/z390-archive/SKILL.md`. Follow that file for those rules.

## Code architecture

- **Java core:** Main implementation lives under the `src` subfolder. Source must run on Java 8. Distribution builds use Java 21.

The major Java components are named `z390.java` with a one-character prefix. The prefix indicates the function:

| Class | Function |
|-------|----------|
| `az390` | assembly |
| `ez390` | execution |
| `gz390` | guam |
| `iz390` | ivp |
| `lz390` | linker |
| `mz390` | macro processing |
| `pz390` | processor |
| `sz390` | svc support |
| `tz390` | tables |
| `vz390` | vsam |
| `z390` | main entry point for interactive use of z390 in its own command window |
- **Assembler layer:** Much additional functionality is written in high-level assembler (HLASM), macros, and copy members, assembled with z390's own assembler. Structured macro extensions are a z390 extension. IBM HLASM does not accept them. `doc/user_guide/z390/structured_macro.md` describes them.
- **zCobol:** Relies heavily on macros and copy members.
- **zCics:** Written almost entirely in assembler (see `cics/` tree in the repo).

z390 SVC numbers are z390's own services. They are not z/OS SVC numbers. A program that needs an operating-system service uses the supplied macros. The index is `doc/getting_started/macro_index.md`. The SVC list is `doc/reference/svc_services.md`.

## Instruction and assembler definitions

Instruction and assembler definitions are in `.agents/skills/z390-hlasm/SKILL.md`. Follow that file for those rules.

## Complete instruction support

Complete instruction support is in `.agents/skills/z390-hlasm/SKILL.md`. Follow that file for those rules.

## Opcode tables

`zopcheck` is the last step of the instruction regression. The bat and bash instruction runners call it after the assemble-and-run tests, and the groovy suite runs it as part of that suite. It assembles the opcode combinations in `zopcheck` and checks the generated code. It runs in the standard suite.

Each `optable` value and each `machine` value the assembler accepts has a case in the optable collection. The program is `rt/mlc/OPTB#`. The case assembles that program with the option and compares the mnemonic table with the saved reference for that architecture. The groovy cases are in `TestOptables.groovy`. The bat and bash runner is `runoptables`. Most of those cases are optional and run when the test mode is `full`. `*All` selects that mode. `optable(UNI)` runs in the standard suite. `360-20` and `S360-20` have a case and no HLASM reference. A new value is accompanied by a case in that collection.

## Source conventions

Source conventions are in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Over-engineering

Over-engineering is in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Terminology

Terminology is in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Maintenance logs

Maintenance logs are in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Java comments

Java comments are in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Routine comments

Routine comments are in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Diagnostics

Diagnostics are in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

## Return codes

z390 uses the mainframe return codes, in multiples of four. This convention applies to assembler code, macro operation, COBOL programs, and scripts. 0 is ok. 4 is a warning. 8 is an error. 12 is severe. 16 is fatal. A code above 16 is rare and has no standard meaning.

0 continues. 4 is reported as a warning, processing continues, and the return code stays 4. A code of 8 or higher is an error: processing stops and the return code is that value. A script takes its error path and exits with that code. The code base does not follow this everywhere yet.

An `MNOTE` raises the assembly return code to its level. The macro keeps expanding unless its own definition stops with `MEXIT`.

The groovy helpers `asml` and `asmlg` go on to link and run only when the previous stage returned 0. `cblc` returns when `zc390` returns anything other than 0. `cblcl` and `cblclg` continue when `zc390` returns 0 or 4, and then require 0 from the assembler before they link. `cblclg` also requires 0 from the linker before it runs. `bash/cblclg` continues when `zc390` returns 4, and then links only when `mz390` returns 0. This stop is temporary. It stays in force until those helpers continue on 4.

When a test validates that the product produces a warning or an error, that return code is the successful result of the test. The test fails when the code is not the one the case expects. This holds in the groovy, bat, and bash frameworks alike.

A bash runner that uses `set -e` accepts an expected status with `command || test $? -eq N`. Any other status still ends the script. A runner that checks a series of expected errors turns `set -e` off and compares `$?`. The `.BAT` form is `if %ERRORLEVEL% NEQ N goto error`. The bash form also succeeds when the command returns 0, because `||` does not run.

## zVSAM

- Catalogs holding metadata about files and zVSAM clusters are implemented as data-only load modules. They are mapped by DSECTs in the VCDTD macro.
- zVSAM support comes in two flavors. The existing V1 is operational. The planned V2 is a work in progress. Some bits and pieces have been implemented, most code still needs to be developed.
- zVSAM support is governed by the `zvsam` option. The running default in `tz390.java` is `1`. The options table lists `0`. `0` disables zVSAM. `1` enables zVSAM V1. `2` enables zVSAM V2 so V2 changes can be tested. User documentation covers `0` and `1`. `2` stays out of the user docs until enough of V2 works to offer it to users. With `2`, an assembly uses the zVSAM V2 macros and the V1 macros are disabled. For the runtime, it is planned that V1 and V2 are supported in parallel, as needed. `&SYSZVSAM` is a SETA global set from the option.
- Macros are split in three. An umbrella macro with the base name checks the zVSAM option, then throws an error if zVSAM option is 0, or calls the appropriate implementation macro, which bears the same name as the umbrella macro, suffixed with the version number. E.g. ACBD, ACBD1, ACBD2.

## Build procedure

The build procedure is encoded in `BUILD.BAT` (Windows) and `build.sh` (Unix/mac) at the repo root. Both scripts:

1. Build the JAR
2. Use the JAR to assemble all additional materials
3. Run the automated test suite in the `z390test/` folder

The build suite is exempt from having test cases. That suite is `BUILD.BAT`, `build.sh`, and every bat and bash script reached through that call tree. The build is tested by running a build on GitHub, or locally, initiated by the user.

A change to `version.txt` is the primary trigger for a release. A release distribution is complete and self-contained. Release notes are generated by GitHub when the release is created. The repository does not keep a `CHANGELOG.md`.

Some components are optional, so that a non-release build can skip them. The zip from such a build is for internal use. `*ALL` selects the optional components; zCics is the most important of these. Tests for an optional component run only when that component was selected for inclusion in the zip.

The distribution is meant to be usable without the repository: its contents must be sufficient to rebuild the complete product. `src` is pure source. It is always part of a distribution, and it cannot be recreated from anything else. This completeness goal is not fully achieved yet.

## Script conventions (`.BAT` and bash)

Most scripts in the z390 environment are available as both bash and bat/PowerShell. They serve end users and developers. Either group runs z390 on a machine that supports at least one of the two.

A development tool, whether LLM-based or not, makes the same assumption. z390 provides scripts for both flavours. When the chosen flavour cannot run, the tool fails. The user decides how to resolve that situation.

Inspect `version.txt` in the clone. When that line ends with CRLF, run the Windows version of the script: the PowerShell file when the Windows member is PowerShell, or the `.BAT` file when the Windows member is a `.BAT`. When that line ends with LF, run the bash version. When the line ends with neither CRLF nor LF, or `version.txt` cannot be read, fail and do not choose a flavour. Start the PowerShell script with `powershell`, then `pwsh`, using `-NoProfile -File` and no execution-policy override. Invoke a selected `.BAT` file itself. Start the bash script with `bash`. When the chosen interpreter or the chosen `.BAT` cannot be started, fail. Do not try the other flavour. A failed script does not imply that the other flavour should be tried. Once the script has started, its result stands.

The preference that an LLM-based tool uses a deterministic script is in `.agents/skills/z390-llm/SKILL.md`. Follow that file for that rule.

Script-writing rules are in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Tracing and argument case

Tracing and argument case is in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Working directory

Working directory is in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Comparing and converting scripts

Comparing and converting scripts is in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### .BAT structure

.BAT structure is in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### bash scripts

bash scripts are in `.agents/skills/z390-coding/SKILL.md`. Follow that file for those rules.

### Text files

A plain-text file ends with a line-end marker (CR, LF, or CRLF). `bash/checktextfiles` reports a text file that does not. Which files are text is decided by `.gitattributes`.

A path in this repository never contains embedded whitespace.

A z390 source is BOM-less UTF-8, and each character is one byte, except a file whose name marks it EBCDIC. That requirement extends to the inputs and outputs of z390-config `get` and `set`. z390-config rejects a BOM and a character that is not a single byte before the value is stored.

A plain-text file must not contain a byte below `0x20` other than CR, LF, HT, VT, FF, DC1, and EM. `bash/checktextfiles` reports a disallowed control byte or a missing final line ending. `bat/BLDJAR.BAT` runs `bat/CheckTextFiles.PS1` for that check during the build. Those scripts do not report a BOM or a byte at or above `0x80`. This change does not close that gap in those scripts.

### EBCDIC files

An EBCDIC-encoded file must have that encoding expressed in its file name, as `EBCDIC` in capitals. `RRV1.EBCDIC.TF1` is an example.

## Directory options

Directory options are in `.agents/skills/z390-hlasm/SKILL.md`. Follow that file for those rules.

## Automated regression testing (Groovy)

The LLM-based tooling under `.agents` has its own regression suite. That suite is disjoint from the groovy suite, from the bat and bash collections that duplicate that suite, and from the `.RT` facility. The two sets do not mix. The regression test requirement for product code uses the groovy, bat, and bash frameworks. A change to the LLM-based tooling uses the LLM suite.

LLM suite rules are in `.agents/skills/z390-llm/SKILL.md`. Follow that file for those rules.

Product regression rules for the groovy suite, the bat and bash collections that duplicate that suite, and `.RT` files are in `.agents/skills/z390-rt/SKILL.md`. Follow that file for those rules.

A skill that runs the groovy suite starts `z390-gradlew.sh` or `z390-gradlew.ps1` in `.agents/skills/z390/scripts`, chosen from `version.txt` as the flavour rule describes. An LLM-based skill does not call `z390test/gradlew` or `z390test/gradlew.bat`. The pair, the Gradle-home choice, and the no-download rule are in `.agents/skills/z390-llm/SKILL.md`.

## zCobol compile

zCobol compile is in `.agents/skills/z390-cobol/SKILL.md`. Follow that file for those rules. The NIST suite stays in `.agents/skills/nist/SKILL.md`.

## Saved results

A test that checks an output file compares it with a reference file. A new reference file is a `.TFn` file, such as `.TF1`. The number distinguishes the reference files of one test. An EBCDIC reference file keeps `EBCDIC` in the name. A reference file that already has another suffix keeps that suffix.

Assembler and macro diagnostics are written to the `.ERR` file. Execution output is written to the `.LOG` file. The reference file holds the lines that are part of the result.

A compare of an `.ERR` file drops every line that contains `MZ390` and every line that contains `FID=`. A `FID=` line is the file cross-reference and carries the source path. `IS704` and `OPCD_ERR` compare the remaining lines with the `.TF1` reference, in the groovy test and in the bat and bash runners.

`notiming` keeps a generated file comparable across machines. It omits the z390 version, the J2SE version, and the date from the START line, and it omits the elapsed time and the memory size from the ENDED line. The macro clock is the fixed value 2 January 2005, 22:33:44. A date, a time, a version, and a memory size are not part of the result.

A compare of a `.LOG` file drops the EZ390 start and end lines. A source path in the compared text is not part of the result.

## Execution options

`init` is the default. It fills registers with `X'F4'`, memory with `X'F5'`, and uninitialized program storage with `X'F6'`. `noinit` fills those with low values. `loadhigh` is the default. `noloadhigh` places the load module at hex `8000`. The default `mem` is 1.

A test that depends on uninitialized storage names `init` or `noinit`. Recent instruction runners pass `noinit` together with `noloadhigh`. A run that omits `noloadhigh` is the high-load case when the test also has the `noloadhigh` run. `T714A` is that pair.

A load above the 16MB line needs `rmode31` on that module and a `mem` large enough to include that storage. `mem(32)` is the size `T714A` uses. `rmode31` is on `T714M2`. `mem(32)` is on the `T714A` execution.

## Regression testing (`.RT` files)

Product regression rules for the groovy suite, the bat and bash collections that duplicate that suite, and `.RT` files are in `.agents/skills/z390-rt/SKILL.md`. Follow that file for those rules.

## Assembly and linkage output

Assembly and linkage output is in `.agents/skills/z390-hlasm/SKILL.md`. Follow that file for those rules.

## DFHRESP / DFHVALUE resolution

DFHRESP / DFHVALUE resolution is in `.agents/skills/z390-cics/SKILL.md`. Follow that file for those rules.

## Repo layout (z390 checkout root)

Top-level folders beyond `src/` (Java core):

| Path | Content |
|------|---------|
| `assist/` | Test/demo materials for the assist instructions, which are a non-IBM extension to the assembler |
| `barcode/` | Sample code for demo purposes |
| `bash/` | Main collection of scripts for Unix/mac |
| `bat/` | Main collection of scripts for Windows |
| `bsam/` | Code for testing BSAM access methods |
| `build/` | Artifacts from the build process |
| `cics/` | All CICS materials: sources for building zCics, application transactions, and test cases |
| `demo/` | Basic demo programs |
| `doc/` | Manuals and contributing guides. The Documentation section names which file to open |
| `doc_overrides/` | For GitHub Pages |
| `guam/` | The 3270 support logic that underlies the zCics implementation |
| `jar/` | Artifacts from the build process |
| `linklib/` | Code for common code, callable tools, etc. |
| `mac/` | z390 macros for common functions. These macros duplicate standard functions, but are different from the IBM equivalents for reasons of copyright and IP |
| `mfacc/` | Relates to the MainFrame Assembler Coding Contest and contains solutions that we use as test cases |
| `mvs/` | A copy of the MVS 3.8 open-sourced version of SYS1.MACLIB. These macros can be used with z390 assemblies, but the resulting code is not normally executable under z390 |
| `perl/` | Some minimal Perl support |
| `qsam/` | Code for testing QSAM access methods |
| `rt/` | Regression testing materials |
| `soa/` | Materials for building, testing, demo-ing service-oriented-architecture code |
| `sort/` | Code for testing our zSort utility |
| `structuredmacros/` | Material related to structured macro programming |
| `tests/` | Some basic test programs |
| `vsam1/` | zVSAM support - current operational version |
| `vsam2/` | zVSAM support - early stage of design and development |
| `vse/` | Macros, test, and demo cases for VSE-compatible programs (the bulk is MVS-compatible) |
| `z390test/` | Automated testing materials. Groovy regression scripts: `src/test/groovy/org/z390/test` |
| `zcobol/` | All the non-Java zCobol materials (macros, test cases, etc.) |
| `zopcheck/` | Opcode-table check run at the end of the instruction regression |
| `zpar/` | Code for use with tracing - see `zpar_doc.txt` for details |

## Documentation

The manuals live in `doc/`. Open the page for the area under change. This skill states the working rules and does not restate the manuals.

- Assembler options, defaults, trace letters, and the machine and optable synonyms: `doc/user_guide/z390/z390_options.md`. This skill states the option values that tests and reviews depend on.
- File-type meanings: `doc/user_guide/z390/z390_filetypes.md`. The CSECT-relative `.PRN` and the load-module `.LST` are under Assembly and linkage output. Saved-result compares are under Saved results.
- Java message inventory: `doc/user_guide/z390/z390_messages.md`. The rule for keeping it current is under Diagnostics in `.agents/skills/z390-coding/SKILL.md`.
- Command index: `doc/user_guide/z390/commands.md` and `doc/user_guide/zCOBOL/commands.md`. The zCobol compile commands are under zCobol compile.
- zCobol options and internals: `doc/user_guide/zCOBOL/zCOBOL_options.md` and `doc/user_guide/zCOBOL/zCOBOL_System_Programmer_Guide.md`. REPLACE, SORT, and STRING: `doc/design/zCOBOL/`.
- zCICS behavior: the documentation pointer is in `.agents/skills/z390-cics/SKILL.md`. Follow that file for those rules.
- zVSAM V1: `doc/user_guide/zVSAM/`. zVSAM V2 is early work in progress. Its design pages are under `doc/design/zVSAM/`. Open them for V2 work. They describe the design under construction.
- Supplied macros: `doc/getting_started/macro_index.md` and `doc/reference/`.
- Build, Java levels, Gradle invocations, `bash/bumpver`, and the GPL preamble: `doc/contributing/contribute_code.md`.
- Doc prose, product names, and the mkdocs preview: `doc/contributing/contribute_docs.md`.
