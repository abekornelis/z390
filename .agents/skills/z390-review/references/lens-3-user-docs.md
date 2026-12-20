# Lens 3: Documentation in the doc folder

Any change that changes described behaviour must be accompanied by a corresponding update of the documentation in the `doc` folder of the repo. Lagging or otherwise incorrect documentation is not acceptable.

A new or moved page must be linked from the existing manual and from the site navigation. A newly published Javadoc root must have a site-menu entry. A path in that navigation must match the case of the directory it names.

The page to update is the one the z390 skill's Documentation section names for that area. Doc prose follows `doc/contributing/contribute_docs.md`. A product name uses a lowercase `z` and capitalized `COBOL`, `VSAM`, `CICS`, or `SORT`. A tool or script name is lowercase.

A changed line in the doc folder that contains a word the Terminology section sets aside fails this lens. That includes a line the change adds, and a line the change edits and leaves the word on. A set-aside word on a line the change does not touch is left as it stands.

A Java message the change adds, changes, or removes is recorded as the z390 skill describes. A change that leaves the inventory behind fails this lens. User documentation of the `zvsam` option follows the z390 skill. A page that breaks that rule fails this lens.
