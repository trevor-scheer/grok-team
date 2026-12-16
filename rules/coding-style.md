# Coding style for implementors

## Comments

- Use comments rarely. A comment explains only what would surprise a reader of the code as it stands.
- Never comment what the code does. Make the code say it.
- Never comment on how the code changed or why it changed now (a dependency bump, a migration, an old behavior). That history goes in the commit message or PR description.
- A comment explaining a workaround is a smell. Fix the problem where it starts instead of adding a hack. If the source is out of scope (a third-party library, another team's code), raise it with Trevor in the queue rather than quietly adding the workaround. If he approves keeping it, a one-line comment linking the upstream issue is the only allowed workaround comment.
