# CLAUDE.md - Project Rules and Guidelines

## Project Overview

**Project**: Entra Conditional Access Review
**Repository**: https://github.com/cutaway-security/entra-ca-review
**Development Branch**: none -- this project lives on `main` (see Branching below)
**Description**: A documented assessment process for reviewing Microsoft Entra ID
Conditional Access, plus `Export-ConditionalAccessAudit.ps1`, which flattens a
folder of exported policy JSON files into a single CSV so an assessor can review
the whole policy set in a spreadsheet. Offline, read-only, no analysis logic. The
method is the deliverable; the script supports it.

---

## Essential Documents (Read in Order)

Before starting any development session, read these documents in order:

1. **CLAUDE.md** - This file. Project rules, constraints, and conventions
2. **claude-dev/ARCHITECTURE.md** - System design, decisions, constraints, data flow
3. **claude-dev/PLAN.md** - Roadmap, current phase and focus, next steps, blockers, milestones, acceptance gates
4. **claude-dev/VIBE_HISTORY.md** - Decision trail and lessons. AI session-continuity memory: Claude writes and reads it, it is not a document you are expected to maintain by hand

**At session start**: Confirm you have read these documents before proceeding. List your understanding of the current state and next steps. Wait for confirmation before proceeding.

---

## Development Process Rules

When encountering issues during development:

1. **STOP** - Do not continue to next task
2. **DIAGNOSE** - Identify root cause with specific error messages and line numbers
3. **FIX** - Implement a solution
4. **VERIFY** - Confirm the fix works with actual testing
5. **DOCUMENT** - Record the issue and solution in PLAN.md (Current Phase: blockers / next steps); capture any durable lesson in VIBE_HISTORY.md
6. **ASK** - If unable to resolve after reasonable attempts, STOP and ask for clarifying directions

**Never assume code works without testing. Never move forward with unresolved issues.**

### Phase Completion Process

Before moving to the next phase:

1. **Verify** - All components of current phase working
2. **Test** - Run tests relevant to the phase
3. **Gate** - Confirm the phase's objective acceptance gate passes (a pass/fail test, not "looks done")
4. **Document** - Update PLAN.md with status and next steps
5. **Summarize** - Provide summary of completed work
6. **Plan** - List steps for next phase
7. **Confirm** - Wait for user confirmation before proceeding

---

## Absolute Requirements

- NO emoji, icons, or Unicode symbols in source code, output, or documentation
- NO stubs, placeholders, or fake data -- implement real functionality or mark clearly as TODO with explanation
- NO claiming code works without testing -- be honest about untested code
- NO moving forward when issues are unresolved
- NO spaces in file or folder names
- All output files must contain a timestamp in the filename (format: YYYYMMDD_HHMMSS)
- Never declare any iteration, MVP, or version "shipped," "closed," or "complete" until at least one real call against the real external service or device has returned data. Stub-based tests are wiring checks, not validation.

---

## Secret Hygiene

- API keys are plaintext `*.key.txt` files and live in `/home/cutaway/.claude/keys`, not in the project.
- `*.key.txt` is the first line of `.gitignore`. Never commit a key.

---

## Code Quality Standards

Follow `claude-dev/code-standards/powershell.md`.

### Project-Specific Standards

- **`Export-ConditionalAccessAudit.ps1` is frozen at v1.0.** It is imported
  unmodified and validated against a real tenant's policy set. Do not refactor it,
  do not "clean it up," and do not align it with the PowerShell standards without
  explicit direction. The known, accepted deviations are itemized in
  `claude-dev/VIBE_HISTORY.md` (2026-07-25 entry): no `[CmdletBinding()]`, `+=`
  array accumulation, `Write-Host` for status, and no timestamp in the output
  filename. That last one is a deliberate exception to the Absolute Requirement
  above; the README works around it by using a timestamped filename in the
  documented invocation.
- **Any change to the script's output object invalidates the README.** The
  "Output columns" table in `README.md` is the only documentation of the column
  contract. If the `[PSCustomObject]` literal changes, the table changes in the
  same commit.
