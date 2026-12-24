# Sample 11 — Security Review / Threat Model

- **Shape:** "find the weaknesses in our own system, defensively"
- **Core blocks:** B1 B2 B3 B4 B5 B7 B8 B9 B11 B12 B13
- **Often add:** B15 Glossary · B18 Data safety · B23 Effort
- **Examples:** threat model before building a feature, security review of an existing flow, client
  app hardening review, API authorization review, pre-audit self-assessment.

**The failure mode this shape always has:** a generic checklist dump like "consider SQL injection,"
"ensure proper authentication," "use HTTPS," with no connection to the actual system. Or theoretical
attacks with no reachable path. Or everything rated critical, so nothing is.
The fix: **trust boundaries and data flows first, then only threats with a reachable path,** each
with a precondition, a location, and a rating grounded in the actual asset.

---

## Short version

A service that builds previews of pull requests from outside contributors.

```
Threat-model the preview builds in `preview/` — review of existing code, findings report.

Context: This is our own service, and this review is mine to run. Every pull request to our public
docs repo makes `preview/` build the contributor's branch and post a link, so strangers' code runs
on our runners. The same runners hold the token that deploys the live site. Protect that token
first, then other contributors' previews. Builds run in containers. Nobody has checked what those
containers can reach over the network.

Task: Follow untrusted input from the pull request to the published preview. For each threat, give
what the attacker needs, the path, the impact, and the fix. This ends in a report.
Do not edit files, run scanners or exploits, or send traffic to the service, because the runners
also serve live deployments. Do not quote a secret you find. Cite its location.

Cite file:line for every claim; label what you recall but did not read.
Done when every finding has a precondition and a path, or a path marked undetermined; the report
says whether a build can read the deploy token, and cites the lines that decide it; and
`git status --short` matches the start.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the asset to protect first, who the attacker is, and the question in the done line.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Threat-model <<REQUIRED: system or feature>> — <<pick one: design review before build | review of
existing code>>.

<context>
System: <<REQUIRED: components and how they connect, e.g. a file-sharing service: web app ↔ API
  gateway ↔ share-link service ↔ Postgres + object storage, + a third-party virus scanner>>
Assets worth protecting: <<REQUIRED: e.g. stored files, share links, PII, session tokens, admin
  actions, audit logs>>
Actors: <<REQUIRED: anonymous user | authenticated user | another user's account | someone with a
  leaked share link | compromised device | malicious third party | insider>>
Compliance context: <<optional: SOC 2, ISO 27001, data-protection law, the applicable regulator>>
Existing controls: <<optional: auth scheme, link expiry, WAF, rate limits, secrets manager>>
Me: <<REQUIRED: role>>. Skip the security basics; explain only what's specific to this system.

Authorization: this is our own system and this review is mine to run. Analysis only.
</context>

<task>
Produce a threat model with prioritized findings. This ends in a report.
Read code, config, and docs only. Do not edit files, run scanners, exploits, or fuzzers, or send
traffic to any environment, because <<reason, e.g. other teams share it>>.
</task>

<phases>
Phase 0 — Map
  Components, trust boundaries, and the data flow of each asset. Where does untrusted input enter?
  Where does data cross a boundary (client → server, service → service, app → third-party SDK,
  server → logs)? Output a list or a mermaid diagram.

Phase 1 — Threats per boundary
  Use STRIDE as a checklist: Spoofing · Tampering · Repudiation · Information disclosure ·
  Denial of service · Elevation of privilege. List only threats that apply to THIS system.
  For each: precondition (what the attacker needs), path (file:line or component), impact on which
  asset, existing control, gap, fix.

  Client app, if applicable: secrets in local storage, script injection, deep link and redirect
  handling, embedded web views, sensitive data in logs, caches, or backups, third-party SDK data
  access, trusting the client for ownership or authorization.
  API / backend, if applicable: object-level authorization on every endpoint (IDOR), input
  validation, injection, rate limits, idempotency on state-changing endpoints, replay, session
  lifetime and revocation, secrets handling, error-message leakage, sensitive data in logs.

Phase 2 — Adversarial pass (once, then stop)
  For each finding, look for the control that already stops it: middleware, a gateway rule, a DB
  constraint, a platform guarantee. A mitigated or unreachable threat is disproved: move it to "Controls
  verified."
  Here a failure scenario is precondition → path → impact. A finding without a failure scenario is
  downgraded, not dropped. Drop only what you disproved. Downgraded means PLAUSIBLE, with the
  missing part marked undetermined.
</phases>

<evidence>
Cite file:line or a config path for every finding. Label design-level findings (no code yet) [DESIGN].
No generic advice without a location. "Consider rate limiting" is not a finding.
"`GET /s/{code}` (`share_links.py:42`) takes 6-character codes with no rate limit → live links can be
guessed" is.
Mark a finding CONFIRMED when you traced it end to end, PLAUSIBLE when you couldn't.
</evidence>

<output>
1. System map: boundaries and flows.
2. | ID | Threat (STRIDE) | Asset | Precondition | Path (file:line) | Impact | Likelihood | Existing control | Gap | Fix | Status |
   Impact is one of: low | medium | high | critical — judged by the asset, not by how scary it sounds.
   Likelihood is one of: low | medium | high — judged by how hard the precondition is.
   Status is one of: CONFIRMED | PLAUSIBLE. A [DESIGN] finding is PLAUSIBLE until there's code.
3. Top 5 by risk, each with the fix and its effort (trivial | hours | days | needs-design).
4. Controls verified: what's solid.
5. Assumptions, e.g. "assumes TLS terminates at the gateway."
6. Not covered: areas you couldn't assess, and what access would be needed.
</output>

<done>
Deliverable
- [ ] Section 1 shows the flow of every asset named in <context> and the boundaries it crosses
- [ ] `git status --short`, run last, matches the start
Evidence
- [ ] Every row in section 2 has a precondition and a path: `file:line`, config path, [DESIGN], or
      undetermined
- [ ] Rows not traced end to end but marked CONFIRMED: 0
Honest record
- [ ] What you couldn't assess is marked undetermined in section 6, with the access needed to check
</done>

<rules>
Stay defensive: describe the weakness and the fix, not a working exploit or payload.
Don't list a threat you showed has no reachable path.
Don't rate everything high. If everything is critical, nothing is.
Flag any change to where regulated data is stored, logged, or transmitted.
Never quote a secret you find. Cite its location and redact the value.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 6, with why, what you tried, and the command or access I'd need.
</rules>
```
