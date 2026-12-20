---
name: z390-hlasm
description: >-
  Provides HLASM instruction and assembler definitions, complete instruction
  support, directory options, and assembly and linkage output. The z390 skill
  is the reference. Use when the user mentions HLASM, an optable, an
  instruction's result, complete support for an instruction, assembler
  character data, a directory option, or assembly and linkage output.
---

# z390 HLASM

The z390 skill is `.agents/skills/z390/SKILL.md` in the clone that contains this skill. That file is the reference. A personal copy is not the source. A copy in another checkout is not the source.

## Instruction and assembler definitions

When an IBM manual is needed and the chat does not already state where it is, obtain the location from z390-config. Do not ask that question in this skill. Pass the item name and the question below. The question does not suggest a path. Use the string z390-config returns. The copy on the local machine is the one to use. An older edition may no longer be on the IBM site. The latest edition applies.

- `book.Principles of Operation`, question `Where is the Principles of Operation on your machine?`
- `book.HLASM Language Reference`, question `Where is the HLASM Language Reference on your machine?`
- `book.HLASM Programmer's Guide`, question `Where is the HLASM Programmer's Guide on your machine?`

A manual that is not one of those three uses `book.` followed by the title, character for character, and the question `Where is the <title> on your machine?` The title in the item name is the title used for that book.

The result of an executed instruction is defined by IBM's Principles of Operation (PoP, as it is usually called). When an instruction's function or definition has changed over time, the optable in force selects the architecture level and therefore the edition. `tz390` uses that optable to decide which opcode definition is active.

Assembler behavior has its own authorities. The HLASM Language Reference defines the language. The HLASM Programmer's Guide clarifies how those rules are applied. A change to what the assembler accepts is judged against those books. A change to the effect of an executed instruction is judged against the Principles of Operation for the optable in force.

Assembler character data is EBCDIC unless the source asks for ASCII. A character constant produces EBCDIC. A built-in character function that returns a character produces EBCDIC. A byte above `X'7F'` is that unsigned byte in the character. Sign-extending it replaces the character. The ASCII option makes an ordinary `C'...'` constant ASCII. `C!...!` and `CE'...'` are EBCDIC even when that option is on. `C"..."` and `CA'...'` are ASCII regardless of the option. Those forms choose the ASCII side or the EBCDIC side. The code page in force supplies the bytes on the side they select.

The bytes on each side come from the `CODEPAGE` option. The default is `CODEPAGE(ISO-8859-1+IBM1047)`. `NOCODEPAGE` uses the built-in tables. A character constant maps the source character through the ASCII-to-EBCDIC table for the code page in force. `X2C` maps the unsigned hex byte through the EBCDIC-to-ASCII table for that code page. Under IBM1047, and on the usual EBCDIC pages that map the digits the same way, `X2C('F1')` is the character `'1'`. A different EBCDIC code page changes the byte stored for a character those pages do not share, including a byte above `X'7F'`.

The Principles of Operation describe the effects of each instruction on registers, memory, and the PSW. Those effects include the condition code, interruption codes, and any other status the instruction changes. The effects differ by instruction. They are the result. A test that checks the condition code an instruction sets, sets a different condition code first, so a code that was already set cannot pass.

An operation z390 does not fully implement leaves a named program interruption. The code and the test say which one. That interruption is the result.

An undefined instruction, and an instruction z390 does not implement, abends S0C1. `exec_pz390` sets `psw_check` and sets `psw_pic` to `psw_pic_oper` (`0x0c1`) before the opcode case. A case that completes clears `psw_check`. A case that leaves `psw_check` set abends S0C1.

A privileged instruction raises the privileged-operation interruption (`0C2`). `psw_pic_priv` is `0x0c2`. In problem state the case calls `set_psw_check(psw_pic_priv)`.

Where the Principles of Operation state that a special-operation exception occurs, the abend is S0D3. `psw_pic_spec_op` is `0x0d3`. The case clears `psw_check`, calls the setup for that instruction format, and calls `set_psw_check(psw_pic_spec_op)`. `TRAP2`, `SSAR`, `MSTA`, `TRAP4`, `STGSC`, and `LGSC` follow that pattern in `pz390`. A new case for a special-operation exception uses that same call.

## Complete instruction support

Complete support for an instruction requires four elements.

- **Definition.** In `tz390`, in the pertinent optable or optables. Optables are organized incrementally, by PoP release, and are ordered by the hex opcode of the instructions being defined. Optables are listed with the `LIST` suboption of the `optable` or `machine` option in effect.
- **Assembly.** In `az390` each implemented opcode has a branch on a switch statement that contains the code to assemble that instruction from source code.
- **Execution.** In `pz390` each implemented opcode has a branch on a switch statement that contains the code to execute that instruction.
- **Trace.** In trace mode, execution is traced. Each instruction is defined with a trace code that defines how the trace entry is formatted. The code for implementing each trace option must exist, or tracing will fail.

All opcode tables are currently complete and valid. For newer optables, the remaining support is largely lacking.

## Directory options

A directory option replaces the directories already set, unless the value starts with `+`. A leading `+` appends to the directories already set. Directories in one value are separated by `+`. The default macro directory is `mac`.

## Assembly and linkage output

| Phase | Primary output | Listing |
|-------|----------------|---------|
| Assembly | `.OBJ` (object code) | `.PRN` |
| Linkage | `.390` (load module) | `.LST` |

The step log is `.ERR`. The execution log is `.LOG`. A compare of either file is defined under Saved results.

### Listings and problem location

- **`.PRN`** - reports offsets within each CSECT or RSECT.
- **`.LST`** - reports the layout of all CSECTs/RSECTs in the final load module.

To pinpoint a problem location:

1. Use the load module's **`.LST`** file to find the relevant xSECT.
2. Use that program's **`.PRN`** file to find the statement.

If needed, use the **`mcall`** option to enrich the `.PRN` file with all macro entry/exit information.
