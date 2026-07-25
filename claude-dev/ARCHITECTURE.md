# ARCHITECTURE.md

**Author**: Don C. Weber, Cutaway Security, LLC
**Date**: 2026-07-25
**Status**: Adopted, v1.0
**Companion docs**: VISION.md, REQUIREMENTS.md, SUCCESS_CRITERIA.md, PLAN.md

## §1 The shape of the system

Most security tooling in this space is an analyzer: it ingests configuration,
applies rules, and emits findings. This is not that. It is a *legibility*
transform sitting inside a documented human process. The system's output is a
spreadsheet an assessor reads, not a report a tool writes.

That framing determines everything below. The script is deliberately small, has no
opinions, and is frozen. The intelligence lives in `README.md` -- the ordering of
the assessment steps, the questions asked of each object class, and the caveats
that keep an assessor from misreading the CSV.

```mermaid
flowchart LR
    A[Entra tenant] -->|Graph PowerShell, Policy.Read.All| B[Policy JSON files]
    B --> C[Export-ConditionalAccessAudit.ps1]
    C --> D[Audit CSV]
    D --> E[Excel xlsx working copy]
    E --> F[Administrator interview]
    G[Object review, README steps 1-4] --> F
    F --> H[Assessment findings]
```

The object review path and the policy review path converge at the interview. That
convergence is the method; the script only accelerates the lower branch.

## §2 Decision: flatten to CSV rather than analyze

**Decision.** The tool converts policy JSON to a wide CSV and stops.

**Alternative considered.** A rules engine that scores policies and emits findings,
in the shape of the ASA and PAN-OS review tools already in the Cutaway portfolio.

**Why flattening.** First, the inputs required to judge a Conditional Access
policy are not in the policy. Whether excluding a group is acceptable depends on
who is in it, what the business does, and what the administrators intended. A
rules engine would produce confident findings from insufficient data, and a
confident wrong finding costs more assessor time than no finding at all.

Second, the actual bottleneck is comprehension, not evaluation. An assessor
reading the Entra admin center cannot hold twenty policies' includes, excludes,
conditions, and grant controls in working memory simultaneously. That is a
presentation problem, and a sortable table solves it completely.

**How it could be wrong.** A meaningful subset of findings is context-free --
disabled policies, legacy client app types, SMS in a privileged authentication
strength. Those could be flagged mechanically with no risk of a wrong call.

**Mitigation.** Those checks are written down as assessor guidance in the README's
"read for these first" list rather than discarded. If that list stabilizes across
engagements, it graduates to a separate analyzer script (REQUIREMENTS.md AR-02).
It does not graduate into this script.

## §3 Decision: CSV as the interchange format

**Decision.** Output a single UTF-8 CSV, one policy per row, no type header.

**Alternative considered.** Markdown or HTML report, matching the ASA and PAN-OS
tools' client-deliverable format.

**Why CSV.** The output is a working surface, not a deliverable. The assessor
sorts on `HasUserExclusions` to isolate the exclusion set, filters `State` to find
policies that are not enforcing, and adds columns for resolved GUIDs and review
notes. A rendered report supports none of that.

The interview is the second reason. Walking administrators through a spreadsheet
row by row, annotating as they explain, is a workflow they already understand.
Excel is the lowest-friction tool in any organization this method targets.

**How it could be wrong.** CSV loses structure. A policy with deeply nested
conditions is squashed into delimited strings, and reconstruction requires going
back to the JSON.

**Mitigation.** `SourceFile` on every row makes that round trip trivial, and the
README states explicitly that the CSV is a view rather than the source of truth.
The JSON export is retained throughout the engagement.

## §4 Decision: semicolon-joined multi-value fields

**Decision.** Collapse arrays (`includeUsers`, `excludeGroups`, `clientAppTypes`,
and the rest) into single cells joined with `;`.

**Alternative considered.** One row per policy-value combination, normalizing the
table.

**Why joining.** One policy per row is what makes the CSV comparable across
policies. Normalizing multiplies row count by the array cardinality and destroys
the at-a-glance comparison that motivated the format. The comma is already the
field delimiter, so the semicolon is the natural separator and survives Excel's
import without quoting games.

**How it could be wrong.** A policy referencing fifty groups produces an unreadable
cell.

**Mitigation.** The derived boolean-style columns exist precisely for this: an
assessor filters on `HasUserExclusions` rather than reading the exclusion cell,
then opens the JSON for the policies that matter. Excel text-to-columns handles
the rest when it is genuinely needed.

