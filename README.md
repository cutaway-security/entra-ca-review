# Entra Conditional Access Review

A manual assessment method for Microsoft Entra ID Conditional Access, plus the
PowerShell script that makes the policy set readable. The script flattens a
folder of exported Conditional Access policy JSON files into a single CSV -- one
policy per row, one configuration element per column -- so an assessor can sort,
filter, diff, and annotate the whole policy set in a spreadsheet instead of
clicking through the Entra admin center one blade at a time.

This is a method and a helper, not an automated analyzer. The script does no
scoring, flags no findings, and makes no recommendations. The judgment stays with
the assessor. What it removes is the part that makes manual review unreliable:
holding twenty policies' worth of includes, excludes, conditions, and grant
controls in your head at once.

Everything runs offline against files you already exported. The script never
touches the tenant.

## Why review Conditional Access separately

Conditional Access is the enforcement point for remote access to a tenant. It
decides which users, from which networks, on which devices, using which
authentication methods, may reach which applications. An attacker who
authenticates as a legitimate user does not need a vulnerability in the edge
device -- they need a policy gap.

Two properties make those gaps hard to see from the GUI:

**Policies are compositions, not settings.** A Conditional Access policy is a
reference to other objects: named locations, authentication strengths,
authentication contexts, groups, roles, applications, custom controls. Reading a
policy without first knowing what those objects contain tells you the shape of the
rule but not its effect. This is the same problem as reading a firewall rule that
references object groups you have not opened. The objects come first.

**Policies interact.** Effective access is the union of every enabled policy
evaluated together. A single exclusion in one policy -- a break-glass account, a
service principal, a "temporary" group from an incident two years ago -- can
undercut the intent of another. Exclusions are additive across the policy set and
are the single most common source of real findings.

Small teams are the ones most exposed to this. A cooperative, water utility, or
small manufacturer typically stands Entra up once, correctly, then modifies it
reactively for the next several years to unblock users. Each individual change is
defensible. The accumulated set drifts. Nobody is assigned to read the whole thing
back.

