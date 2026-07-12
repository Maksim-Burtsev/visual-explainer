# Changelog

## 2.0.1

- Moved the distributable skill into `skills/visual-teacher/` so `npx skills add` installs the full runtime package, including metadata, references, the HTML template, and the optional Claude Code output style.
- Kept the public install command and skill ID unchanged; no runtime behavior changed from 2.0.0.

## 2.0.0

- **Breaking:** renamed the skill ID from `visual-explainer` to `visual-teacher`; explicit invocations now use `$visual-teacher`.
- Split Level 1 and Level 2 output contracts and removed forced numbered walkthroughs from non-sequential explanations.
- Added language-aware labels and `flow`/`grid` layouts to the self-contained HTML template; empty optional sections now stay hidden.
- Replaced the trigger corpus with 20 factor-isolated train/validation cases and added a reproducible maintainer eval harness plus a compact release record; the v2.0.0 Claude Code baseline is explicitly waived.
- Added p-value and OAuth PKCE output eval definitions for future skill-on/skill-off comparisons.
- Reworked English and Russian discovery/install docs and added a social preview.

## 1.1.0

- Reworked the trigger description to be domain-agnostic.
- Removed fixed technical topic whitelist from the primary trigger.
- Added explicit false-positive guardrails for trivial, urgent, one-line, and text-only requests.
- Added scoring/modeling, probability, game-strategy, and non-technical examples.
- Added trigger evaluation cases in `tests/trigger-evals.json`.
- Simplified `SKILL.md` frontmatter to `name` and `description` for broad Agent Skills compatibility.

## 1.0.0

- Initial visual explanation skill.
