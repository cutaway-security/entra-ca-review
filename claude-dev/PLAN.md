# PLAN.md

## Project Goal

Publish a documented assessment process for reviewing Microsoft Entra ID
Conditional Access, together with the PowerShell script that flattens exported
policy JSON into a single reviewable CSV, so an assessor can complete a
Conditional Access review inside a time-boxed engagement.

## Current Phase

**Phase**: Phase 1 -- Publish
**Status**: Complete except for the blog post update, which is outside this
repository.
**Focus**: Published at https://github.com/cutaway-security/entra-ca-review on
2026-07-25.
**Next Steps**: Update the blog post to link to the repository, correct the
`.psl` typo in it, and publish. Then the project waits for the next real
engagement (Phase 2).
**Blockers**: None.

## Phases

### Phase 1: Publish

**Status**: Complete

- [x] Import `Export-ConditionalAccessAudit.ps1` unmodified
- [x] Import the blog post draft to `background/`
- [x] Write `README.md`: method, export procedure, usage, column reference,
      interpretation caveats
- [x] Write the Cutaway artifact set under `claude-dev/`
- [x] `CLAUDE.md`, `LICENSE` (GPLv3), `.gitignore`
- [x] Commit on `claude-dev`, merge to `main`, delete `claude-dev`
- [x] Create the GitHub remote and push -- public at
      `cutaway-security/entra-ca-review`, `main` only
- [ ] Update the blog post to link to the repository, and correct
      `Export-ConditionalAccessAudit.psl` to `.ps1` in it

**Acceptance gate**: A reader reaching the repository cold can export their
tenant's Conditional Access policies, run the script, and begin a review using
only `README.md`. Verified by walking the README end to end against a real
export without consulting any other document. (SUCCESS_CRITERIA.md BSC-03)

**Gate status: NOT YET VERIFIED.** The artifacts are published, but nobody has
walked the README against a live tenant export since it was written. The export
procedure in particular is documented from Microsoft Learn, not from an executed
run. First action of the next engagement is to execute it as written and correct
whatever does not match. Do not treat Phase 1 as closed until that happens.

### Phase 2: Next engagement feedback

**Status**: Not Started

The next real Conditional Access assessment is the input to this phase. Nothing
is built speculatively.

- [ ] Run the documented method on a live engagement
- [ ] Record where the method cost time it should not have
- [ ] Record whether the README's "read for these first" list caught the findings
      that mattered
- [ ] Decide on OQ-1 (synthetic example policy set) and OQ-2 (GUID resolver)

**Acceptance gate**: A written retrospective in `VIBE_HISTORY.md` naming the
hours spent against budget and at least one concrete change to the method or an
explicit decision that none is needed. (SUCCESS_CRITERIA.md BSC-01, BSC-04)

## Decision Log

| Date | Decision | Rationale |
|------|----------|-----------|
| 2026-07-25 | Lightweight init: no deep-research phase, no multi-AI validation passes | Single finished script, no build work, no tests. The research and validation budget buys nothing here. Operator decision at init. |
| 2026-07-25 | Script frozen at v1.0, imported unmodified | It has produced the artifact used in a real assessment. Every proposed change is cosmetic or immaterial at Conditional Access policy counts. ARCHITECTURE.md §6 |
| 2026-07-25 | Flatten only; no analysis, scoring, or findings | The data needed to judge a policy is not in the policy. A rules engine would emit confident wrong findings. ARCHITECTURE.md §2 |
| 2026-07-25 | GUIDs left unresolved | Manual resolution is where findings originate. Resolving would also require tenant connectivity. ARCHITECTURE.md §5 |
| 2026-07-25 | GPLv3, inherited from `cisco-asa-review` and `paloalto-review` | Same class of offline PowerShell review tool |
| 2026-07-25 | Repository publishes before the blog post; README does not link to the post | The post will link here once finalized. Operator decision. REQUIREMENTS.md OPR-02 |
| 2026-07-25 | No test suite | Frozen single-purpose transform. Acceptance evidence is prior real-tenant use. REQUIREMENTS.md TR-01, TR-02 |
| 2026-07-25 | `claude-dev` branch deleted after merge to `main` | Operator decision at init. This project has no ongoing development stream to isolate. |

## Out of Scope

Phase-level deferrals only. Project scope lives in `REQUIREMENTS.md` §11 and
`VISION.md` "What this is not".

- Any script change in Phase 1. The freeze holds until Phase 2 feedback justifies
  lifting it.
- A synthetic example policy set. Deferred to Phase 2 pending OQ-1.
- Test fixtures and a test suite. Deferred; they become mandatory only if the
  script is modified (REQUIREMENTS.md TR-03).
