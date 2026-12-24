# Sample 01 — Audit / Inventory

- **Shape:** "what exists, what's missing, what's broken"
- **Core blocks:** B1 B2 B3 B4 B5 B6 B8 B9 B11 B13
- **Often add:** B17 Environment · B24 Recency
- **Examples:** dev machine audit, dependency audit, infra inventory, API surface inventory,
  feature-flag cleanup, CI coverage audit.

**The failure mode this shape always has:** the model answers from memory instead of probing,
and reports what's *usually* there rather than what *is*.
The fix is: **probe for every item and show the probe**, and mark what you can't reach undetermined
instead of guessing.

---

## Short version

A shared Terraform folder, after an unpinned module replaced a load balancer.

```
Audit the Terraform in `infra/` — what is unpinned, unused, or has no owner.

Context: Three teams share `infra/`. Last month an unpinned module picked up a new major version
and replaced a load balancer. I care most about what can change without a commit, then about cost.
`infra/legacy-vpn/` is known to be dead. Leave it out.

Task: List every module, how its version is pinned, who owns it in `CODEOWNERS`, and which
environment uses it. Rank the gaps. This ends in a report.
Do not edit files or run `terraform`, because `init` downloads providers and `plan` can lock the
state that all three teams share.

Cite file:line for every claim; label what you recall but did not read.
Done when the report has a row for every folder that
`git ls-files 'infra/*.tf' | xargs -n1 dirname | sort -u` prints, except `infra/legacy-vpn/`, and
`git status --short` matches the start.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the context, the list in the task, and the command in the done line; keep the rest.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Audit <<REQUIRED: scope — this machine | this repo's dependencies | our cloud account |
our feature flags | our CI>> — what's missing and what's broken.

<context>
Scope: <<REQUIRED>>
What I'm optimizing for: <<REQUIRED: e.g. mainstream tooling other companies actually run in
  production, over niche picks>>
Me: <<REQUIRED: role>>, working across <<domains>>.

Bias every recommendation toward <<REQUIRED: the tie-breaker — widely adopted | lowest
  maintenance | already in our stack>>. If you list something niche, justify it in one line.
</context>

<task>
Inventory what's present, cross-check it against what's needed, and report the gaps.
This is a read-only audit that ends in a report.
Do not install, modify, or remove anything, because I decide what changes.
</task>

<phases>
Phase 1 — Inventory what IS there
  Actually probe. Don't guess and don't assume defaults.
  Cover at minimum: <<REQUIRED: seeded list by category. A floor, not a ceiling.>>
  Known probes: <<optional: exact commands — `brew list --formula`, `npm ls -g --depth=0`>>

  Also flag (second-order findings, separate from the raw list):
  - Present more than once — and which copy is actually in effect
  - Present but outdated, broken, unconfigured, or failing its own doctor/health check
  - Present but unused — nothing references it

  Report <<REQUIRED: conditioning variables — platform, versions, environment, tier, region>>,
  since recommendations depend on them.

Phase 2 — Cross-check against what's actually needed
  Look in both:
    a. Machine-readable sources: <<manifests, lockfiles, IaC, CI configs>>
    b. <<REQUIRED if true: prose sources — design docs, ADRs, specs. Say so explicitly:
       "some services are only described in docs so far; what they need is in markdown, not
       manifests.">>

  Table: | Item | Declared where (file) | Expected | Found | Status |
  Expected and Found hold <<REQUIRED: what you compare — version | setting | owner | on/off state>>.
  Status is one of: ok | missing | mismatch | broken | undetermined

Phase 3 — Gaps and recommendations
  Grouped by: <<REQUIRED: your categories>>

  | Item | What it's for (1 line) | Category | Action | Exact command, edit, or URL | Priority |

  Action must be one of: <<REQUIRED: closed enum for your scope — e.g. install | upgrade |
    remove | reconfigure | add a CI job | delete the flag>>
  A command must be runnable as written. When there's no CLI path, give the edit or a direct URL.
  Priority is one of:
    P0 blocking    — something I already have needs it
    P1 core        — standard kit for my stated scope
    P2 nice-to-have

  Where a managed route (a version manager, IaC, shared config) beats a one-off fix, recommend it
  and say why.
  Flag anything needing a paid license, an account, elevated privileges, or special access.
</phases>

<output>
1. Summary — <<conditioning variables>>, counts of present vs missing, and the 5 to do first.
2. Already covered — compact list, so I don't redo work.
3. Conflicts / cleanup — duplicates, shadowed copies, outdated or broken.
4. Phase 2 table.
5. Phase 3 tables.
6. Copy-paste block — group the P0 and P1 actions that can be scripted into a few lines. List
   manual and GUI steps separately as a numbered checklist. Present it for me to run; do not execute.
7. Not covered — one line each, with the probe I can run myself.
</output>

<done>
Deliverable
- [ ] Every category in Phase 1's minimum list has a result, or a line in section 7
- [ ] No command from the Phase 3 tables or section 6 was run
- [ ] If the scope is a repo: `git status --short`, run last, matches the start
Evidence
- [ ] Every "Found" value in the Phase 2 table matches the output of a probe run in this session
- [ ] Section 1's missing count equals the number of Phase 2 rows with status missing
Honest record
- [ ] What you couldn't probe is marked undetermined, with the probe to run in section 7
</done>

<rules>
If you can't determine whether something is present, say "undetermined" and show the probe you
tried, rather than assuming either way.
If you're blocked on one category, finish every other category in full. List the blocked one in
section 7, with why and what you tried.
Reminder: nothing gets installed, changed, or removed. Section 6 is for me to run, not you.
</rules>
```
