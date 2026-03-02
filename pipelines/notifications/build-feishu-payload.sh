#!/usr/bin/env bash
set -euo pipefail

# This script builds a Feishu Interactive Card payload using jq.
# It expects several environment variables to be set, typically by GitHub Actions.

if [ -z "${GITHUB_OUTPUT:-}" ]; then
  echo "::error::GITHUB_OUTPUT is not available."
  exit 1
fi

if [ -z "${FEISHU_WEBHOOK:-}" ]; then
  echo "::warning::FEISHU_WEBHOOK is not configured; skip notification."
  echo "skipped=true" >> "$GITHUB_OUTPUT"
  exit 0
fi

# Inputs (Environment Variables)
repo_name="${REPOSITORY:-${GITHUB_REPOSITORY:-unknown/repo}}"
event_name="${EVENT_NAME:-${GITHUB_EVENT_NAME:-push}}"
actor="${ACTOR:-${GITHUB_ACTOR:-unknown}}"
ref_name="${REF_NAME:-${GITHUB_REF_NAME:-main}}"
run_url="${CURRENT_RUN_URL:-${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}}"
workflow_display="${WORKFLOW_NAME:-${GITHUB_WORKFLOW:-Notification}}"
commit_sha="${COMMIT_SHA:-${GITHUB_SHA:-}}"
commit_url="${COMMIT_URL:-${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/commit/${commit_sha}}"
commit_message="${COMMIT_MESSAGE:-(No commit message)}"

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
short_sha="${commit_sha:0:7}"
if [ -z "$short_sha" ]; then
  short_sha="unknown"
fi

# Color based on event or status (default to green for success/push)
color="green"

# Build JSON payload using jq
jq -n \
  --arg repository "$repo_name" \
  --arg event_name "$event_name" \
  --arg actor "$actor" \
  --arg ref_name "$ref_name" \
  --arg workflow_display "$workflow_display" \
  --arg run_url "$run_url" \
  --arg commit_url "$commit_url" \
  --arg short_sha "$short_sha" \
  --arg commit_message "$commit_message" \
  --arg ts "$ts" \
  --arg color "$color" \
  '{
    msg_type: "interactive",
    card: {
      config: { wide_screen_mode: true, enable_forward: true },
      header: {
        template: $color,
        title: { tag: "plain_text", content: "CI/CD Notification" }
      },
      elements: [
        {
          tag: "markdown",
          content: ("**Commit Message**\n" + $commit_message)
        },
        {
          tag: "div",
          fields: [
            { is_short: true, text: { tag: "lark_md", content: ("**Repository**\n" + $repository) } },
            { is_short: true, text: { tag: "lark_md", content: ("**Actor**\n" + $actor) } },
            { is_short: true, text: { tag: "lark_md", content: ("**Branch**\n" + $ref_name) } },
            { is_short: true, text: { tag: "lark_md", content: ("**Commit**\n" + $short_sha) } },
            { is_short: false, text: { tag: "lark_md", content: ("**Workflow**\n" + $workflow_display) } },
            { is_short: false, text: { tag: "lark_md", content: ("**Event**\n" + $event_name) } }
          ]
        },
        {
          tag: "action",
          actions: [
            {
              tag: "button",
              text: { tag: "plain_text", content: "Open Commit" },
              type: "primary",
              url: $commit_url
            },
            {
              tag: "button",
              text: { tag: "plain_text", content: "Open Run" },
              type: "default",
              url: $run_url
            }
          ]
        },
        {
          tag: "note",
          elements: [
            { tag: "plain_text", content: ("Timestamp (UTC): " + $ts) }
          ]
        }
      ]
    }
  }' > payload.json

echo "skipped=false" >> "$GITHUB_OUTPUT"
echo "::notice::Feishu payload generated for commit ${short_sha}"
