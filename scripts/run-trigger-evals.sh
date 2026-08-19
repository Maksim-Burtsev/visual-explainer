#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CORPUS="$REPO_ROOT/tests/trigger-evals.json"

EVAL_SET="all"
RUNS=1
SKILL_DIR="$REPO_ROOT/skills/visual-teacher"
OUTPUT_DIR="$REPO_ROOT/.eval-results/trigger-$(date -u +%Y%m%dT%H%M%SZ)"
MODEL="${CLAUDE_EVAL_MODEL:-sonnet}"
MAX_BUDGET_USD="${CLAUDE_EVAL_MAX_BUDGET_USD:-0.50}"

usage() {
  printf '%s\n' \
    "Usage: scripts/run-trigger-evals.sh [options]" \
    "" \
    "Options:" \
    "  --set train|validation|all  Cases to run (default: all)" \
    "  --runs N                   Repetitions per case (default: 1)" \
    "  --skill-dir PATH           Skill directory (default: skills/visual-teacher)" \
    "  --output-dir PATH          Raw/result directory (default: .eval-results/<timestamp>)" \
    "  -h, --help                 Show this help" \
    "" \
    "Environment:" \
    "  CLAUDE_EVAL_MODEL          Claude model alias/id (default: sonnet)" \
    "  CLAUDE_EVAL_MAX_BUDGET_USD Per-run safety cap (default: 0.50)"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --set)
      EVAL_SET="${2:-}"
      shift 2
      ;;
    --runs)
      RUNS="${2:-}"
      shift 2
      ;;
    --skill-dir)
      SKILL_DIR="${2:-}"
      shift 2
      ;;
    --output-dir)
      OUTPUT_DIR="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

case "$EVAL_SET" in
  train|validation|all) ;;
  *)
    printf 'Invalid --set: %s\n' "$EVAL_SET" >&2
    exit 2
    ;;
esac

if ! [[ "$RUNS" =~ ^[1-9][0-9]*$ ]]; then
  printf '%s\n' "--runs must be a positive integer, got: $RUNS" >&2
  exit 2
fi

for command_name in claude jq; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    printf 'Missing maintainer dependency: %s\n' "$command_name" >&2
    exit 1
  fi
done

if [[ ! -f "$SKILL_DIR/SKILL.md" ]]; then
  printf 'No SKILL.md found under --skill-dir: %s\n' "$SKILL_DIR" >&2
  exit 1
fi

if [[ ! -f "$CORPUS" ]]; then
  printf 'Trigger corpus not found: %s\n' "$CORPUS" >&2
  exit 1
fi

SKILL_DIR="$(cd "$SKILL_DIR" && pwd)"
mkdir -p "$OUTPUT_DIR/raw"
OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"
RUNS_FILE="$OUTPUT_DIR/runs.jsonl"
: > "$RUNS_FILE"

TMP_PROJECT="$(mktemp -d)"
trap 'rm -rf "$TMP_PROJECT"' EXIT
mkdir -p "$TMP_PROJECT/.claude/skills"
ln -s "$SKILL_DIR" "$TMP_PROJECT/.claude/skills/visual-teacher"

case_filter='.'
if [[ "$EVAL_SET" != "all" ]]; then
  case_filter="select(.set == \"$EVAL_SET\")"
fi

case_count="$(jq "[.[] | $case_filter] | length" "$CORPUS")"
if [[ "$case_count" -eq 0 ]]; then
  printf 'No cases selected for set: %s\n' "$EVAL_SET" >&2
  exit 1
fi

printf 'Running %s cases x %s run(s) with Claude Code model %s\n' "$case_count" "$RUNS" "$MODEL"

