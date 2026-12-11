# Reporting a crew bug, and contributing back

A host cannot patch the crew in place, and should not try: `agent-guild/` is
vendor content, a local edit is lost on the next pin move, and a dirty pin makes
an upgrade a merge instead of a checkout. There are three legitimate ways to
change crew behavior, and they differ by who the change is for.

## 1. You need different behavior for one project: use the overlay

Put the replacement in `crew-local/` at the crew's relative path and name it in
`guild.conf`:

```
my-project/
├── guild.conf                                  # roles=… security, skills.security=hipaa-review
└── crew-local/
    └── agents/
        ├── roles/security.md
        └── skills/hipaa-review.md
```

- A role or skill present in both trees resolves to the overlay.
- An overlay skill keeps the machine-readable header its catalog requires
  ([`crew-config.md`](./crew-config.md) § Skill headers); the `crew` check
  validates it exactly like a crew file.
- `crew-local/` never has to exist, and nothing is auto-loaded from it: the
  config names what is staffed.

A skill that proves useful to more than one host does not belong in the overlay.
It belongs upstream — that is the next section.

## 2. The crew is wrong: report it

A bug is behavior that is wrong for every host: a check that cannot see a
toolchain it claims to support, a role whose instructions send an agent to the
wrong file, an installer that overwrites a file, a policy that contradicts
another policy.

Report it with:

- the pinned version — the output of `git -C agent-guild describe --tags`, or
  the `crew_version` from `guild.conf`,
- the exact command you ran, and its full output,
- the smallest reproduction you can build, and what you expected instead,
- what you did as a workaround, if anything.

Do not include secrets, host data, or a real customer name in a report. A
minimal synthetic repro is enough.

Until it is fixed, the overlay (above) is the supported workaround. Do not carry
a patch to the crew folder: the next pin move silently reverts it.

## 3. The change is useful to every host: contribute it upstream

1. Fork the crew repository, or work in a checkout of it.
2. Make the change on `agent/<role>/<task>`, never on the default branch
   ([`conventions.md`](./conventions.md)).
3. Run `./scripts/verify.sh`. A change to a check needs a case in
   `scripts/selftest.sh` that fails without the change; a change to a rule needs
   its enforcement level updated in [`guardrails.md`](./guardrails.md).
4. Add or update the decision record when the change would be expensive to
   reverse ([`decisions/0001`](./decisions/0001-record-decisions.md)), and index
   it.
5. Open a pull request with one line of intent, the commands you ran, and their
   exit statuses. One logical change per pull request.

The project's own contract — commit style, scope, human gates — is
[`CREW.md`](../CREW.md). Nothing in a host project is needed to contribute: the
crew's checks never read a host.

## What a host never does

- Edit, move, or delete files inside `agent-guild/`, including
  `docs/template-history/`.
- Point the pin at a fork and call it an upgrade without recording why.
- Patch a check locally instead of reporting it.
