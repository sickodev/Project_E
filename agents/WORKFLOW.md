# Workflow Reference

## Shared rules

- Read `AGENTS.md`, `PRODUCT.md`, `DESIGN.md`, and `STORIES.md` first.
- One story = one branch = one worktree = one PR. Never touch `main`.
- Stay in your role. If task needs another role, set the label and stop.
- Be concise. Stop and ask me when unsure.

## Flow

```text
orchestrator → architect → (needs-art) designer → qa → dev → review → owner merge → clean
```

The orchestrator selects an unblocked Ready story and worktree. The architect writes its plan, QA commits the red tests, DEV implements to green, and the architect/QA review the PR. The project owner merges. The orchestrator then cleans up the worktree and selects the next story.

The Designer step runs after the Architect and before QA only when the story has the `needs-art` label. Otherwise QA follows the Architect directly.

## Labels

| Label | Meaning | Set by |
| --- | --- | --- |
| `needs-arch` | Needs an architecture note | Orchestrator |
| `needs-art` | Story requires a designed or built art asset | Architect or Orchestrator |
| `needs-tests` | Needs tests or QA attention | Architect or DEV |
| `needs-dev` | Tests are ready; implementation is next | QA |
| `needs-review` | Implementation is pushed and ready for review | DEV |
| `ready-to-merge` | Review is complete and PR is ready for owner merge | Architect or QA |
| `blocked` | Work cannot proceed due to a dependency or unresolved issue | Any role; notify orchestrator |

## Handoff rule

When finishing, set the next label and post one comment stating what is done and what happens next. If blocked, set `blocked` and report the blocker instead.

## Domains and ownership

| Domain | Owned folders |
| --- | --- |
| designer | `client/src/vehicle/model`, `client/public/models`, `design/` |
| map | `client/src/world`, `client/public/map` |
| vehicle | `client/src/vehicle` |
| economy | `client/src/economy` |
| race | `client/src/race` |
| net | `server/`, `client/src/net` |
| qa | `e2e/` |
| infra | Dockerfiles, `docker-compose.yml`, `.github/` |

## Role prompts

- Orchestrator: “You are the Orchestrator. Read `agents/ORCHESTRATOR.md`.”
- Architect: “You are the Architect for <story>. Read `agents/ARCHITECT.md`.”
- Designer: “You are the Designer for <story>. Read `agents/DESIGNER.md`.”
- QA: “You are the QA agent for <story>. Read `agents/QA.md`.”
- Developer: “You are the DEV agent for <story>. Read `agents/DEV.md`.”
- Workflow reference: “Read `agents/WORKFLOW.md` for role handoffs and labels.”
