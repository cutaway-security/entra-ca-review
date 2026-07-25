# TEST_ENVIRONMENT.md

Where this project is tested. This is the durable record that makes the
success-claim guardrail enforceable: nothing is "shipped" until a real call
against a real service, in a defined environment, has returned data.

This project departs from the standard Cutaway pattern in one respect worth
stating up front: there is no Proxmox lab component, because there is no device or
service to stand up. The script is an offline file transform. Its only external
dependency is the Microsoft Entra tenant that produced the input, and that tenant
is a client environment, not a lab asset.

## Baseline

| Element | Value |
|---------|-------|
| Hypervisor | Not applicable. No lab VM or container is required. |
| Analysis host | Analyst workstation: Windows PowerShell 5.1 or PowerShell 7+, no additional modules, no network access required |
| Export host | Any host with `Microsoft.Graph.Identity.SignIns` installed and outbound HTTPS to Microsoft Graph |
| Network / segmentation | None required for analysis. The transform is offline. |
| Target service | Microsoft Entra ID Conditional Access, via Microsoft Graph v1.0 |
| Access path | `Connect-MgGraph -Scopes 'Policy.Read.All'`, delegated, read-only |

## Per-location deltas

| Location | Differences from baseline |
|----------|---------------------------|
| Client-provided assessment workstation | Frequently restricted execution policy; use `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`. Module installation may be blocked, which is why the transform requires none. |
| Cutaway analyst workstation | Both export and analysis on one host. Engagement data is stored outside the repository. |
| Air-gapped review | Export performed on a connected host, JSON transferred to the analysis host. The transform runs unchanged. This is the design intent of the export/analysis split (ARCHITECTURE.md §7). |

## Provisioning

For analysis: nothing. Clone the repository, run the script.

For export:

```powershell
Install-Module Microsoft.Graph.Identity.SignIns -Scope CurrentUser
Connect-MgGraph -Scopes 'Policy.Read.All'
```

Requires a tenant account holding at least a role that grants
Conditional Access read access. Global Reader or Security Reader is sufficient;
no write permission is needed at any point in the assessment.

## Verification

Environment readiness:

1. `$PSVersionTable.PSVersion` reports 5.1 or 7.0+.
2. `Get-MgIdentityConditionalAccessPolicy -Top 1` on the export host returns a
   policy object.
3. The export directory contains one `*.json` file per policy, flat, and the file
   count matches the policy count shown in the Entra admin center including
   disabled and report-only policies.

The real call that returns data:

`Get-MgIdentityConditionalAccessPolicy -All` against a live tenant, followed by
`Export-ConditionalAccessAudit.ps1` producing a CSV whose row count reconciles
against the input file count (SUCCESS_CRITERIA.md TSC-01).

## Acceptance evidence for v1.0

The script was written for, and used during, a time-boxed Conditional Access
assessment of a live client tenant before this repository existed. It processed
that tenant's exported policy set and produced the CSV that was annotated and
walked through with the tenant's administrators. That is the real-data validation
the guardrail requires.

The engagement tenant, its exported policies, and the resulting CSV are client
data. They are not in this repository, are not reproducible here, and are not to
be committed under any circumstance (REQUIREMENTS.md SR-01, DR-03).

Consequence: there is no reproducible in-repo verification of the transform. A
reader cannot confirm the script's behavior without supplying their own export.
This is the cost of the no-fixtures decision and is tracked as OQ-1 in
`DISCOVERY_NOTES.md`. If the script is ever modified, a synthetic policy set
exercising every extracted field becomes a prerequisite for the change
(REQUIREMENTS.md TR-03).
