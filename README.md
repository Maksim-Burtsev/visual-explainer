# Visual Teacher

English | [Русский](README.ru.md)

Visual Teacher is a visual-first Agent Skill for Codex and Claude Code. It turns non-trivial explanations into the smallest useful Mermaid diagram, table, timeline, or formula map—then compresses the result into paper-ready notes.

Unlike HTML-first visualizers, it teaches inside the conversation and creates a browser artifact only when you explicitly ask for one.

![Prompt to compact diagram to paper notes](assets/social-preview.png)

## Quick install

```bash
npx skills add Maksim-Burtsev/visual-teacher -g -a codex -s visual-teacher -y
```

Invoke it explicitly:

```text
$visual-teacher Explain why a p-value is not the probability that the null hypothesis is true.
```

Codex can also activate the skill implicitly for non-trivial explanation and learning requests. See [INSTALL.md](INSTALL.md) for manual and Claude Code installation.

## What makes it different

- Chooses a visual by explanation shape, not by a fixed topic list.
- Uses one compact visual before adding prose.
- Avoids diagrams for trivial, urgent, one-line, or text-only requests.
- Produces modular teaching notes instead of a rigid six-section template.
- Creates self-contained, accessible, printable HTML only on explicit request.

## Output levels

| Level | Result |
|---|---|
| 0 | A direct one- or two-sentence answer. |
| 1 | One-sentence mental model, one visual, 2–4 callouts. |
| 2 | Only relevant teaching modules; numbered walkthrough only when order is real. |
| 3 | A self-contained HTML artifact when explicitly requested. |

## Example

Prompt:

```text
$visual-teacher Explain how OAuth PKCE makes an intercepted authorization code useless.
```

Typical shape:

```text
verifier ──SHA-256──▶ challenge ──authorize──▶ code
    │                                         │
    └──────────── code + verifier ───────────▶ token
                          mismatch → reject
```

Paper notes:

- The browser carries the challenge, not the secret verifier.
- A stolen code cannot be redeemed without the verifier.
- PKCE binds one authorization request to one client instance.

## Compatibility and dependencies

- Codex / OpenAI Agent Skills
- Claude Code skills
- Other Agent Skills-compatible hosts that read `SKILL.md`

The skill has no runtime dependencies and needs no network access. Claude Code and `jq` are only required for the optional maintainer eval harness.

## Repository map

```text
visual-teacher/
├── skills/visual-teacher/
│   ├── SKILL.md
│   ├── agents/openai.yaml
│   ├── assets/interactive-template.html
│   ├── references/
│   └── integrations/claude-output-styles/visual-teacher.md
├── assets/social-preview.png
├── tests/trigger-evals.json
├── evals/
└── scripts/run-trigger-evals.sh
```

## Migrating from v1

Version 2.0.0 renames the skill ID from `visual-explainer` to `visual-teacher`.

1. Install the new skill with the command above.
2. Replace explicit `$visual-explainer` invocations with `$visual-teacher`.
3. Remove the old `visual-explainer` skill directory after verifying the new installation.

The repository also moved from `Maksim-Burtsev/visual-explainer` to `Maksim-Burtsev/visual-teacher`. Check and remove any legacy copy under `$HOME/.codex/skills`, `$HOME/.agents/skills`, `$HOME/.claude/skills`, `.agents/skills`, or `.claude/skills`; keeping both IDs can cause both skills to activate.

The trigger intent remains the same; v2 clarifies the output contract, makes the HTML template language/layout-aware, and adds reproducible evals.

If you installed v2.0.0 with `npx skills`, reinstall v2.0.1 or newer. The root-level v2.0.0 package could be reduced to `SKILL.md` by the installer and omit its supporting files.

## Maintainer validation

```bash
scripts/run-trigger-evals.sh --set train --runs 1 \
  --output-dir .eval-results/baseline-v2/train
scripts/run-trigger-evals.sh --set validation --runs 3 \
  --output-dir .eval-results/baseline-v2/validation
```

Raw model results go to gitignored `.eval-results/`; `evals/baseline-v2.json` stores only aggregate metrics and environment metadata, or an explicit release waiver. The v2.0.0 record is waived and claims no Claude Code metrics.
