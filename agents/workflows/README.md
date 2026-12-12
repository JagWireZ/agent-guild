# workflows/

Longer sequences with human checkpoints — releasing, triaging incidents,
migrations. Unlike a skill, a workflow may pause for approval; say so explicitly
at each checkpoint. Name the roles involved and the artifact each one hands over,
so a context loss between steps is survivable.

## Format

```markdown
# <Process>

Roles: <role> → <role> → human → <role>

## 1. <Step> (<role>)

- Do: <action>
- Artifact: <what is handed on>
- Gate: none | human approval required for <action>

## Done when

<observable end state>
```

## Inspector independence

The agent that wrote a change never reviews it: if one agent holds several roles
on a task, Inspector is the one slot it cannot hold. A diff reviewed by its own
author is unreviewed, and the change is reported as such rather than approved.

## When an agent is blocked

Blocked means the next step needs a decision, a credential, or a permission the
agent does not have. The procedure is fixed (`docs/guardrails.md` §6):

1. Stop. Do not take a fourth run at a failing approach, and do not widen scope
   to route around the blocker.
2. Say what is blocked and what would unblock it.
3. Offer two options with a recommendation and the cost of each.
4. Wait.

The report goes in the task thread: the plan is the brief, the evidence is the
closing message.
