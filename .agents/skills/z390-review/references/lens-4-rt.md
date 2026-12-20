# Lens 4: Regression testing

There must be a test case proving the defect (before the code is changed) and proving the fix (after the code has been changed). The test case must be added to the groovy, bat, and bash frameworks. The test case must be set up to cause the test to fail if a regression ever occurs.

A change to the build suite does not require a test case. The z390 skill names that suite and records that the build is tested by running a build on GitHub, or locally, initiated by the user. A change to the z390 test suite in the groovy, bat, or bash variant does not require a test case. The test frameworks are validated only as needed, and only for the modification at hand. A missing test case for an exempt build-suite change or an exempt test-suite change does not fail this lens.

A zCICS test, including a sequential-terminal test, belongs in the groovy, bat, and bash frameworks. How a sequential terminal runs is in `doc/contributing/contribute_cics.md` and `doc/contributing/cics_regression_testing.md`. A zCICS test that is absent from one of the three frameworks fails this lens.

The groovy test must show which case failed. When the defect is reported by a message, the test must check that message text. When the defect shows up in an output file, the test must compare that file with a reference file, as the z390 skill defines a saved result. A test that checks only the return code fails this lens in those cases. A compare that treats a line the z390 skill excludes from the result as part of the result fails it too. Judge this on the groovy test only.

In each of the groovy, bat, and bash frameworks, a test that validates a warning or an error follows the z390 skill. A test that breaks that rule fails this lens.

A bash runner under `set -e` accepts an expected status as the z390 skill describes. A runner that lets `set -e` abort on that status fails this lens. The form's acceptance of a clean return is the limit the z390 skill records, and a review leaves that limit as it stands.

A groovy test that needs a later stage after a warning reckons with the temporary helper stop the z390 skill records. A test that expects a code other than the one that stop records fails this lens.

A test of a Java message the change adds or changes expects the return code the z390 skill pairs with that message's severity letter. A test of a message from other code expects the return code for that error in the z390 skill.

A groovy path follows the path rule in `.agents/skills/z390-rt/SKILL.md`. A path that breaks it fails this lens. Judge this on the groovy test.

A zCobol test uses the compile the z390 skill names. A test that omits that compile, or that replaces a directory the compile set, fails this lens. Judge the option list on the groovy test.

A test of an instruction checks the result the z390 skill states for that instruction. A test that breaks that rule fails this lens.

A test of a privileged instruction or a special-operation exception expects the abend the z390 skill names for that case. A test that expects another code fails this lens.

A change to an opcode table follows the opcode-table rules in the z390 skill. A supported `optable` or `machine` value with no case in that collection fails this lens. Dropping `zopcheck` from the instruction suite fails this lens. Judge the presence of the case on the groovy collection.

A test that depends on uninitialized storage, a test that loads above the 16MB line, and a high-load run follow the execution options in the z390 skill. A test that breaks one of those rules fails this lens. An existing test the change does not touch is left as it stands.

A test of a character constant or a built-in character function checks the character result the z390 skill names. A test that checks another result fails this lens.

The boundary between the LLM suite and the product regression suites is the paragraph in `.agents/skills/z390/SKILL.md` that begins `The LLM-based tooling under `.agents` has its own regression suite.` Follow that paragraph.

Product regression rules for the groovy suite, the bat and bash collections that duplicate that suite, and `.RT` files are in `.agents/skills/z390-rt/SKILL.md`. Follow that file for those rules.

An added file under `.agents` fails this lens when it is fixture data and the appropriate `fixtures.txt` could hold it as a section. The appropriate `fixtures.txt` is the one in the checks directory that data belongs to. A file that `.agents/skills/z390-llm/SKILL.md` keeps separate does not fail this lens.

An LLM-suite case follows the keep-and-drop rule in `.agents/skills/z390-llm/SKILL.md`. A leftover case whose condition a normal situation can no longer reach fails this lens. A new case whose only purpose is development of the skills, the scripts, or the files that go with them fails this lens. A fixture section or separate fixture file that no remaining case names fails this lens. When it is doubtful whether a case is still needed, stop for the parent. The parent asks the analyst.