Existing tooling assumes the opposite posture. Conditional Access baseline and
as-code projects -- for example
[ConditionalAccessBaseline](https://github.com/j0eyv/ConditionalAccessBaseline) --
are built for organizations that will adopt a managed policy lifecycle. They are
the right answer for a team that can staff it. They are not a fit for a
time-boxed assessment of a tenant someone else administers, where the deliverable
is a list of implementation issues and the constraint is hours, not weeks.

This project is for that gap.

## Assessment process

Work the objects before the policies. Answer the questions below for each object
class first, then read the policies with those answers in hand. A policy review
performed without this groundwork produces observations about syntax rather than
findings about access.

> Treat configuration fixes discovered during the review as in-scope for
> immediate correction if the administrators are willing. A time-boxed assessment
> is not a moving-target problem -- an issue corrected during the engagement is an
> issue closed. Record what changed and when.

### Step 1 -- Named locations

Named locations are the network conditions policies key off. An overly broad or
stale trusted range silently exempts traffic from controls elsewhere.

- Is it an IP range or a country/region location?
- What does it represent -- office, VPN concentrator, datacenter, vendor?
- Is it marked as a trusted location, and what justifies that?
- Is the range scoped tightly, or is it a legacy supernet?
- Who owns the network on the other end of that range?
- Is it still in use, and by what?

### Step 2 -- Authentication strengths

Authentication strengths define which method combinations satisfy an MFA
requirement. They are where phishable factors survive.

- Which policies reference each strength?
- Do administrators and other privileged roles get a stronger strength than
  standard users?
- Is SMS or voice still an allowed combination for any privileged account?
- Is there a phishing-resistant strength defined, and is anything actually using it?

### Step 3 -- Authentication contexts

Authentication contexts let applications and other services demand step-up
authentication for specific operations.

- Where are they referenced?
- What resources or operations trigger them?
- Are they still needed, or were they defined for a pilot that ended?

### Step 4 -- Custom controls

Custom controls integrate third-party MFA providers into grant controls.

- Where are they referenced?
- What resources trigger them?
- Are they still needed?

Custom controls are on a retirement path. Microsoft has deprecated them in favor
of external authentication methods (external MFA), with editing and creation
blocked from September 2026 and end of life in 2027. See
[Custom controls in Microsoft Entra Conditional Access](https://learn.microsoft.com/en-us/entra/identity/conditional-access/controls)
and
[Migrate from custom controls to external MFA](https://learn.microsoft.com/en-us/entra/identity/conditional-access/how-to-migrate-custom-controls-external-mfa).
Any custom control found in a policy is a migration item as well as a review item.

### Step 5 -- Policies

With the objects understood, read the policies. Export them to JSON, flatten them
to CSV, and review the set as a table rather than as individual blades. The
remainder of this README covers that mechanic.

Read for these first:

- **Disabled and report-only policies.** State is a column. A control that is not
  enabled is not a control.
- **Exclusions.** User, group, role, application, and location exclusions across
  the whole set. Ask who each excluded principal is and why.
- **Broad targets.** Policies targeting all users and all applications set the
  baseline. Count them; confirm at least one enforces MFA.
- **Coverage gaps.** Applications and user populations that no enabled policy
  targets.
- **Legacy authentication.** Client app types that permit legacy protocols.
- **Grant control operator.** `OR` versus `AND` changes the meaning of a
  multi-control grant entirely.
- **Session controls.** Sign-in frequency and persistent browser settings,
  especially on privileged access.

### Step 6 -- Resolve identifiers and interview

The exported policies reference users, groups, roles, and applications by GUID.
Resolve them to display names before the administrator interview. Doing this pass
manually is deliberate: it forces you to confirm what each referenced object
actually is, and it is where "why is that group excluded?" surfaces. Bring the
annotated spreadsheet to the interview and walk it row by row.

## Exporting the policies

The script consumes one JSON file per policy in a single flat directory. Microsoft
Graph PowerShell is the reliable way to produce that.

```powershell
Install-Module Microsoft.Graph.Identity.SignIns -Scope CurrentUser

Connect-MgGraph -Scopes 'Policy.Read.All'

$OutDir = 'C:\CAPolicies'
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

Get-MgIdentityConditionalAccessPolicy -All | ForEach-Object {
    $Name = ($_.DisplayName -replace '[\\/:*?"<>|]', '_')
    $_ | ConvertTo-Json -Depth 10 |
        Out-File -FilePath (Join-Path $OutDir "$Name.json") -Encoding UTF8
}
```

`Policy.Read.All` is the least-privileged scope that reads Conditional Access
policies, delegated or application. Read-only access is sufficient for the entire
assessment.

The Entra admin center also exposes a policy's JSON definition from within an
individual policy blade, which works for a handful of policies but is tedious
across a full set and produces inconsistent filenames. Use it as a spot-check, not
as the export method.

Confirm the export is complete before analyzing. The policy count in the export
directory must match the count in the admin center, including disabled and
report-only policies.

## Using the script

Requires Windows PowerShell 5.1 or PowerShell 7 or later. No modules, no network
access, no tenant connection.

```powershell
# one-time, per process, if execution policy blocks the script
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

.\Export-ConditionalAccessAudit.ps1 `
    -JsonFolder "C:\CAPolicies" `
    -OutputCsv "C:\CAPolicies\ConditionalAccess-Audit_20260725_143000.csv"
```

Both parameters are mandatory.

| Parameter | Meaning |
|-----------|---------|
| `-JsonFolder` | Directory containing the exported policy JSON files. Non-recursive -- files must be flat in this directory. |
| `-OutputCsv` | Path of the CSV to write. Overwritten if it exists. |

Behavior:

- Reads every `*.json` in `-JsonFolder`, non-recursively.
- Writes one CSV row per policy, sorted by policy name, UTF-8, no type header.
- A file that fails to parse emits a warning naming the file and the exception,
  and processing continues. Reconcile the reported policy count against the file
  count before trusting the output.
- Prints the processed policy count and output path on completion.

Open the CSV in Excel and immediately save it as `.xlsx`. That preserves the
original CSV as the untouched extraction and gives you a working copy for
highlighting, comments, and the resolved-GUID columns you add in step 6.

## Output columns

| Column | Source | Notes |
|--------|--------|-------|
| `PolicyName`, `PolicyId`, `State` | `displayName`, `id`, `state` | `State` is `enabled`, `disabled`, or `enabledForReportingButNotEnforced` |
| `CreatedDate`, `ModifiedDate` | `createdDateTime`, `modifiedDateTime` | Modification recency indicates reactive churn |
| `IncludeUsers`, `ExcludeUsers` | `conditions.users` | GUIDs, or the literal `All` / `GuestsOrExternalUsers` |
| `IncludeGroups`, `ExcludeGroups` | `conditions.users` | GUIDs |
| `IncludeRoles`, `ExcludeRoles` | `conditions.users` | Directory role template GUIDs |
| `IncludeApplications`, `ExcludeApplications` | `conditions.applications` | GUIDs, or `All` / `Office365` |
| `IncludeUserActions` | `conditions.applications` | For example, security info registration |
| `AuthenticationContexts` | `includeAuthenticationContextClassReferences` | Values are `c1`..`c25`; cross-reference the context definitions |
| `IncludeLocations`, `ExcludeLocations` | `conditions.locations` | Named location GUIDs, or `All` / `AllTrusted` |
| `ClientAppTypes` | `conditions.clientAppTypes` | `exchangeActiveSync` and `other` indicate legacy authentication |
| `UserRiskLevels`, `SignInRiskLevels` | `conditions` | Requires Entra ID P2 to be populated |
| `GrantOperator` | `grantControls.operator` | `OR` or `AND` -- changes the meaning of multiple controls |
| `BuiltInControls` | `grantControls.builtInControls` | For example `mfa`, `compliantDevice`, `domainJoinedDevice`, `block` |
| `CustomControls` | `grantControls.customAuthenticationFactors` | Non-empty means a retirement-path dependency |
| `AuthStrengthName`, `AllowedCombinations` | `grantControls.authenticationStrength` | Empty when the policy uses `builtInControls` instead |
| `AllowsSMS`, `AllowsVoice`, `AllowsFIDO2`, `AllowsWHFB` | derived | Substring match against `AllowedCombinations` -- see the caveat below |
| `SignInFrequencyEnabled`, `SignInFrequencyValue`, `SignInFrequencyType` | `sessionControls.signInFrequency` | |
| `TargetsAllUsers`, `TargetsAllApps` | derived | `Yes` when the include list contains the literal `All` |
| `HasUserExclusions`, `HasAppExclusions`, `HasLocationExclusions` | derived | Sort on these to isolate the exclusion set |
| `SourceFile` | filename | Traces every row back to its export |

Multi-valued fields are joined with `;`.

## Interpreting the output

**The `Allows*` columns describe authentication strengths only.** They are derived
by matching against `AllowedCombinations`, which is populated only when the policy
uses `grantControls.authenticationStrength`. A policy that requires MFA through
`builtInControls: ["mfa"]` reports `AllowsSMS = No` -- not because SMS is
forbidden, but because the policy delegates method selection to the tenant
authentication methods policy. Check `BuiltInControls` and `AuthStrengthName`
together, and confirm permitted factors against the tenant's authentication
methods configuration before concluding anything about SMS or voice.

**Empty is not the same as absent.** A blank `IncludeLocations` means the policy
sets no location condition, so it applies everywhere. Blank columns are frequently
the finding.

**The CSV is a view, not the source of truth.** It flattens the subset of the
policy schema listed above. Device filters, terms-of-use requirements, application
enforced restrictions, continuous access evaluation settings, and workload
identity conditions are not extracted. Go back to the JSON for any policy where
the CSV raises a question.

**GUIDs are unresolved by design.** See step 6.

## Repository layout

```
entra-ca-review/
  Export-ConditionalAccessAudit.ps1   the JSON-to-CSV flattener
  README.md                           this file
  background/                         source material the project was built from
  claude-dev/                         planning and design documents
```

## Status

Version 1.0. The script is complete and stable; no changes are planned. It has
been used on a real tenant's exported policy set. There is no automated test
suite -- the project is a single-purpose transform plus the method around it.

The assessment process is the deliverable that matters. The script exists to
support it.

## Companion documents

- [claude-dev/ARCHITECTURE.md](claude-dev/ARCHITECTURE.md) -- design decisions and
  the reasoning behind the CSV-flattening approach
- [claude-dev/REQUIREMENTS.md](claude-dev/REQUIREMENTS.md) -- requirements with IDs
- [claude-dev/SUCCESS_CRITERIA.md](claude-dev/SUCCESS_CRITERIA.md) -- what counts
  as a successful assessment
- [claude-dev/PLAN.md](claude-dev/PLAN.md) -- roadmap and deferred work

## License

GNU General Public License v3.0. See [LICENSE](LICENSE).

Cutaway Security, LLC.
