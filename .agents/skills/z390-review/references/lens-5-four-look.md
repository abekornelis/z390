# Lens 5: Four-look search

This child reads `references/lens-5-four-look.md`. It does not read the skill files. Each look below is one query, except the caller look, which also runs the global and shared-record search named below. Report the first match, with path and line, or report none. Do not open a match into a further review. Do not run a query outside these four looks.

The branch point is the merge-base of the base branch and the change under review. The later commits are the commits on the base branch that are not ancestors of that merge-base. Look only at those later commits, and only in a file this change edits. Compare that file as this change leaves it with the same file on the base branch. This look fails when the change drops or overwrites a line that one of those later commits added or altered, including documentation and version text. A file this change does not edit is outside this look. A commit that is already an ancestor of the merge-base is outside this look. Report the first such line, with the path, the line, and the later commit.

Look for a test the change adds that duplicates a test already in the groovy collection. Two tests are duplicates when they exercise the same condition, the same inputs, or the same expected result, including when their source text differs. Name the existing test and its path.

The search must be limited to the collection of groovy scripts.

Judge overwriting, deleting, and duplicating of test cases from the groovy collection only. `.agents/skills/z390-rt/SKILL.md` records that the bat and bash collections duplicate that suite.

Search for callers only in program code and scripts. Do not search documentation. Search only when an exposed function, routine, or method has a change to its interface. The interface and the side effects are documented in the routine header. A change that leaves its routine's interface unaltered does not warrant a search for impact on callers. Check the paired script that must stay in step with the changed file. Name the file and the use that is now wrong.

Search for another use of a global variable, or of a record a routine reads, only when the file that holds the change holds program code or a script. Do not search a documentation file. Search that file's content, including its comments. The search runs when a new routine in that file modifies a global variable or reads a record, and when an existing routine in that file changes how it modifies a global variable or changes how it reads a record. Do not search for a use that reads back a record the routine wrote. Name the file and the use that is now wrong.

Check the program for a comparable issue that may have escaped notice. The program is the program code and scripts of the change under review. Report it with a precise source location: path within the repo, file, and line number.
