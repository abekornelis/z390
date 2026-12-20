---
name: z390-cics
description: >-
  Provides zCics DFHRESP and DFHVALUE resolution and the zCICS documentation
  pointer. The z390 skill is the reference. Use when the user mentions zCics,
  cics, DFHRESP, or DFHVALUE.
---

# z390 CICS

The z390 skill is `.agents/skills/z390/SKILL.md` in the clone that contains this skill. That file is the reference. A personal copy is not the source. A copy in another checkout is not the source.

## DFHRESP / DFHVALUE resolution

How `DFHRESP(...)` and `DFHVALUE(...)` resolve depends on the language path:

### Assembler (HLASM / `az390`)

- **Not** a macro or copy member. There is no `DFHRESP.MAC` / `COPY` for this in the normal assembler path.
- `az390` rewrites `DFHRESP(name)` (and similarly `DFHVALUE(name)`) in expressions to a fixed literal such as `=F'0'` (RPI 626 and later RPIs adding codes).
- Lookup tables live in `src/az390.java` (`dfhresp_type` / `dfhresp_lit`, and the DFHVALUE equivalents). Substitution happens in `calc_lit_or_exp()`.
- Therefore `.PRN` / `.STA` typically show the source text still as `DFHRESP(...)` but do **not** list a DFHRESP macro/copy; object code uses the literal pool.
- Programs like `rt/test/TESTCIC1.MLC` exercise these built-in substitutions and do not need `sysmac(cics+...)`.
- `doc/user_guide/zCICS/zcics_intro.md` attributes this rewrite to mz390. The rewrite is in `az390`.

### zCobol

- DFHRESP values are handled in the zCobol macro/copy layer (e.g. `zcobol/mac/ZC_CALC.MAC` with `&DFHRESP_*` globals, and related copy members such as `zcobol/cpy/ZC_DFHRESP.CPY`), not via the `az390` expression rewrite used by pure assembler.

### Practical tip

- Missing DFHRESP in maclib listings is expected for assembler. To change or add a response code for assembler programs, update the tables in `az390.java` (and keep TESTCIC1 / related tests in sync). For COBOL, update the zCobol DFHRESP tables instead.

## Documentation

- zCICS behavior: the markdown guides under `doc/user_guide/zCICS/`. `doc/user_guide/zCICS/index.md` links several of those topics to PDFs on www.z390.org. Use the markdown files. Sequential-terminal operation: `doc/contributing/contribute_cics.md` and `doc/contributing/cics_regression_testing.md`.
