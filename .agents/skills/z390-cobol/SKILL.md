---
name: z390-cobol
description: >-
  Provides zCobol compile rules. The z390 skill is the reference. The NIST
  suite stays in the nist skill. Use when the user mentions zCobol compile,
  cblc, cblcl, or cblclg.
---

# z390 COBOL

The z390 skill is `.agents/skills/z390/SKILL.md` in the clone that contains this skill. That file is the reference. A personal copy is not the source. A copy in another checkout is not the source.

The NIST suite stays in `.agents/skills/nist/SKILL.md`.

## zCobol compile

A zCobol compile uses `cblc`, `cblcl`, or `cblclg`. The macro step passes `BAL`, `NOLISTCALL`, and `MAXGBL(1500000)`. `SYSMAC` is `zcobol/mac` followed by `mac`, and that value replaces the default. `SYSCPY` names the source directory and `zcobol/cpy`. The groovy `cblc` helper also names `zcobol/mac` on `SYSCPY`. `cblclg` passes `SYS390` on the run step. The groovy helper sets `SYS390` to `zcobol/lib` and the source directory. The bat and bash scripts pass `@zcobol/opt/CBLOPT` and append `SYSCPY` and `SYS390` with a leading `+`.

A test that omits this compile is not the compile these commands run. Options passed after the helper's options are processed later, so a directory option without `+` replaces the path the helper set.

The compile commands are `cblc`, `cblcl`, and `cblclg`. `doc/user_guide/zCOBOL/commands.md` has a heading `zc390clg`, and `zcobol/demo/U.txt` calls that name. `bat/` and `bash/` have no script by that name. There is no `z390clg`.

Assembling with the zCobol `TRACE` option changes the load module and its offsets. Trace an already-built module with the debug script, and pass `sys390` with a leading `+`. `doc/contributing/contributing_zcobol.md` describes that case.
