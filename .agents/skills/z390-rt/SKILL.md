---
name: z390-rt
description: >-
  Provides product regression rules for the groovy suite, the bat and bash
  collections that duplicate that suite, and .RT files. The z390 skill is the
  reference. Use when the user mentions z390-rt, the groovy suite, the bat or
  bash test collections, z390test, or an .RT file.
---

# z390 product regression

The z390 skill is `.agents/skills/z390/SKILL.md` in the clone that contains this skill. That file is the reference. A personal copy is not the source. A copy in another checkout is not the source.

Product rules that are not regression rules stay in that skill. The boundary between the LLM suite and the product regression suites is the paragraph in `.agents/skills/z390/SKILL.md` that begins `The LLM-based tooling under `.agents` has its own regression suite.` Follow that paragraph.

## Automated regression testing (Groovy)

Groovy scripts that define the full automated regression test suite live under:

`z390test/src/test/groovy/org/z390/test`

(On Windows the same path uses backslashes: `z390test\src\test\groovy\org\z390\test`.)

The groovy suite, with its bat and bash counterparts, relates to z390 product code. The bat and bash test collections duplicate the groovy suite.

The z390 test suite, in all three variants, is exempt from having test cases. Those variants are the groovy suite, the bat collection, and the bash collection. The test frameworks are validated only as needed, and only for the modification at hand.

Gradle starts the suite in `z390test/`. That is the test JVM's directory. `callZ390` runs the assembler, linker, and execution engine with `project_root` as their directory. Locally `project_root` is the parent of `z390test/`. On the GitHub Action `Z390_PROJECT_ROOT` points at the unpacked distribution. A path the test opens comes from `basePath()`, which makes it absolute from `project_root`. A relative path the assembler or the execution engine opens is resolved from `project_root`. A path that names a machine, or that treats `z390test/` as the assembler's directory, does not belong in a test.

A groovy test run uses the Gradle distribution named by `z390test/gradle/wrapper/gradle-wrapper.properties`. When that distribution is already unpacked in the Gradle user home, the run uses that local copy. The Gradle user home is `GRADLE_USER_HOME` when that variable is set, and otherwise the default Gradle user home of the machine. When `GRADLE_USER_HOME` is set and that directory does not hold the unpacked distribution, and the default Gradle user home does hold it, the run uses the default Gradle user home. When the unpacked distribution is absent from the Gradle user home in use, the wrapper may download it.

## Regression testing (`.RT` files)

`*.RT` files are expected to contain regression testing scripts. These rely on the interactive testing facility, which can be started with the option `test(<ddname>)`, where `<ddname>` is the name of an environment variable holding the exact path and filespec of the script.

During testing, an RT script that uses an absolute address in the `8000` base runs with `noloadhigh`, which places the load module at hex `8000` (for example breakpoint `a 80d6.`). The fill and load options are under Execution options in `.agents/skills/z390/SKILL.md`.

It is customary (but not required) to annotate RT scripts with references to the source `.MLC` file. These annotations come in three basic variants:

- `@ nnn` (`at`-space-nr) - refers to a source line in the MLC file
- `@nnn tnnn` (`at`-nr `t`-nr) - the number of instructions traced to reach this location, followed by the trace-length of the next block in instructions
- `mlc@nnn @nnn tnnn` - combines the two forms above

An **EX** or **EXRL** instruction generates 2 trace lines and counts as 2 instructions during tracing.
