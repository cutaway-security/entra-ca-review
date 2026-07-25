# DISCOVERY_NOTES.md

Source-of-truth extraction from the background materials and the project intake.
Written 2026-07-25 during cutsec-init. Later phases formalize this; do not
overwrite it.

---

## Intake

Confirmed with the operator at init. Nothing here is inferred; the quick-start
path was not used.

**Inputs**

- A directory of Microsoft Entra ID Conditional Access policy exports, one JSON
  file per policy, flat (not nested).
- Read-only access to the tenant's Conditional Access configuration for the
  object-level review (named locations, authentication strengths, authentication
  contexts, custom controls).

**Outputs / deliverables**

- A single CSV, one policy per row, suitable for opening in Excel, saving as
  `.xlsx`, and annotating during an administrator interview.
- A documented assessment process the assessor follows before and after running
  the script.

**Audience / principals**

- Security assessors performing time-boxed Conditional Access reviews, typically
  for small teams.
- The administrators of the reviewed tenant, who are the interview counterparty
  and the recipients of the recommendations.

**Environment / constraints**

- Windows PowerShell 5.1 or PowerShell 7+. No modules required by the script
  itself. No network access. No tenant connection at analysis time.
- The assessment operates on sensitive tenant configuration. Client data never
  enters this repository.

**Definition of done**

- The project hosts the script and the method, and is publishable before the
  companion blog post is finalized.
- A reader who has never seen the tool can export policies, run the script, and
  begin a review from the README alone.

**Non-goals**

- No automated scoring, finding generation, or recommendations.
- No tenant connectivity or policy modification from this project.
- No policy-as-code lifecycle management.
- No modification of the script; it is final as delivered.
- No test suite.

---

## Goal as stated

From `background/entra-ca-audit.md`:

> "During a recent effort I was tasked with spending six hours reviewing an
> Entra Conditional Access implementation, identifying implementation issues, and
> making recommendations."

> "I immediately noticed that these policies are a consolidation of other
> objects, similar to a firewall configuration. That knowledge made me realize
> that I needed to understand the objects before I could start reviewing the
> policy configurations."

> "using the Entra admin center GUI to perform a manual review of the policies is
> a risk because it is difficult for a human to correlate all of the policy
> details."

## Principals

| Principal | Cares about |
|-----------|-------------|
| Assessor (time-boxed engagement) | Covering the full policy set within the hour budget; arriving at the administrator interview with specific, evidenced questions |
| Tenant administrators (small team) | Not adopting a new toolchain; understanding findings in a format they can act on |
| Leadership | Understanding that periodic review, time, and occasionally third-party help are required |

## Technical environment

- Microsoft Entra ID Conditional Access. Policy schema per the Microsoft Graph
  `conditionalAccessPolicy` resource.
- Object classes a policy composes: named locations, authentication strengths,
  authentication contexts, custom controls, users/groups/roles, applications.
- Export path: Microsoft Graph PowerShell (`Microsoft.Graph.Identity.SignIns`,
  `Get-MgIdentityConditionalAccessPolicy`, scope `Policy.Read.All`). The Entra
  admin center exposes a per-policy JSON definition in the policy blade, but the
  workflow is per-policy and inconsistently documented by Microsoft.
- Analysis path: offline PowerShell over exported JSON, output to CSV, then Excel.

## Explicit asks

- The README summarizes the blog post, documents the assessment process, and
  gives a simple how-to for the script.
- The README is written in a technical voice, not the blog's first-person voice.
- The README does not link to the blog post. The blog post will link here once
  finalized.

## Scope signals

In scope: the script as-is, the method, the README, the standard Cutaway artifact
set.

Out of scope: script changes, tests, fixtures, automation of GUID resolution,
finding generation.

## Embedded rules and logic

The assessment process from the blog, preserved as the object-then-policy ordering
in `README.md` (steps 1-6). The per-object question sets are reproduced from
`background/entra-ca-audit.md` and extended where the extension is factually
grounded (phishing-resistant strength; custom-control retirement path).

The blog's operating note is preserved: fixing configuration during a time-boxed
assessment is correct, not scope creep -- "Improving configurations is not
assessing a moving target. It is addressing implementation issues in real-time."

## Dependencies

None on other Cutaway projects. Conventions inherited from `cisco-asa-review` and
`paloalto-review` (offline PowerShell review tools, GPLv3, `main` +
transient `claude-dev` branch).

## Open questions

- **OQ-1** -- No synthetic example policy JSON ships with the project, so a new
  user cannot run the script without their own export. Deferred by intake decision
  ("nothing to test"); revisit if the blog post drives external users here.
- **OQ-2** -- GUID resolution is manual by design. If a future engagement makes
  that the bottleneck, a separate resolver script is the natural addition -- not a
  change to this one.

## References

- `background/entra-ca-audit.md` -- the blog post draft, complete.
- `Export-ConditionalAccessAudit.ps1` -- the script, lines 70-131 define the
  output column set.
- Microsoft Learn, [Custom controls in Microsoft Entra Conditional Access](https://learn.microsoft.com/en-us/entra/identity/conditional-access/controls)
- Microsoft Learn, [Migrate from custom controls to external MFA](https://learn.microsoft.com/en-us/entra/identity/conditional-access/how-to-migrate-custom-controls-external-mfa)
- Microsoft Learn, [Get-MgIdentityConditionalAccessPolicy](https://learn.microsoft.com/en-us/powershell/module/microsoft.graph.identity.signins/get-mgidentityconditionalaccesspolicy)
