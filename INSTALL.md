# Installation

## Recommended: Codex user-wide

```bash
npx skills add Maksim-Burtsev/visual-teacher -g -a codex -s visual-teacher -y
```

This installer command requires Node.js/npm (`npx`); the installed skill itself has no runtime dependencies.

Expected path:

```text
$HOME/.agents/skills/visual-teacher/SKILL.md
```

The installed directory also contains `agents/`, `assets/`, `integrations/`, and `references/`.

## Manual Codex installation

```bash
mkdir -p "$HOME/.agents/skill-sources" "$HOME/.agents/skills"
git clone --depth 1 https://github.com/Maksim-Burtsev/visual-teacher.git \
  "$HOME/.agents/skill-sources/visual-teacher"
ln -s "$HOME/.agents/skill-sources/visual-teacher/skills/visual-teacher" \
  "$HOME/.agents/skills/visual-teacher"
```

Update later with:

```bash
git -C "$HOME/.agents/skill-sources/visual-teacher" pull --ff-only
```

## Claude Code

User-wide installation:

```bash
npx skills add Maksim-Burtsev/visual-teacher -g -a claude-code -s visual-teacher -y
```

Project-level installation:

```bash
npx skills add Maksim-Burtsev/visual-teacher -a claude-code -s visual-teacher -y
```

## Optional Claude Code output style

The skill is the recommended default because it loads only when relevant. To apply the visual-teacher style to every Claude Code response:

```bash
mkdir -p "$HOME/.claude/output-styles"
cp "$HOME/.claude/skills/visual-teacher/integrations/claude-output-styles/visual-teacher.md" \
  "$HOME/.claude/output-styles/visual-teacher.md"
```

Then select it in Claude Code with `/config` → Output style.

## Dependencies

Runtime dependencies: none. The skill is Markdown plus a self-contained HTML template; it does not require network access.

Maintainer trigger evals additionally require:

- Claude Code CLI, used as the activation-observation adapter;
- `jq`, used to parse JSONL/JSON results.

The current Codex JSONL surface does not expose a stable public implicit-activation event, so the maintainer harness does not claim to measure Codex activation.

## Migrating from v1

The repository moved from `Maksim-Burtsev/visual-explainer` to `Maksim-Burtsev/visual-teacher`, and the invocation changed from `$visual-explainer` to `$visual-teacher`.

After verifying the new installation, remove any legacy `visual-explainer` directory that exists under:

- `$HOME/.codex/skills`
- `$HOME/.agents/skills`
- `$HOME/.claude/skills`
- project-local `.agents/skills` or `.claude/skills`

Keeping both skill IDs installed can make both available for implicit activation.

## Verify

Explicit smoke:

```text
$visual-teacher Explain how this scoring model turns raw data into a confidence score. Make it easy to copy into notes.
```

Boundary smoke:

```text
Only text, no diagrams: explain how backpressure propagates through this queue.
```

The first should produce a compact visual explanation. The second should remain text-only.
