# Visual Explainer

Visual Explainer is an Agent Skill that turns non-trivial explanations into compact diagrams, tables, timelines, and paper-note-ready teaching summaries.

It is designed for people who learn better from visual structure than from long prose.

## Design principle

This skill does **not** trigger from a fixed topic list. It triggers from the shape of the request:

- the user asks to explain, teach, compare, justify, visualize, or create notes;
- the explanation has multiple parts, actors, stages, options, states, formulas, thresholds, data/model/scoring logic, failure paths, causality, or trade-offs;
- a good teacher would naturally draw it on a whiteboard.

It should **not** trigger for simple naming, formatting, local syntax, quick factual lookups, urgent incident answers, or one-line explanations.

## What it produces

Depending on complexity, the agent should choose the smallest useful format:

- a direct short answer;
- a compact diagram or table;
- a teaching-note format with mental model, visual, walkthrough, invariant/decision rule, caveats, and paper notes;
- a self-contained interactive HTML artifact only when explicitly requested.

## Example prompts

Should trigger:

```text
Explain how this advisory lock avoids a race when several requests hit the same entity.
```

```text
Explain how the scoring model converts match data into a confidence score.
```

```text
Teach me Bayes' theorem visually so I can write it into notes.
```

```text
Make an interactive HTML explanation of this onboarding funnel.
```

Should not trigger visual-heavy mode:

```text
Why did you name this variable normalizedEmail?
```

```text
Production is broken. Very quickly: rollback or hotfix?
```

```text
Only text, no diagrams: what does npm ci do?
```

## Contents

```text
visual-explainer/
├── SKILL.md
├── references/
│   ├── decision-rubric.md
│   ├── visual-patterns.md
│   └── examples.md
├── assets/
│   └── interactive-template.html
├── tests/
│   └── trigger-evals.json
├── agents/
│   └── openai.yaml
├── integrations/
│   └── claude-output-styles/visual-teacher.md
├── INSTALL.md
├── README.md
├── README.ru.md
├── CHANGELOG.md
└── LICENSE
```

## Compatibility

- Codex / OpenAI Agent Skills
- Claude Code skills
- Other Agent Skills-compatible tools that read `SKILL.md`

The skill has no runtime dependencies, does not require network access, and includes no executable scripts.
