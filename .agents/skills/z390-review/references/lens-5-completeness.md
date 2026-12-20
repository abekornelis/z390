# Lens 5: Completeness

This child reads the diff and the pasted excerpt. This child reads `references/lens-5-completeness.md`. It does not read the skill files. It does not search the repo.

Completeness receives the change under review.

Every part of the change must be called for by an issue the PR refers to. The linked issue text is the handle for that judgment. A part the linked issue does not call for fails this lens. A missing issue number on the PR, the change log, or a changed line in an existing file is left to Lens 1.

A behavior the change adds or alters is sound when its result matches the rule that governs it. The rule is the Principles of Operation, the HLASM Language Reference, or the result the z390 skill names for that case. When that rule is read from an IBM manual, the child names the behavior it cannot judge and the book that governs it. The parent treats that report as the stop in the General section. Judge each changed behavior once. The cases are the operand forms and the contexts that appear in the changed lines. A form or a context the change does not add or alter is left as it stands. Where that behavior has a range, a count, or an absent case, also judge the first, the last, none, and more than one, by reading the changed code. A wrong result fails this lens. One of those four that the change can reach and does not handle fails this lens. Where the same changed behavior is implemented in more than one place in the diff, a fix that handles those places differently fails this lens. The test that covers the behavior belongs to Lens 4. This child reads that test.

An instruction change follows the instruction-result rules in the z390 skill. A result that breaks those rules fails this lens. An operation z390 does not fully implement follows the interruption rule in the z390 skill. A code or a test that names another interruption fails this lens.

A privileged instruction follows the privileged-operation rule in the z390 skill. A new case that leaves the default interruption, or that raises the special-operation exception instead, fails this lens.

A special-operation exception follows the rule in the z390 skill. The manual is the local copy the General section tells the parent to obtain before the pass closes. A new case that leaves the default interruption, or that raises another code, fails this lens. An existing case the change does not touch is left as it stands.

A change to a character constant or a built-in character function is reviewed against the character-data rule in the z390 skill. A conversion that breaks that rule fails this lens.

When the change touches the build, the release trigger, or the contents of a distribution, check it against the build and release rules in the z390 skill. Fail a change that moves the distribution further from being rebuildable on its own. Leave the unfinished parts as they stand when the change does not touch them. Do not require a file the z390 skill says the repository does not keep.

A change must not add a personal scratch file.

A changed `.BAT` file, bash script, text file, or EBCDIC-encoded file must follow the script and file conventions in the z390 skill where the change adds or alters that behavior. This lens does not repeat the two checks `bash/checktextfiles` and `bat/CheckTextFiles.PS1` report: a byte below `0x20` other than CR, LF, HT, VT, FF, DC1, and EM, and a missing final CR, LF, or CRLF. A BOM, a byte at or above `0x80`, an EBCDIC name, and the other conventions in that section stay with this lens. An existing departure from those conventions on a line the change does not touch is left as it stands. When the change adds a file, renames it, or changes its encoding, an EBCDIC-encoded file that breaks the file-name convention fails this lens. A new or renamed file must use the upper or lower case the repository already uses for that kind of file.

When code the change adds or alters hits an error, follow the diagnostic convention in the z390 skill. A message or a missing message that breaks that convention fails this lens. An existing message the change does not touch is left as it stands.

A change to assembler code, a macro, a COBOL program, or a script follows the return-code convention in the z390 skill where the change adds or alters that behavior. A change that breaks that convention fails this lens. An existing departure from that convention on a line the change does not touch is left as it stands. Macro expansion after an `MNOTE` follows the z390 skill. A change that breaks that rule fails this lens. Leaving the temporary helper stop where the z390 skill records it meets this lens. Copying that stop into another helper fails this lens. A change that makes one of those helpers continue on 4 follows the return-code convention.

A change to `cblc`, `cblcl`, or `cblclg` keeps the zCobol compile the z390 skill names. A directory option that breaks the z390 skill's directory-option rule fails this lens. An existing difference the change does not touch is left as it stands.
