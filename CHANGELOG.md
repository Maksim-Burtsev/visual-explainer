# Changelog

## 2.1.0

- Fixed the trigger eval harness silently measuring a single case: `claude -p` inherited the case loop's stdin and drained the case list, so every run stopped after the first case and still exited successfully. Runs now redirect child stdin from `/dev/null` and abort when fewer cases are recorded than selected.
- Raised the default per-run eval budget cap from `$0.20` to `$0.50`; a single Sonnet case now costs more than the old cap and aborted the harness.
- Added a GitHub Actions check that validates the JSON assets, the shell scripts, and every Mermaid block in the repository's Markdown via `scripts/check-mermaid.sh`.
- Switched the eval harness from `--permission-mode plan` to `--permission-mode dontAsk` with an explicit `--disallowedTools` list: under plan mode the host wrote a plan file and then burned its budget searching for `ExitPlanMode` instead of invoking the skill, so the runs measured plan-mode behavior rather than trigger behavior.
- Reworked the skill description to activate explicitly on how/why explanation requests, on questions about the user's own codebase, services, config, or data pipeline, and on Russian-language phrasings. The prohibition clause is unchanged, and no negative case regressed.
- Recorded the 2.1.0 baseline in `evals/baseline-v2.json` and lifted the release waiver: the held-out validation gate passed with accuracy 0.875, a positive trigger rate of 0.75, and a 0 false-trigger rate on the negative, urgent, and text-only cases. One known miss remains on the `train-field-mapping-explain` case.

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
