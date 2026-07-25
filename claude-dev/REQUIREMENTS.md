# REQUIREMENTS.md

**Status**: Adopted 2026-07-25
**Origin**: `DISCOVERY_NOTES.md`, `background/entra-ca-audit.md`

RFC 2119 keywords. All requirements are MVP scope unless marked otherwise. The
script satisfying these requirements is complete as delivered and is not to be
modified (see MR-03).

## §0 Context and scope

This project publishes a documented assessment process for Microsoft Entra ID
Conditional Access, and the PowerShell script that supports it by flattening
exported policy JSON into a single reviewable CSV. The MVP boundary is: the
script, the README, and the standard Cutaway artifact set. No analysis logic, no
tenant connectivity, no tests.

## §1 Functional requirements

- **FR-01** -- The script MUST read every `*.json` file in the directory given by
  `-JsonFolder` and emit one CSV row per successfully parsed policy. Origin: the
  core transform.
- **FR-02** -- The script MUST extract the policy fields enumerated in the README
  "Output columns" table, joining multi-valued fields with `;`. Origin: script
  lines 70-131.
- **FR-03** -- The script MUST derive the boolean-style convenience columns
  (`AllowsSMS`, `AllowsVoice`, `AllowsFIDO2`, `AllowsWHFB`, `TargetsAllUsers`,
  `TargetsAllApps`, `HasUserExclusions`, `HasAppExclusions`,
  `HasLocationExclusions`) so an assessor can sort and filter on them directly.
- **FR-04** -- The script MUST record the source filename on every row so a row
  traces back to its export.
- **FR-05** -- The script MUST sort output rows by policy name.
- **FR-06** -- The script MUST continue processing after a parse failure, emitting
  a warning that names the file and the exception message.
- **FR-07** -- The script MUST report the number of policies exported and the
  output path on completion, so the assessor can reconcile against the input file
  count.
- **FR-08** -- The README MUST document the assessment process as an ordered
  sequence covering named locations, authentication strengths, authentication
  contexts, custom controls, the policy pass, and identifier resolution. Origin:
  the explicit ask.
- **FR-09** -- The README MUST document a working policy export procedure, since
  the script's input is not otherwise obtainable.
- **FR-10** -- The README MUST document the interpretation caveats that would
  otherwise cause an assessor to misread the output, specifically the
  authentication-strength scoping of the `Allows*` columns and the fields the
  flattener omits.
- **FR-11** -- The script MUST NOT connect to a tenant, authenticate, or modify
  any Conditional Access configuration.

## §2 Non-functional requirements

- **NFR-01** -- The script SHOULD complete in under ten seconds for a policy set
  of 100 files on a standard analyst workstation. The `+=` array accumulation is
  quadratic but immaterial at Conditional Access policy counts.
- **NFR-02** -- The script MUST run on Windows PowerShell 5.1 and PowerShell 7 or
  later without modification.
- **NFR-03** -- The script MUST require no PowerShell modules beyond those shipped
  with the host, so it runs on a locked-down assessment workstation.

## §3 Security requirements

- **SR-01** -- The repository MUST NOT contain client tenant data. Exported
  policy JSON, generated CSVs, and derived spreadsheets are excluded by
  `.gitignore`.
- **SR-02** -- The documented export procedure MUST use the least-privileged
  Graph scope sufficient to read Conditional Access policies (`Policy.Read.All`).
- **SR-03** -- The script MUST operate entirely offline. No telemetry, no
  outbound network calls.
- **SR-04** -- `*.key.txt` MUST be the first entry in `.gitignore`.

## §4 Integration requirements

- **IR-01** -- The script MUST consume JSON conforming to the Microsoft Graph
  `conditionalAccessPolicy` resource shape, as produced by
  `Get-MgIdentityConditionalAccessPolicy | ConvertTo-Json` or by the Entra admin
  center's per-policy JSON definition.
- **IR-02** -- The script's directory scan is non-recursive; the README MUST state
  that policy files are expected flat in one directory.
- **IR-03** -- The output CSV MUST be UTF-8 with no PowerShell type header, so it
  opens cleanly in Excel.

## §5 Data requirements

- **DR-01** -- Object references (users, groups, roles, applications, named
  locations) MUST be emitted as the GUIDs present in the export, unresolved.
  Origin: VISION.md Bet 3.
- **DR-02** -- The CSV MUST be treated as the untouched extraction; annotation
  happens in a `.xlsx` copy. Documented in the README, not enforced in code.
- **DR-03** -- All exported policy JSON and all generated CSVs are engagement data
  and are classified sensitive. They live outside the repository.

## §6 Observability requirements

- **OR-01** -- Per-file progress MUST be visible during the run (`Processing
  <file>...`).
- **OR-02** -- Parse failures MUST be surfaced as warnings, not swallowed.
- **OR-03** -- The completion summary MUST include a count the assessor can
  reconcile against the input file count. This is the only integrity check
  available.

## §7 Operational requirements

- **OPR-01** -- The README MUST document the `Set-ExecutionPolicy -Scope Process
  -ExecutionPolicy Bypass` workaround, since restricted execution policy is the
  most common first-run failure.
- **OPR-02** -- The project MUST be usable standalone, with no dependency on the
  companion blog post. Origin: the explicit ask -- this repository publishes first.

## §8 Architectural requirements

- **AR-01** -- The project MUST remain a single-file transform with no module
  structure, no configuration file, and no state.
- **AR-02** -- Analysis and judgment MUST stay out of the script. Any future
  mechanical checking lands in a separate script. Origin: VISION.md Bet 4.

## §9 Maintainability requirements

- **MR-01** -- The script MUST follow `claude-dev/code-standards/powershell.md`
  where that does not require modifying it.
- **MR-02** -- The README's "Output columns" table MUST stay synchronized with the
  `[PSCustomObject]` literal in the script. It is the only place the column
  contract is documented.
- **MR-03** -- The script is frozen at v1.0 by operator decision. Changes require
  explicit direction, and any change invalidates MR-02 until the README is
  updated in the same commit.

## §10 Testing requirements

- **TR-01** -- No automated test suite is required. Operator decision, recorded in
  DISCOVERY_NOTES.md intake.
- **TR-02** -- The script's acceptance evidence is its use against a real tenant's
  exported policy set, which predates this repository. Recorded in
  `TEST_ENVIRONMENT.md`.
- **TR-03** -- Should the script ever be modified, TR-01 is void: a synthetic
  policy set exercising every extracted field becomes a prerequisite for the
  change.

## §11 Out of scope

| Deferred | Rationale | Re-entry point |
|----------|-----------|----------------|
| Automated GUID resolution | Manual resolution is where findings originate (VISION.md Bet 3) | A separate resolver script, if a real engagement makes GUID volume the bottleneck |
| Finding generation and scoring | Judgment depends on context absent from the JSON (VISION.md Bet 4) | A separate analyzer, only after the README's mechanical-check list proves stable across engagements |
| Tenant connectivity | Keeps the tool offline and read-only by construction | Never for this script; the documented export procedure covers the need |
| Extraction of device filters, terms of use, application enforced restrictions, CAE, workload identity conditions | Not present in the v1.0 column set | A future column-set expansion, which would void MR-03 |
| Synthetic example policy set | Operator scoped it out at init | OQ-1 in DISCOVERY_NOTES.md; likely if external users arrive via the blog post |
| Automated test suite | Nothing to test in a frozen single-purpose transform | TR-03 |