- **If the freeze is ever lifted, the no-test decision is void.** A synthetic
  policy set exercising every extracted field becomes a prerequisite for the
  change (`claude-dev/REQUIREMENTS.md` TR-03).
- **No analysis logic in this script.** Scoring, finding generation, and
  mechanical checking belong in a separate script if they are ever built. The
  reasoning is in `claude-dev/ARCHITECTURE.md` §2 and `claude-dev/VISION.md` Bet 4.
- **No tenant connectivity.** The script never authenticates, never makes a
  network call, and never writes to a tenant. This is verifiable by reading it,
  and that property is the point.
- **Never commit engagement data.** Exported policy JSON, generated CSVs, and
  annotated spreadsheets are client tenant configuration. `.gitignore` covers the
  patterns; do not add exceptions.
- **The README is the deliverable.** The assessment method carries the value.
  Treat README changes as product changes, not documentation chores.

---

## Branching

This project ships from `main`. The `claude-dev` branch was used for
initialization and deleted after the merge, by operator decision -- there is no
ongoing development stream to isolate. If substantial work resumes (Phase 2 in
`claude-dev/PLAN.md`), recreate `claude-dev` for that work and merge it back the
same way.

---

## Branding and Website

Cutaway Security branding is the default. This project has no website component
and ships no images.

---

## Project Content Lives in the Planning Docs

This file holds operating rules. Project-specific content lives in `claude-dev/` and is not duplicated here:

| Content | Home |
|---------|------|
| Technical constraints (protocols, ports, platform, dependencies) | claude-dev/ARCHITECTURE.md (§12 Constraints) + claude-dev/REQUIREMENTS.md (IR/AR) |
| Project scope (in / out) | claude-dev/VISION.md (What this is not) + claude-dev/REQUIREMENTS.md §11 |
| Testing criteria and environment | claude-dev/REQUIREMENTS.md §10 + claude-dev/SUCCESS_CRITERIA.md §3 + claude-dev/TEST_ENVIRONMENT.md |
| The assessment method itself | README.md |

---

## Communication Style

- Focus on substance, skip unnecessary praise
- Be direct about problems -- identify specific issues with line numbers
- Question assumptions and challenge problematic approaches
- Ground claims in evidence, not reflexive validation
- When stuck, explain what was tried and ask specific questions
- For human-facing deliverables (README, reports, docs), avoid AI writing tells; the `humanizer` skill covers this

---

## Documentation Updates Required

When making changes, update the appropriate documents:

| Change Type | Update |
|-------------|--------|
| Architecture or constraint change | claude-dev/ARCHITECTURE.md |
| Phase completion | claude-dev/PLAN.md |
| Session activity / status | claude-dev/PLAN.md (Current Phase) + claude-dev/RESUME.md |
| Problem encountered / blocker | claude-dev/PLAN.md (Current Phase: Blockers) |
| Durable decision or lesson | claude-dev/VIBE_HISTORY.md |
| Script output object change | README.md (Output columns) in the same commit |
| Assessment method change | README.md |

---

## Session Workflow

### Starting a Session

1. Read CLAUDE.md (this file)
2. Read claude-dev/ARCHITECTURE.md
3. Read claude-dev/PLAN.md
4. Read claude-dev/VIBE_HISTORY.md (newest entry)
5. State your understanding of current status
6. List proposed next steps
7. Wait for confirmation before proceeding

### During Development

1. Work on one task at a time
2. Test each change before moving on
3. Document issues in PLAN.md (Current Phase: Blockers)
4. Stop and ask if encountering persistent issues

### Ending a Session

1. Update claude-dev/PLAN.md with status, completion, and next steps
2. Add durable decisions or lessons to claude-dev/VIBE_HISTORY.md
3. List any blockers or open questions
4. Provide summary of session

---

## Note on Automation

The Session Workflow and Documentation Updates rules above are candidates for automation via Claude Code hooks (a SessionStart hook to load context, a Stop hook to enforce doc updates). Until those hooks are configured, follow them manually.
