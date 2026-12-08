# workflows/

Longer sequences with human checkpoints — releasing, triaging incidents,
performing migrations. Unlike `skills/`, a workflow may pause and require
approval before continuing; say so explicitly at each checkpoint.

A workflow names the roles involved and the artifact each one hands over, so a
context loss between steps is survivable.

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

Nothing recorded yet.