while IFS= read -r case_json; do
  case_id="$(jq -r '.id' <<< "$case_json")"
  query="$(jq -r '.query' <<< "$case_json")"
  expected="$(jq -r '.should_trigger' <<< "$case_json")"
  split="$(jq -r '.set' <<< "$case_json")"
  hard_negative="$(jq -r '.hard_negative // empty' <<< "$case_json")"

  for run_number in $(seq 1 "$RUNS"); do
    stream_file="$OUTPUT_DIR/raw/${case_id}-run-${run_number}.jsonl"
    printf '[%s/%s] %s run %s\n' "$split" "$expected" "$case_id" "$run_number"

    if ! (
      cd "$TMP_PROJECT"
      claude -p "$query" \
        --output-format stream-json \
        --verbose \
        --no-session-persistence \
        --permission-mode dontAsk \
        --disallowedTools "Write Edit NotebookEdit Bash Task" \
        --setting-sources project \
        --model "$MODEL" \
        --max-budget-usd "$MAX_BUDGET_USD" \
        < /dev/null
    ) > "$stream_file"; then
      failure="$(jq -r 'select(.type == "result") | .result // "Claude Code run failed"' "$stream_file" | tail -1)"
      printf 'Claude Code failed for %s run %s: %s\n' "$case_id" "$run_number" "$failure" >&2
      exit 1
    fi

    actual="$(jq -s --arg skill "visual-teacher" '
      any(.[].message.content[]?;
        .type == "tool_use"
        and .name == "Skill"
        and ((.input.skill // .input.name // "") == $skill)
      )
    ' "$stream_file")"
    host_model="$(jq -r 'select(.type == "system" and .subtype == "init") | .model' "$stream_file" | head -1)"
    host_version="$(jq -r 'select(.type == "system" and .subtype == "init") | .claude_code_version' "$stream_file" | head -1)"
    result_error="$(jq -s 'any(.[]; .type == "result" and (.is_error == true))' "$stream_file")"

    if [[ "$result_error" == "true" ]]; then
      failure="$(jq -r 'select(.type == "result") | .result // "Claude Code result error"' "$stream_file" | tail -1)"
      printf 'Claude Code returned an error for %s run %s: %s\n' "$case_id" "$run_number" "$failure" >&2
      exit 1
    fi

    jq -cn \
      --arg host "claude-code" \
      --arg host_version "$host_version" \
      --arg model "$host_model" \
      --arg adapter "skill-tool-observation" \
      --arg id "$case_id" \
      --arg split "$split" \
      --arg query "$query" \
      --arg hard_negative "$hard_negative" \
      --argjson expected "$expected" \
      --argjson actual "$actual" \
      --argjson run "$run_number" \
      '{
        host: $host,
        host_version: $host_version,
        model: $model,
        adapter: $adapter,
        case_id: $id,
        set: $split,
        query: $query,
        hard_negative: (if $hard_negative == "" then null else $hard_negative end),
        expected_trigger: $expected,
        actual_trigger: $actual,
        run_number: $run,
        correct: ($expected == $actual)
      }' >> "$RUNS_FILE"
  done
done < <(jq -c ".[] | $case_filter" "$CORPUS")

recorded_cases="$(jq -s 'map(.case_id) | unique | length' "$RUNS_FILE")"
if [[ "$recorded_cases" -ne "$case_count" ]]; then
  printf 'Incomplete run: expected %s cases, recorded %s.\n' "$case_count" "$recorded_cases" >&2
  exit 1
fi

jq -s --arg set "$EVAL_SET" '
  def rate($numerator; $denominator):
    if $denominator == 0 then null else ($numerator / $denominator) end;
  . as $runs
  | ([.[] | select(.expected_trigger)] | length) as $positive_total
  | ([.[] | select(.expected_trigger and .actual_trigger)] | length) as $positive_triggered
  | ([.[] | select(.expected_trigger == false)] | length) as $negative_total
  | ([.[] | select((.expected_trigger == false) and .actual_trigger)] | length) as $negative_triggered
  | ([.[] | select(.hard_negative == "urgent")] | length) as $urgent_total
  | ([.[] | select(.hard_negative == "urgent" and .actual_trigger)] | length) as $urgent_triggered
  | ([.[] | select(.hard_negative == "text-only")] | length) as $text_total
  | ([.[] | select(.hard_negative == "text-only" and .actual_trigger)] | length) as $text_triggered
  | rate(([$runs[] | select(.correct)] | length); ($runs | length)) as $accuracy
  | rate($positive_triggered; $positive_total) as $positive_rate
  | rate($negative_triggered; $negative_total) as $negative_rate
  | rate($urgent_triggered; $urgent_total) as $urgent_rate
  | rate($text_triggered; $text_total) as $text_rate
  | (
      $runs
      | group_by(.case_id)
      | map(select((map(select(.correct)) | length) > (length / 2)))
      | length
    ) as $cases_passing
  | ($runs | group_by(.case_id) | map(length) | unique) as $run_counts
  | ($runs | map(.case_id) | unique | length) as $case_count
  | (if ($run_counts | length) == 1 then $run_counts[0] else null end) as $runs_per_case
  | {
      schema_version: 1,
      set: $set,
      generated_at: (now | todateiso8601),
      environment: {
        host: ($runs[0].host // null),
        host_version: ($runs[0].host_version // null),
        model: ($runs[0].model // null),
        adapter: ($runs[0].adapter // null)
      },
      runs: ($runs | length),
      cases: $case_count,
      metrics: {
        accuracy: $accuracy,
        positive_trigger_rate: $positive_rate,
        negative_trigger_rate: $negative_rate,
        urgent_false_trigger_rate: $urgent_rate,
        text_only_false_trigger_rate: $text_rate,
        cases_passing: $cases_passing
      },
      release_gate: (
        if $set == "validation" then {
          eligible: ($case_count == 8 and $runs_per_case == 3),
          runs_per_case: $runs_per_case,
          held_out_cases_passing: $cases_passing,
          held_out_cases_required: 7,
          positive_trigger_rate_min: "2/3",
          negative_trigger_rate_max: "1/3",
          urgent_false_trigger_rate_max: "1/3",
          text_only_false_trigger_rate_max: "1/3",
          passed: (
            $case_count == 8
            and $runs_per_case == 3
            and $cases_passing >= 7
            and $positive_rate >= (2 / 3)
            and $negative_rate <= (1 / 3)
            and $urgent_rate <= (1 / 3)
            and $text_rate <= (1 / 3)
          )
        } else null end
      ),
      per_case: (
        $runs
        | group_by(.case_id)
        | map({
            case_id: .[0].case_id,
            expected_trigger: .[0].expected_trigger,
            correct_runs: (map(select(.correct)) | length),
            total_runs: length,
            pass: ((map(select(.correct)) | length) > (length / 2))
          })
      )
    }
' "$RUNS_FILE" > "$OUTPUT_DIR/summary.json"

printf 'Results: %s\n' "$OUTPUT_DIR"
jq '{set, runs, cases, metrics, release_gate, environment}' "$OUTPUT_DIR/summary.json"

if [[ "$EVAL_SET" == "validation" ]] && [[ "$(jq -r '.release_gate.passed' "$OUTPUT_DIR/summary.json")" != "true" ]]; then
  printf 'Validation release gate failed.\n' >&2
  exit 1
fi
