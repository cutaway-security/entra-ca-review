# SUCCESS_CRITERIA.md

**Status**: Adopted 2026-07-25
**Companion docs**: VISION.md, REQUIREMENTS.md

## §1 Business success criteria

| ID | Criterion | Measure |
|----|-----------|---------|
| BSC-01 | An assessor completes a Conditional Access review of an unfamiliar tenant inside the engagement's hour budget | Engagement retrospective: hours spent versus budget, with the policy pass identified separately |
| BSC-02 | The reviewed administrators act on the result | At least one configuration change made during or immediately after the engagement, recorded in the assessment report |
| BSC-03 | The project stands alone without the blog post | A reader who reaches the repository cold can export, run, and begin a review from the README with no external reference |
| BSC-04 | The method is reusable across engagements without rework | The second and subsequent engagements use the README unmodified |

## §2 Technical success criteria

| ID | Criterion | Threshold |
|----|-----------|-----------|
| TSC-01 | Every policy in the export directory appears in the CSV, or its failure is reported | Reported policy count plus warning count equals the input `*.json` file count |
| TSC-02 | Every extracted column is populated correctly for a policy that sets that field | Field-by-field comparison against the source JSON for a sampled policy |
| TSC-03 | The CSV opens in Excel with correct column separation and no encoding damage on non-ASCII policy names | Visual confirmation on open |
| TSC-04 | A malformed or non-policy JSON file does not abort the run | Run completes; the file is named in a warning |
| TSC-05 | The script runs with no modules installed and no network access | Clean host, network disabled, run succeeds |
| TSC-06 | The script makes no outbound connection and no tenant call | Static read of the source: no `Connect-`, `Invoke-RestMethod`, `Invoke-WebRequest`, or `Get-Mg*` calls present |
| TSC-07 | The README column table matches the script's output object exactly | Column-by-column diff of the README table against the `[PSCustomObject]` literal |
| TSC-08 | The repository contains no client tenant data | `git status` clean of policy JSON, CSV, and XLSX; `.gitignore` covers those patterns |

## §3 Test plan

| Criterion | Test | Data source | Threshold | Cadence |
|-----------|------|-------------|-----------|---------|
| TSC-01 | Compare completion count to `(Get-ChildItem -Filter *.json).Count` | Engagement export | Exact match, or difference fully accounted for by warnings | Every engagement, before analysis begins |
| TSC-02 | Sample one policy; read its JSON alongside its CSV row | Engagement export | All set fields match | Every engagement, once |
| TSC-03 | Open the CSV in Excel | Generated CSV | Clean | Every engagement |
| TSC-04 | Place a malformed JSON file in the input directory and re-run | Deliberately corrupted copy | Run completes, file named in warning | On any script change |
| TSC-05 | Run on a clean host with the network disabled | Any export | Success | On any script change |
| TSC-06 | Read the script source | `Export-ConditionalAccessAudit.ps1` | No network or Graph calls | On any script change |
| TSC-07 | Diff README table against script lines 70-131 | Both files | Exact correspondence | On any script change |
| TSC-08 | `git status --porcelain` and `.gitignore` review | Repository | No engagement artifacts | Every commit |

TSC-04 through TSC-07 are gated on script modification. The script is frozen at
v1.0 (REQUIREMENTS.md MR-03), so their cadence is "if that freeze is lifted."

## §4 What does NOT count as success

- A CSV that opens in Excel. That is the transform working, not the assessment
  succeeding. The deliverable is the review.
- A policy count that "looks about right." TSC-01 is an exact reconciliation
  against the input file count. A policy silently missing from the CSV is a policy
  not reviewed, and the CSV gives no other signal that it is absent.
- Concluding anything about permitted authentication factors from the `Allows*`
  columns alone. Those columns are scoped to `authenticationStrength` and are
  blank for policies that require MFA through `builtInControls`. A finding that
  rests on them without checking the tenant authentication methods policy is a
  false finding.
- Reading the CSV without first completing the object pass (README steps 1-4).
  The output is legible either way; it is only *meaningful* with the objects
  understood.
- Reviewing only enabled policies. Disabled and report-only policies are in the
  export for a reason.

> No iteration, MVP, or version is "shipped," "closed," or "complete" until at
> least one real call against the real external service or device has returned
> data. Stub-based tests are wiring checks, not validation.

For this project, that clause resolves to: the script has processed a real
tenant's exported Conditional Access policy set and produced the CSV that was used
in a real assessment. That happened before this repository existed and is recorded
in `TEST_ENVIRONMENT.md`. No synthetic-only claim of correctness is acceptable.
