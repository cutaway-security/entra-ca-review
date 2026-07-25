# VIBE_HISTORY.md

AI session-continuity memory. Claude writes and reads this file for continuity
across sessions; it is not a document you are expected to maintain by hand.
Newest entry first. Durable decisions and lessons accumulate here over the
project's lifetime.

---

## 2026-07-25 -- Project initialization from the blog post materials

**What landed**

```
CLAUDE.md
README.md
LICENSE
.gitignore
Export-ConditionalAccessAudit.ps1
background/entra-ca-audit.md
claude-dev/DISCOVERY_NOTES.md
claude-dev/VISION.md
claude-dev/REQUIREMENTS.md
claude-dev/SUCCESS_CRITERIA.md
claude-dev/ARCHITECTURE.md
claude-dev/PLAN.md
claude-dev/RESUME.md
claude-dev/TEST_ENVIRONMENT.md
claude-dev/VIBE_HISTORY.md
claude-dev/code-standards/powershell.md
```

**Durable decisions**

1. **Lightweight init.** No deep-research phase, no multi-AI validation passes.
   The project is one finished script plus documentation; there is no design space
   to validate and no build work to review. Targeted fact-checking replaced the
   research phase (see Lessons).

2. **The script is frozen at v1.0 and was imported unmodified.** It has produced
   the artifact used in a real assessment. The deviations from
   `code-standards/powershell.md` are known and accepted, not overlooked --
   itemized below.

3. **Flatten only. No analysis, scoring, or findings.** The information required
   to judge a Conditional Access policy is not in the policy: it depends on who
   the excluded principals are, what the business does, and what the
   administrators intended. A rules engine here would emit confident wrong
   findings, which cost more assessor time than no findings. The mechanical checks
   that *could* be automated are written down as assessor guidance in the README's
   "read for these first" list instead, and are the seed of a possible future
   separate analyzer.

4. **GUIDs stay unresolved.** Two reasons: resolution needs tenant connectivity,
   which breaks the offline property; and the manual lookup pass is where findings
   originate, because it forces the assessor to confirm what each referenced
   object is. A resolver, if ever built, is a separate script.

5. **The README is the product.** The script is 150 lines and does one thing. The
   assessment method -- objects before policies, the per-object question sets, the
   interpretation caveats -- is what makes the output useful. Future sessions
   should treat README changes as changes to the deliverable, not documentation
   chores.

6. **The repository publishes before the blog post, and does not link to it.**
   The post will link here once finalized. Do not add a blog link without
   direction.

7. **GPLv3**, inherited from `cisco-asa-review` and `paloalto-review`.

8. **`claude-dev` branch is deleted after the merge to `main`.** Operator decision:
   this project has no ongoing development stream to isolate.

**Lessons**

- *Microsoft does not document the Entra admin center's per-policy JSON export.*
  Third-party sources conflict on the UI labels ("Copy JSON", "Download") and one
  widely-cited source asserts portal export is impossible. Microsoft Learn
  documents only the import side ("Upload policy file"). The README therefore
  leads with the Graph PowerShell path, which is fully verifiable
  (`Microsoft.Graph.Identity.SignIns`, `Get-MgIdentityConditionalAccessPolicy`,
  scope `Policy.Read.All`, delegated or application), and describes the portal
  path generically. Tracked as OQ-3.

- *Custom controls are on a retirement path.* Deprecated in favor of external
  authentication methods (external MFA); creation and editing blocked from
  September 2026, end of life 2027. The blog post's custom-controls questions
  stand, but any custom control found in a policy is now a migration item as well
  as a review item. The README says so.

- *The blog post's `Export-ConditionalAccessAudit.psl` is a typo* for `.ps1`. Not
  corrected in `background/` -- that folder is the source record. Flagged here so
  the blog post is corrected before publication.

- *Two failure modes produce a wrong assessment rather than a visible error*, and
  both live outside the script:
  1. An incomplete export. The CSV looks complete; nothing signals the missing
     policies. Only reconciling the row count against the admin center policy
     count catches it. This is the most dangerous failure mode in the project and
     is why TSC-01 is an explicit gate.
  2. Misreading the `Allows*` columns. They derive from
     `authenticationStrength.allowedCombinations` only, so a policy requiring MFA
     via `builtInControls: ["mfa"]` reports `AllowsSMS = No` regardless of whether
     SMS is actually permitted by the tenant authentication methods policy.
  Both are addressed in the README and named as non-successes in
  `SUCCESS_CRITERIA.md` §4.

- *Known deviations from `code-standards/powershell.md`*, accepted under the
  freeze: no `[CmdletBinding()]`; `$Results +=` array accumulation rather than a
  typed list (quadratic, immaterial at policy counts in the tens); `Write-Host`
  for status rather than `Write-Warning`/`Write-Error` streams; no timestamp in
  the output filename, contrary to the Cutaway all-output-files rule -- the README
  works around this by using a timestamped filename in the documented invocation.
  Do not "fix" these without direction; the freeze is deliberate.

**Project context**

- Siblings: `cisco-asa-review` and `paloalto-review`. Same posture (offline,
  read-only PowerShell config review; GPLv3; `main` plus a transient `claude-dev`
  branch). Conventions inherited, not code. Those projects are analyzers with
  finding engines; this one deliberately is not, and the divergence is argued in
  `ARCHITECTURE.md` §2.
- Framework library: `/home/cutaway/Projects/claude_frameworks/`. `CLAUDE.md` base
  and `code-standards/powershell.md` taken from there.
- No `.ai-reviews/` content. The multi-AI passes were skipped by decision, not
  omitted by accident.

**Next session**

Published same day: `cutaway-security/entra-ca-review`, public, `main` only.

Two things are open. The blog post needs a link to the repository and the `.psl`
typo corrected before it publishes. And the Phase 1 acceptance gate is *not* met:
the README's export procedure is documented from Microsoft Learn, not from an
executed run, and nobody has walked the README end to end against a live tenant.
Execute it on the next engagement and correct what does not match. Do not report
Phase 1 closed before then.

Otherwise the project waits for a real engagement -- Phase 2 builds nothing
speculatively.
