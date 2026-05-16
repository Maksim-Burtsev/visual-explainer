# Installation

## Codex

User-wide installation:

```bash
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
mkdir -p "$CODEX_HOME/skills"
unzip -q visual-explainer.zip -d "$CODEX_HOME/skills"
```

Expected path:

```text
$CODEX_HOME/skills/visual-explainer/SKILL.md
```

Default path when `CODEX_HOME` is not set:

```text
~/.codex/skills/visual-explainer/SKILL.md
```

## Other Agent Skills-compatible hosts

Repository-level installation, only for hosts that document `.agents/skills`:

```bash
mkdir -p .agents/skills
unzip -q visual-explainer.zip -d .agents/skills
```

Expected path:

```text
.agents/skills/visual-explainer/SKILL.md
```

## Claude Code

User-wide installation:

```bash
mkdir -p ~/.claude/skills
unzip -q visual-explainer.zip -d ~/.claude/skills
```

Expected path:

```text
~/.claude/skills/visual-explainer/SKILL.md
```

Project-level installation:

```bash
mkdir -p .claude/skills
unzip -q visual-explainer.zip -d .claude/skills
```

Expected path:

```text
.claude/skills/visual-explainer/SKILL.md
```

## Optional Claude Code output style

The skill is the recommended default because it loads only when relevant. If you want the visual-teacher style to affect every Claude Code response, copy the optional output style:

```bash
mkdir -p ~/.claude/output-styles
cp ~/.claude/skills/visual-explainer/integrations/claude-output-styles/visual-teacher.md ~/.claude/output-styles/visual-teacher.md
```

Then select it in Claude Code with `/config` → Output style.

## Verify

Ask a should-trigger query:

```text
Explain how this scoring model turns raw data into a confidence score. Make it easy to copy into notes.
```

Ask a should-not-trigger query:

```text
Why did you name this variable normalizedEmail?
```

The first should produce a compact visual explanation. The second should stay a short text answer.
