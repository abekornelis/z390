# Lens 2: Programmer and maintenance documentation

All changed code must be adequately provisioned with maintenance documentation.

A Java variable follows the Java comments rule in the z390 skill. A missing Javadoc, or a placeholder Javadoc, that the change leaves on a variable that rule requires to be commented fails this lens. A Java variable the change does not add, and does not use on a modified line, is left as it stands.

The build runs the linter configured by `src/checkstyle.xml`. This lens does not repeat that check.

A Java comment follows the Java comments rule in the z390 skill. A comment that breaks it fails this lens.

A comment the change adds or edits follows the comment rule in the z390 skill. A comment that is incomplete, incorrect, or out of date, or that does not match the code it documents, fails this lens. A comment the change does not touch does not fail for this rule.

A new or changed routine that lacks the header comment in the z390 skill fails this lens. A routine is the unit that skill defines, including a trap and a try construct when that skill counts the construct as a routine. A new or changed block in a large routine that lacks the leading comment fails this lens. A new or changed data area that lacks the header stating the function of the data fails this lens. A new or changed script variable that has no comment at its declaration and none in the header of the routine where it is used fails this lens. A routine, a block, a data area, or a script variable the change does not touch does not fail for this rule. A groovy routine is judged as a script. A Javadoc header on groovy, or a maintenance log on groovy, fails this lens.

A changed line that contains a word the Terminology section sets aside fails this lens. That includes a line the change adds, and a line the change edits and leaves the word on. A set-aside word on a line the change does not touch is left as it stands.
