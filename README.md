# Visual Teacher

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
- Held-out validation: 7/8 cases, 0 false triggers on urgent and text-only hard negatives (24 runs, Claude Code + Sonnet).

## Output levels

| Level | Result |
|---|---|
| 0 | A direct one- or two-sentence answer. |
| 1 | One-sentence mental model, one visual, 2–4 callouts. |
| 2 | Only relevant teaching modules; numbered walkthrough only when order is real. |
| 3 | A self-contained HTML artifact when explicitly requested. |

## Same prompt, different answer

Prompt:

```text
Explain how OAuth PKCE makes an intercepted authorization code useless.
```

### Without Visual Teacher

PKCE binds the authorization code to a secret created by the client. Before authorization, the client generates a high-entropy `code_verifier` and sends only its SHA-256-derived `code_challenge` to the authorization server, which associates that challenge with the authorization code. When exchanging the code for tokens, the client must provide the original verifier. An attacker who intercepts only the code cannot redeem it because they lack the verifier and cannot feasibly derive it from the challenge.

### With Visual Teacher

**Mental model:** PKCE turns the authorization code into a locked claim ticket; redeeming it also requires a one-time `code_verifier` held only by the client.

```mermaid
sequenceDiagram
    participant Client
    participant Auth as Authorization Server
    participant Attacker

    Client->>Client: Generate verifier and S256 challenge
    Client->>Auth: Authorize + challenge
    Auth-->>Client: Redirect with authorization code
    Attacker->>Auth: Stolen code, no verifier
    Auth-->>Attacker: Reject
    Client->>Auth: Code + verifier
    Auth->>Auth: S256(verifier) == stored challenge
    Auth-->>Client: Access tokens
```

- The server binds the code to the client's `code_challenge`.
- Intercepting the code does not reveal the original verifier.
- `S256` is the Base64URL-encoded SHA-256 challenge method.
- PKCE does not help if the attacker steals both the code and verifier.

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
scripts/run-trigger-evals.sh --set train --runs 3 \
  --output-dir .eval-results/baseline-v2.1/train
scripts/run-trigger-evals.sh --set validation --runs 3 \
  --output-dir .eval-results/baseline-v2.1/validation
```

The 2.1.0 baseline is recorded in `evals/baseline-v2.json`, and the held-out validation gate passed: 7 of 8 cases, accuracy 0.875, positive trigger rate 0.75, and a 0 false-trigger rate on the negative, urgent, and text-only cases over 24 runs on Claude Code 2.1.235 with Sonnet. One known miss remains on the `train-field-mapping-explain` case. Raw model results go to gitignored `.eval-results/`; the baseline record stores only aggregate metrics and environment metadata.
