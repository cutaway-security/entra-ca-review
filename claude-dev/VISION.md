# VISION.md

**Status**: Adopted 2026-07-25
**Companion docs**: REQUIREMENTS.md, SUCCESS_CRITERIA.md, ARCHITECTURE.md

## Vision

An assessor with read-only access to an Entra tenant and a few hours of budget can
produce a defensible Conditional Access review: every policy read, every exclusion
questioned, every object accounted for, with a spreadsheet the tenant's
administrators can act on. The method is portable across engagements and requires
the reviewed organization to adopt nothing.

## Why a method, not a point solution

The obvious alternative is a Conditional Access baseline or policy-as-code
framework. Those are better tools for the organization that will own them: they
enforce a lifecycle, they diff against a known-good state, they catch drift
continuously.

They are the wrong tool for this job for two reasons.

First, adoption cost lands on the wrong party. A baseline framework asks the
reviewed team to restructure how they manage Conditional Access. In a time-boxed
external assessment, the assessor has no standing to require that and no time to
teach it. The teams most likely to have policy drift -- cooperatives, water
utilities, small manufacturers -- are the least able to absorb a new toolchain.

Second, the deliverable is different. A baseline tells you where you diverge from
a reference. An assessment tells you what is wrong *in this tenant*, why it
matters here, and what to do about it -- which requires an assessor who has read
the whole policy set and interviewed the people who built it. The bottleneck is
comprehension, not comparison.

This project attacks comprehension. It makes the policy set legible in one view so
the assessor's hours go to judgment rather than to clicking.

## Principal map

| Principal | Role | Cares about |
|-----------|------|-------------|
| Assessor | Runs the engagement | Full coverage inside the hour budget; evidence-backed questions for the interview |
| Tenant administrators | Own the configuration | Findings they can act on without adopting new tooling; not being told to rebuild |
| Organization leadership | Funds the work | Understanding that remote-access configuration decays and needs periodic review |
| Cutaway Security | Publishes the method | A repeatable, teachable process that stands on its own without the blog post |

## Strategic bets

**Bet 1 -- The policy set, not the individual policy, is the unit of analysis.**

*Why it holds*: Effective access is the union of all enabled policies. Exclusions
are additive across the set. Coverage gaps are only visible when you can see what
no policy targets.

*How it could be wrong*: If a tenant has three policies, the GUI is fine and the
CSV adds nothing.

*Mitigation*: The method costs almost nothing at small scale. It is not harmful
where it is unnecessary.

**Bet 2 -- Objects before policies.**

*Why it holds*: A policy is a composition of references. Reading a reference
without its target yields syntax, not meaning. This is the firewall object-group
problem, and the discipline transfers directly.

*How it could be wrong*: An assessor under extreme time pressure may skip the
object pass and still find the obvious issues.

*Mitigation*: The obvious issues are not the valuable ones. The process orders the
steps deliberately and says why.

**Bet 3 -- Manual GUID resolution is a feature.**

*Why it holds*: Resolving a GUID forces the assessor to confirm what the object
is. That confirmation is where "why is that group excluded?" originates. An
automated resolver produces a name the assessor never thought about.

*How it could be wrong*: At a few hundred distinct GUIDs this becomes pure toil
and crowds out analysis.

*Mitigation*: A separate resolver script, run after a first manual pass, is the
escape hatch. It stays out of this tool.

**Bet 4 -- Judgment does not automate here.**

*Why it holds*: Whether an exclusion is acceptable depends on who the principal
is, what the business does, and what the administrators intended -- none of which
is in the JSON. A tool that emitted findings would emit wrong ones with
confidence.

*How it could be wrong*: A meaningful fraction of findings are context-free
(disabled policy, legacy client app types allowed, SMS in a privileged strength)
and could be flagged mechanically.

*Mitigation*: The README's "read for these first" list encodes exactly those
mechanical checks as assessor guidance. If that list stabilizes across many
engagements, promoting it to code is a legitimate v2 -- as a separate script.

## The arc

**Now (v1.0)** -- The script and the method, published and usable standalone. The
blog post points here.

**Next** -- Whatever real engagements demand. Candidates, in order of likelihood:
a GUID resolver run as a second pass; a synthetic example policy set so a reader
can exercise the tool without a tenant; extraction of the policy schema fields the
current flattener omits (device filters, terms of use, CAE).

**Later** -- Promotion of the mechanical checks to a separate analyzer, only if
the check list proves stable across engagements. This project stays a flattener.

## What this is not

- Not a Conditional Access baseline, benchmark, or compliance-scoring tool.
- Not a policy-as-code or drift-detection system.
- Not a tenant-connected tool. It never authenticates and never writes.
- Not a replacement for the assessor. It removes clerical load, not judgment.
- Not a general Entra ID assessment. Conditional Access only.

## Success at the horizon

An assessor who has never used this project completes a Conditional Access review
of an unfamiliar tenant from the README alone, inside the engagement's hour budget,
and the administrators act on the result. The method is cited and reused outside
Cutaway Security.
