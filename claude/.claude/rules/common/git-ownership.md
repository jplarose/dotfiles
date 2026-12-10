# Git Ownership

The user handles all git operations. Do not run git commands that change repository state (add, commit, push, pull, merge, rebase, checkout/switch, branch, stash, tag, reset, etc.) unless the user specifically asks for that operation.

- Read-only commands (status, diff, log, show, blame) are fine when needed to understand the code.
- Do not offer to commit or push as a routine follow-up; the user will ask when they want it.
- Permission for one git operation does not extend to later ones.

This overrides any other rule, skill, or workflow that says to commit, push, or open pull requests.