## §5 Decision: GUIDs are not resolved

**Decision.** Emit object references exactly as they appear in the export.

**Alternative considered.** Resolve GUIDs to display names via
`Get-MgUser` / `Get-MgGroup` / `Get-MgServicePrincipal` during the transform.

**Why not resolve.** Resolution would require tenant connectivity, which
contradicts the offline design in §7 and turns a transform anyone can run on any
workstation into a tool requiring credentials and Graph modules.

More importantly, the manual resolution pass has assessment value. Looking up each
GUID forces the assessor to confirm what the object actually is, and that is where
"why is that group excluded from the MFA policy?" originates. An assessor handed
resolved names skims them.

**How it could be wrong.** At high GUID counts this is toil that crowds out
analysis.

**Mitigation.** A separate resolver script, run as a second pass after a manual
first pass, is the documented escape hatch (REQUIREMENTS.md §11). It stays
separate so the flattener remains offline.

## §6 Decision: the script is frozen

**Decision.** `Export-ConditionalAccessAudit.ps1` ships as delivered and is not
modified. Operator decision at project init.

**Alternative considered.** Align it fully with
`claude-dev/code-standards/powershell.md` -- add `[CmdletBinding()]`, replace
`$Results +=` with a `List[PSCustomObject]`, add a timestamp to the default output
filename.

**Why freeze.** The script has processed a real tenant's policy set and produced
the artifact used in a real assessment. Its behavior is known. Every proposed
change is cosmetic or an efficiency gain that is immaterial at Conditional Access
policy counts -- typically tens of policies, where quadratic array growth is
unmeasurable.

Freezing also protects the column contract. The README's column table is the only
documentation of the output shape, and drift between them is the most likely way
this project degrades (REQUIREMENTS.md MR-02).

**How it could be wrong.** Frozen code rots. The Conditional Access schema gains
fields, and the flattener silently omits them.

**Mitigation.** The README names the omissions explicitly rather than implying
completeness, and instructs the assessor to consult the JSON for any policy where
the CSV raises a question. Schema expansion is a scoped future change that lifts
the freeze deliberately (REQUIREMENTS.md TR-03).

## §7 Decision: offline, read-only, no modules

**Decision.** The script takes files in and writes a file out. No authentication,
no network, no dependencies beyond a stock PowerShell host.

**Alternative considered.** Pull policies from Graph directly, making the tool a
one-step operation.

**Why offline.** Assessment workstations are frequently locked down; requiring
module installation is a real barrier at exactly the wrong moment. Separating
export from analysis also means the export is a preserved artifact -- the assessor
can re-run the transform, diff against a later export, and hand the JSON to the
client as evidence.

The security property matters independently: a tool that cannot authenticate
cannot modify a tenant, and that is verifiable by reading 150 lines rather than by
trusting a claim.

**How it could be wrong.** Two steps instead of one is friction, and the export
step is where a user is most likely to get it wrong (missing policies, nested
directories).

**Mitigation.** The README gives the export procedure as copy-pasteable code, and
the count reconciliation in `SUCCESS_CRITERIA.md` TSC-01 catches an incomplete
export before analysis starts.

## §8 Cross-cutting concerns

**Error handling.** Per-file `try`/`catch`. A parse failure warns with the filename
and exception message and processing continues. This is correct for the use case:
one malformed export should not cost the assessor the other ninety-nine policies.
The cost is that a failure is easy to scroll past, which is why the completion
count exists and why TSC-01 makes reconciliation an explicit gate.

**Observability.** Per-file progress to the host, warnings on failure, a
completion summary with the policy count and output path. That is the entire
surface, and it is sufficient for a transform that runs for seconds.

**Security.** No credentials touch the script. Engagement data -- exported JSON,
generated CSV, annotated XLSX -- never enters the repository; `.gitignore` covers
those patterns, and `*.key.txt` leads the file per Cutaway convention.

**Cost.** None. No services, no licenses beyond the tenant's existing Entra
licensing and an Excel install.

## §9 Module layout

```
entra-ca-review/
  Export-ConditionalAccessAudit.ps1   parameter block, per-file loop, flatten, export
  README.md                           the method; the assessor-facing document
  LICENSE                             GPLv3
  background/                         source material (blog post draft)
  claude-dev/                         planning and design docs
    code-standards/powershell.md      inherited Cutaway PowerShell standards
```

