# Visual Teacher

[English](README.md) | Русский

Visual Teacher — visual-first Agent Skill для Codex и Claude Code. Он превращает нетривиальное объяснение в минимально достаточную Mermaid-схему, таблицу, таймлайн или карту формулы, а затем сжимает вывод до конспекта, который удобно перенести на бумагу.

В отличие от HTML-first визуализаторов, он объясняет прямо в диалоге и создаёт браузерный артефакт только по явному запросу.

![От запроса к компактной схеме и бумажному конспекту](assets/social-preview.png)

## Быстрая установка

```bash
npx skills add Maksim-Burtsev/visual-teacher -g -a codex -s visual-teacher -y
```

Явный вызов:

```text
$visual-teacher Объясни, почему p-value — не вероятность истинности нулевой гипотезы.
```

Codex также может подключать skill автоматически для нетривиальных объяснений и обучения. Ручная установка и вариант для Claude Code описаны в [INSTALL.md](INSTALL.md).

## Чем он отличается

- Выбирает визуал по форме объяснения, а не по списку тем.
- Сначала даёт одну компактную схему, затем — только нужный текст.
- Не раздувает простые, срочные, однострочные и text-only ответы.
- Собирает Level 2 из релевантных модулей, без обязательной искусственной последовательности.
- Создаёт self-contained, доступный и печатный HTML только по явному запросу.

## Уровни вывода

| Уровень | Результат |
|---|---|
| 0 | Прямой ответ в одном-двух предложениях. |
| 1 | Ментальная модель, один visual, 2–4 пояснения. |
| 2 | Только релевантные учебные модули; нумерация лишь при реальном порядке. |
| 3 | Self-contained HTML-артефакт по явному запросу. |

## Пример

Запрос:

```text
$visual-teacher Объясни, как OAuth PKCE делает перехваченный authorization code бесполезным.
```

Типичный результат:

```text
verifier ──SHA-256──▶ challenge ──authorize──▶ code
    │                                         │
    └──────────── code + verifier ───────────▶ token
                          mismatch → reject
```

Конспект:

- Через браузер проходит challenge, а не секретный verifier.
- Украденный code нельзя обменять на token без verifier.
- PKCE связывает один authorization request с одним экземпляром клиента.

## Совместимость и зависимости

- Codex / OpenAI Agent Skills
- Claude Code skills
- другие Agent Skills-compatible инструменты, которые читают `SKILL.md`

Runtime-зависимостей и сетевого доступа нет. Claude Code и `jq` нужны только maintainers для запуска eval harness.

## Структура репозитория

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

## Миграция с v1

Версия 2.0.0 переименовывает skill ID: `visual-explainer` → `visual-teacher`.

1. Установите новый skill командой выше.
2. Замените явные вызовы `$visual-explainer` на `$visual-teacher`.
3. После проверки удалите старую папку `visual-explainer`.

Репозиторий также переехал: `Maksim-Burtsev/visual-explainer` → `Maksim-Burtsev/visual-teacher`. Проверьте и удалите legacy-копии в `$HOME/.codex/skills`, `$HOME/.agents/skills`, `$HOME/.claude/skills`, `.agents/skills` и `.claude/skills`: если оставить оба ID, оба skill могут активироваться.

Смысл trigger-description не изменился. В v2 уточнён output-контракт, HTML-шаблон получил язык/layout, а evals стали воспроизводимыми.

Если вы устанавливали v2.0.0 через `npx skills`, переустановите v2.0.1 или новее. Root-level пакет v2.0.0 installer мог сократить до одного `SKILL.md`, без supporting files.

## Проверка для maintainers

```bash
scripts/run-trigger-evals.sh --set train --runs 1 \
  --output-dir .eval-results/baseline-v2/train
scripts/run-trigger-evals.sh --set validation --runs 3 \
  --output-dir .eval-results/baseline-v2/validation
```

Raw outputs складываются в gitignored `.eval-results/`; `evals/baseline-v2.json` хранит только агрегаты и метаданные окружения либо явный release waiver. Для v2.0.0 зафиксирован waiver без каких-либо заявлений о Claude Code metrics.
