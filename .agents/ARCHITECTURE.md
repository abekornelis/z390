# z390 architecture

This file holds z390 product description. Working rules stay in `.agents/skills/z390/SKILL.md`.

## Sites

- **www.z390.org** - Official z390 site (maintained by the user).
- **www.z390.info** - Supplementary site created by a coworker as an addendum.

## Upstream repositories

| Repo | URL | Role |
|------|-----|------|
| Main | https://github.com/z390development/z390 | Core z390 assembler and runtime |

## Code architecture

- **Java core:** Main implementation lives under the `src` subfolder.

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

## zVSAM

- Catalogs holding metadata about files and zVSAM clusters are implemented as data-only load modules. They are mapped by DSECTs in the VCDTD macro.
- zVSAM support comes in two flavors. The existing V1 is operational. The planned V2 is a work in progress. Some bits and pieces have been implemented, most code still needs to be developed.
- Macros are split in three. An umbrella macro with the base name checks the zVSAM option, then throws an error if zVSAM option is 0, or calls the appropriate implementation macro, which bears the same name as the umbrella macro, suffixed with the version number. E.g. ACBD, ACBD1, ACBD2.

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
| `doc/` | Manuals and contributing guides. `.agents/ARCHITECTURE.md` names which file to open |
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

The manuals live in `doc/`. Open the page for the area under change.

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