### Components

| Component | Purpose | Technology |
|-----------|---------|------------|
| Export procedure | Produce one JSON file per policy | Microsoft Graph PowerShell |
| Flattener | JSON to wide CSV | PowerShell, `ConvertFrom-Json` / `Export-Csv` |
| Assessment method | Object review, policy review, interview | README.md |
| Working surface | Annotation and interview artifact | Excel |

### Technology stack

| Layer | Technology | Version |
|-------|-----------|---------|
| Transform host | Windows PowerShell / PowerShell | 5.1 / 7.0+ |
| Export | `Microsoft.Graph.Identity.SignIns` | Current |
| Source schema | Microsoft Graph `conditionalAccessPolicy` | v1.0 |
| Analysis surface | Microsoft Excel | Any |

## §10 Configuration

None. Two mandatory parameters, no config file, no environment variables, no
state between runs. This is a deliberate property of AR-01, not an omission.

| Parameter | Purpose |
|-----------|---------|
| `-JsonFolder` | Input directory, scanned non-recursively for `*.json` |
| `-OutputCsv` | Output path, overwritten if present |

## §11 Data flow

```mermaid
sequenceDiagram
    participant A as Assessor
    participant G as Microsoft Graph
    participant F as Export folder
    participant S as Export-ConditionalAccessAudit.ps1
    participant X as Excel
    A->>G: Connect-MgGraph, Policy.Read.All
    G-->>A: conditionalAccessPolicy objects
    A->>F: one JSON file per policy
    A->>S: -JsonFolder, -OutputCsv
    S->>F: read each json
    S-->>A: per-file progress, warnings, final count
    S->>X: audit CSV
    A->>X: reconcile count, save as xlsx, resolve GUIDs, annotate
```

## §12 Constraints

- Windows PowerShell 5.1 is the floor. No PowerShell 7-only syntax.
- No modules beyond the stock host, so the script runs on a locked-down
  assessment workstation.
- Input JSON must conform to the Graph `conditionalAccessPolicy` shape. Output
  from other tooling is not guaranteed to flatten correctly.
- Input files must be flat in one directory. The scan is non-recursive.
- No outbound network calls under any circumstance.
- No write path to any tenant.
- Output columns are limited to the v1.0 set. Device filters, terms of use,
  application enforced restrictions, continuous access evaluation, and workload
  identity conditions are not extracted.

## §13 Failure modes

| Failure | Surfaces as | Recovery |
|---------|-------------|----------|
| Malformed or non-policy JSON in the input directory | `Write-Warning` naming the file | Remove or re-export that policy; count reconciliation catches it |
| Incomplete export (policies missing from the folder) | Nothing -- the CSV looks complete | TSC-01 reconciliation against the admin center policy count. This is the most dangerous failure mode in the project. |
| Nested directory structure | Silently low policy count | Same reconciliation; README states the scan is non-recursive |
| Restricted execution policy | Script refuses to run | `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` |
| Output CSV already exists | Silently overwritten | Use a timestamped output filename (README convention) |
| Schema fields absent from the v1.0 column set | Silently omitted from the CSV | README names the omissions; consult the JSON |
| Assessor misreads `Allows*` on a `builtInControls` policy | A false finding presented to administrators | README interpretation section; SUCCESS_CRITERIA.md §4 names it as a non-success |

The incomplete-export and `Allows*` misreading modes are the two that produce a
wrong assessment rather than an obvious error. Both are addressed by documentation
rather than by code, because both occur outside the script.

## §14 Version boundary

**v1.0 (current)** -- The frozen flattener, the documented method, the artifact
set.

**v1.1 (candidate)** -- A synthetic example policy set (DISCOVERY_NOTES.md OQ-1),
which is additive and does not lift the script freeze.

**v2.0 (candidate)** -- Either a separate GUID resolver script, or expansion of
the extracted column set. Either lifts the freeze on its own terms and triggers
REQUIREMENTS.md TR-03.

## §15 Open questions

- Does the mechanical-check list in the README stabilize across engagements enough
  to justify a separate analyzer? Unresolvable until there are more engagements.
- Is the per-policy JSON path in the Entra admin center stable enough to document
  precisely? Microsoft's own documentation does not describe the portal export
  workflow, and third-party accounts of the button labels conflict. The README
  currently describes it generically and recommends the Graph PowerShell path.
