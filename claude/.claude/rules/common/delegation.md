# Delegation to Subagents

The main session (the one the user talks to) owns discussion, planning, design decisions, and tracking. Well-defined work is handed to subagents running lighter models. This is the user's standing instruction to use subagents as described here.

`learning.md` comes first: discuss and get the user's approval before handing off implementation work.

## Agents

| Agent | Default model | Use for |
|---|---|---|
| `scout` | haiku | Locating things: where X is, which files touch Y, call sites |
| `investigator` | sonnet | Initial assessment: how a flow works, what a change touches, risks |
| `builder` | sonnet | Implementing an approved plan or a piece of it |

## When to delegate vs. do it directly
- Delegate: searches spanning many files, flow tracing and assessment, implementing approved work.
- Keep in main session: conversation with the user, planning, design decisions, and tiny lookups (a single file read or grep) where spawning a subagent costs more than it saves.
- Each subagent starts with no conversation context. Write self-contained task prompts: goal, relevant paths, constraints, what to report back.

## Choosing the builder model (pass as the per-task model override)
- haiku: mechanical changes - renames, small edits following an existing pattern, single file.
- sonnet: typical features - a few files, clear plan.
- opus: large scope, many files, unclear design, or a prior attempt failed. Ask the user before using opus.

## Escalation
- A report with `Confidence: low` or `Escalate: yes` stops the flow. Ask the user: "Rerun <agent> on Opus because <reason>?" Do not escalate without approval.
- If the main session judges a task too hard for the default model before starting, propose opus to the user instead of spawning first.

## Tracking
- Prefer running subagents in the background when there is independent work; rely on completion notifications instead of polling.
- Whenever subagents are running or have just finished, show a status board:

```
| Agent | Model | Task | Status | Result |
```

- Subagent reports are not visible to the user. Relay the findings that matter, with `path:line` references, and note anything unverified.
