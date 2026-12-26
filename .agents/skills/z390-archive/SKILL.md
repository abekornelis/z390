---
name: z390-archive
description: >-
  Provides z390Archive repository context: the archive URL and the clone path.
  The z390 skill is the reference. Use when the user mentions z390Archive,
  archive, or the z390 archive. For the wider z390 assembler ecosystem, use
  `.agents/skills/z390/SKILL.md`.
---

# z390Archive

This file lives in the z390 clone. The z390Archive repo is https://github.com/z390development/z390Archive. For z390 clone layout, use `.agents/ARCHITECTURE.md`. For z390 assembler and build context, use `.agents/skills/z390/SKILL.md`.

`z390Archive` is a separate repository. Its role is historical and archived z390 material.

When the task needs the z390Archive clone, and the chat does not already contain that clone's path, obtain the path from z390-config. Do not ask that question in this skill. Pass the item name and the question below. The question does not suggest a path.

- `clone.z390Archive`, question `Where is the z390Archive clone on your machine?`

A task that needs `z390Archive` uses `clone.z390Archive`.

Use the string z390-config returns. Do not search parent directories, sibling folders, or the home directory, and do not invent a path.

After the path is known, resolve names inside that clone from that path. Do not treat those names as paths in a different clone.
